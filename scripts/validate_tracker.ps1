$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

$failures = New-Object System.Collections.Generic.List[string]

function Add-Pass {
    param([string] $Message)
    Write-Host "[PASS] $Message"
}

function Add-Fail {
    param([string] $Message)
    Write-Host "[FAIL] $Message"
    $script:failures.Add($Message)
}

function Test-RequiredFile {
    param([string] $Path)

    if (Test-Path $Path -PathType Leaf) {
        Add-Pass "Found $Path"
    }
    else {
        Add-Fail "Missing $Path"
    }
}

function Test-YamlWithPython {
    param([string[]] $Files)

    $python = Get-Command python -ErrorAction SilentlyContinue
    if (-not $python) {
        $python = Get-Command python3 -ErrorAction SilentlyContinue
    }
    if (-not $python) {
        return $false
    }

    $code = @"
import sys
try:
    import yaml
except Exception:
    sys.exit(2)
for path in sys.argv[1:]:
    with open(path, "r", encoding="utf-8") as handle:
        yaml.safe_load(handle)
"@

    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        & $python.Source -c $code @Files > $null 2> $null
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $oldPreference
    }
    return ($exitCode -eq 0)
}

function Test-YamlWithNodeModule {
    param([string[]] $Files)

    $node = Get-Command node -ErrorAction SilentlyContinue
    if (-not $node) {
        return $false
    }

    $code = @"
const fs = require('fs');
const yaml = require('js-yaml');
for (const path of process.argv.slice(1)) {
  yaml.load(fs.readFileSync(path, 'utf8'));
}
"@

    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        & $node.Source -e $code @Files > $null 2> $null
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $oldPreference
    }
    return ($exitCode -eq 0)
}

function Test-YamlWithNpm {
    param([string[]] $Files)

    $npm = Get-Command npm.cmd -ErrorAction SilentlyContinue
    if (-not $npm) {
        $npm = Get-Command npm -ErrorAction SilentlyContinue
    }
    if (-not $npm) {
        return $false
    }

    foreach ($file in $Files) {
        $oldPreference = $ErrorActionPreference
        try {
            $ErrorActionPreference = "Continue"
            & $npm.Source exec --yes --package=js-yaml -- js-yaml $file > $null 2> $null
            $exitCode = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $oldPreference
        }
        if ($exitCode -ne 0) {
            return $false
        }
    }

    return $true
}

function Test-LabelDescriptions {
    $sources = @(
        @{
            Path = "scripts/create_labels.ps1"
            Pattern = 'Name = "([^"]+)"; Description = "([^"]+)"'
        },
        @{
            Path = "scripts/create_labels.sh"
            Pattern = '^\s*"([^"|]+)\|([^"|]*)\|[0-9A-Fa-f]{6}"'
        },
        @{
            Path = "docs/label_setup.md"
            Pattern = '^\| `([^`]+)` \| (.*) \|$'
        }
    )

    $hadLongDescription = $false
    $entriesBySource = @{}

    foreach ($source in $sources) {
        if (-not (Test-Path $source.Path -PathType Leaf)) {
            Add-Fail "Missing label source $($source.Path)"
            continue
        }

        $text = Get-Content $source.Path -Raw
        $matches = [regex]::Matches(
            $text,
            $source.Pattern,
            [System.Text.RegularExpressions.RegexOptions]::Multiline
        )
        $entries = @{}

        foreach ($match in $matches) {
            $name = $match.Groups[1].Value
            $description = $match.Groups[2].Value
            $entries[$name] = $description

            if ($description.Length -gt 100) {
                Add-Fail "Label description too long in $($source.Path): $name is $($description.Length) characters"
                $hadLongDescription = $true
            }
        }

        if ($entries.Count -eq 0) {
            Add-Fail "No label descriptions found in $($source.Path)"
        }

        $entriesBySource[$source.Path] = $entries
    }

    $reference = $entriesBySource["scripts/create_labels.ps1"]
    if ($reference) {
        foreach ($sourcePath in @("scripts/create_labels.sh", "docs/label_setup.md")) {
            $entries = $entriesBySource[$sourcePath]
            if (-not $entries) {
                continue
            }

            foreach ($name in $reference.Keys) {
                if (-not $entries.ContainsKey($name)) {
                    Add-Fail "Label $name is missing from $sourcePath"
                    continue
                }

                if ($entries[$name] -ne $reference[$name]) {
                    Add-Fail "Label description mismatch for $name between scripts/create_labels.ps1 and $sourcePath"
                }
            }
        }
    }

    if (-not $hadLongDescription) {
        Add-Pass "GitHub label descriptions are 100 characters or fewer"
    }
}

$issueTemplates = @(
    ".github/ISSUE_TEMPLATE/config.yml",
    ".github/ISSUE_TEMPLATE/gameplay_bug.yml",
    ".github/ISSUE_TEMPLATE/vendor_shop_issue.yml",
    ".github/ISSUE_TEMPLATE/missing_world_content.yml",
    ".github/ISSUE_TEMPLATE/client_launcher_problem.yml",
    ".github/ISSUE_TEMPLATE/preservation_research_finding.yml"
)

$docs = @(
    "docs/community_bug_reporting.md",
    "docs/maintainer_triage_guide.md",
    "docs/discord_github_link.md",
    "docs/github_project_setup.md",
    "docs/label_setup.md",
    "docs/first_time_admin_checklist.md",
    "docs/maintainer_quick_start.md",
    "docs/discord_test_message.md"
)

Write-Host "AO Rebirth / Preservation tracker validation"
Write-Host ""

foreach ($file in $issueTemplates) {
    Test-RequiredFile $file
}

foreach ($file in $docs) {
    Test-RequiredFile $file
}

Test-RequiredFile ".gitignore"

$oldPreference = $ErrorActionPreference
try {
    $ErrorActionPreference = "Continue"
    & git rev-parse --is-inside-work-tree > $null 2> $null
    $gitExitCode = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $oldPreference
}
if ($gitExitCode -eq 0) {
    Add-Pass "Git repository is initialized"
}
else {
    Add-Fail "This folder is not a Git repository"
}

if ((Test-YamlWithPython $issueTemplates) -or (Test-YamlWithNodeModule $issueTemplates) -or (Test-YamlWithNpm $issueTemplates)) {
    Add-Pass "YAML issue templates parse successfully"
}
else {
    Add-Fail "YAML issue templates did not parse. Install Python with PyYAML or Node.js/npm, then run again."
}

Test-LabelDescriptions

Write-Host ""
if ($failures.Count -eq 0) {
    Write-Host "Tracker validation passed."
    exit 0
}

Write-Host "Tracker validation failed with $($failures.Count) problem(s):"
foreach ($failure in $failures) {
    Write-Host "- $failure"
}
exit 1
