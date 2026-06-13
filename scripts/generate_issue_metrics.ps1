$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

$outputPath = Join-Path $repoRoot "reports/issue_metrics.md"
$issueLimit = 1000

function Invoke-QuietNative {
    param([scriptblock] $Command)

    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        & $Command > $null 2> $null
        return $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $oldPreference
    }
}

function Escape-MarkdownCell {
    param([string] $Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return ""
    }

    return ($Value -replace "\|", "\|").Trim()
}

function Get-LabelNames {
    param($Issue)

    if (-not $Issue.labels) {
        return @()
    }

    return @($Issue.labels | ForEach-Object { $_.name } | Where-Object { $_ })
}

function Add-CountTable {
    param(
        [System.Collections.Generic.List[string]] $Lines,
        [string] $Title,
        [hashtable] $Counts
    )

    $Lines.Add("## $Title")
    $Lines.Add("")

    if ($Counts.Count -eq 0) {
        $Lines.Add("_None found._")
        $Lines.Add("")
        return
    }

    $Lines.Add("| Name | Count |")
    $Lines.Add("| --- | ---: |")

    foreach ($name in ($Counts.Keys | Sort-Object)) {
        $Lines.Add("| ``$(Escape-MarkdownCell $name)`` | $($Counts[$name]) |")
    }

    $Lines.Add("")
}

function Add-IssueTable {
    param(
        [System.Collections.Generic.List[string]] $Lines,
        [string] $Title,
        [array] $Issues,
        [string] $DateField,
        [string] $DateHeading
    )

    $Lines.Add("## $Title")
    $Lines.Add("")

    if (-not $Issues -or $Issues.Count -eq 0) {
        $Lines.Add("_None found._")
        $Lines.Add("")
        return
    }

    $Lines.Add("| Issue | Title | $DateHeading |")
    $Lines.Add("| --- | --- | --- |")

    foreach ($issue in $Issues) {
        $dateValue = $issue.$DateField
        if ($dateValue) {
            $dateValue = ([datetime] $dateValue).ToUniversalTime().ToString("yyyy-MM-dd")
        }
        else {
            $dateValue = ""
        }

        $title = Escape-MarkdownCell $issue.title
        $Lines.Add("| [#$($issue.number)]($($issue.url)) | $title | $dateValue |")
    }

    $Lines.Add("")
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "GitHub CLI (gh) was not found."
    Write-Host "Install it from https://cli.github.com/, then run this script again."
    exit 1
}

if ((Invoke-QuietNative { gh auth status }) -ne 0) {
    Write-Host "GitHub CLI is installed, but you are not logged in."
    Write-Host "Run: gh auth login"
    Write-Host "Then run this script again."
    exit 1
}

if ((Invoke-QuietNative { gh repo view }) -ne 0) {
    Write-Host "GitHub CLI could not find a GitHub repository for this folder."
    Write-Host "Push this folder to GitHub and make sure the origin remote is set, then run this script again."
    exit 1
}

$oldPreference = $ErrorActionPreference
try {
    $ErrorActionPreference = "Continue"
    $issuesJson = & gh issue list --state all --limit $issueLimit --json number,title,state,labels,createdAt,closedAt,url 2> $null
    $issueExitCode = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $oldPreference
}

if ($issueExitCode -ne 0) {
    Write-Host "Could not read GitHub issues with gh."
    exit 1
}

$issues = @()
if ($issuesJson) {
    $issues = @($issuesJson | ConvertFrom-Json)
}

$openIssues = @($issues | Where-Object { $_.state -eq "OPEN" })
$closedIssues = @($issues | Where-Object { $_.state -eq "CLOSED" })

$labelCounts = @{}
$areaCounts = @{}
$severityCounts = @{}

foreach ($issue in $issues) {
    foreach ($labelName in (Get-LabelNames $issue)) {
        if (-not $labelCounts.ContainsKey($labelName)) {
            $labelCounts[$labelName] = 0
        }
        $labelCounts[$labelName]++

        if ($labelName -like "area:*") {
            if (-not $areaCounts.ContainsKey($labelName)) {
                $areaCounts[$labelName] = 0
            }
            $areaCounts[$labelName]++
        }

        if ($labelName -like "severity:*") {
            if (-not $severityCounts.ContainsKey($labelName)) {
                $severityCounts[$labelName] = 0
            }
            $severityCounts[$labelName]++
        }
    }
}

$oldestOpen = @($openIssues | Sort-Object { [datetime] $_.createdAt } | Select-Object -First 10)
$recentlyClosed = @(
    $closedIssues |
        Where-Object { $_.closedAt } |
        Sort-Object { [datetime] $_.closedAt } -Descending |
        Select-Object -First 10
)

$lines = New-Object System.Collections.Generic.List[string]
$generatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm 'UTC'")

$lines.Add("# Issue Metrics")
$lines.Add("")
$lines.Add("Generated: $generatedAt")
$lines.Add("")
$lines.Add("Issue limit: $issueLimit most recent issues returned by GitHub CLI.")
$lines.Add("")
$lines.Add("## Summary")
$lines.Add("")
$lines.Add("| Metric | Count |")
$lines.Add("| --- | ---: |")
$lines.Add("| Open issues | $($openIssues.Count) |")
$lines.Add("| Closed issues | $($closedIssues.Count) |")
$lines.Add("| Total issues scanned | $($issues.Count) |")
$lines.Add("")

Add-CountTable $lines "Issues by Label" $labelCounts
Add-CountTable $lines "Issues by Area" $areaCounts
Add-CountTable $lines "Issues by Severity" $severityCounts
Add-IssueTable $lines "Oldest Open Issues" $oldestOpen "createdAt" "Created"
Add-IssueTable $lines "Recently Closed Issues" $recentlyClosed "closedAt" "Closed"

New-Item -ItemType Directory -Force -Path (Split-Path $outputPath) | Out-Null
Set-Content -Path $outputPath -Value $lines.ToArray() -Encoding UTF8

Write-Host "Issue metrics written to $outputPath"
