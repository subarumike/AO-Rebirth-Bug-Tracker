$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

$labels = @(
    @{ Name = "area:gameplay"; Description = "Gameplay behavior, combat, quests, items, NPC behavior, skills, or player actions."; Color = "1D76DB" },
    @{ Name = "area:vendor"; Description = "Shops, sellers, shop inventory, prices, buying, or selling."; Color = "5319E7" },
    @{ Name = "area:world"; Description = "Missing or misplaced NPCs, objects, doors, spawns, signs, mission markers, or world content."; Color = "0E8A16" },
    @{ Name = "area:client"; Description = "Game client crashes, display issues, UI issues, performance, or game window problems."; Color = "FBCA04" },
    @{ Name = "area:launcher"; Description = "Launcher, patching, updating, login handoff, or starting the game."; Color = "D93F0B" },
    @{ Name = "area:database"; Description = "Maintainer data issue, missing records, mismatched content, or stored content problem."; Color = "006B75" },
    @{ Name = "area:research"; Description = "Preservation notes, archive links, old screenshots, videos, memories, or source comparison work."; Color = "BFDADC" },

    @{ Name = "status:new"; Description = "Newly submitted report that has not been triaged yet."; Color = "C2E0C6" },
    @{ Name = "status:needs-info"; Description = "More details are needed from the reporter or another tester."; Color = "FBCA04" },
    @{ Name = "status:confirmed"; Description = "The issue has been reproduced, verified, or accepted as a real finding."; Color = "0E8A16" },
    @{ Name = "status:investigating"; Description = "A maintainer is actively checking the cause."; Color = "1D76DB" },
    @{ Name = "status:ready-for-fix"; Description = "The issue is understood well enough for fix work to begin."; Color = "0052CC" },
    @{ Name = "status:fixed"; Description = "A fix or correction has been made and is ready for closure after any needed checks."; Color = "5319E7" },

    @{ Name = "severity:blocker"; Description = "Prevents login, launch, character access, or broad playtesting."; Color = "B60205" },
    @{ Name = "severity:major"; Description = "Blocks important gameplay, progression, testing, or a common action."; Color = "D93F0B" },
    @{ Name = "severity:minor"; Description = "Small issue, visual problem, typo, rare edge case, or issue with a workaround."; Color = "FBCA04" },

    @{ Name = "evidence:screenshot"; Description = "Report includes or needs screenshot evidence."; Color = "C5DEF5" },
    @{ Name = "evidence:video"; Description = "Report includes or needs video evidence."; Color = "D4C5F9" },
    @{ Name = "evidence:log"; Description = "Report includes or needs a log file or copied log text."; Color = "FEF2C0" },
    @{ Name = "evidence:live-client"; Description = "Finding was checked directly in the running client."; Color = "BFD4F2" },
    @{ Name = "evidence:database"; Description = "Finding was checked against maintainer-side database content."; Color = "C2E0C6" },
    @{ Name = "evidence:packet-capture"; Description = "Finding includes or needs maintainer-side packet capture evidence."; Color = "E99695" },

    @{ Name = "good-first-report"; Description = "Clear, well-scoped report that is useful for a new tester or maintainer to verify."; Color = "7057FF" },
    @{ Name = "duplicate"; Description = "Same problem is already tracked in another issue."; Color = "CCCCCC" },
    @{ Name = "invalid"; Description = "Report cannot be acted on, is outside project scope, or does not describe a real tracker item."; Color = "E4E669" }
)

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

function Invoke-VisibleNative {
    param([scriptblock] $Command)

    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        & $Command
        return $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $oldPreference
    }
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "GitHub CLI (gh) was not found."
    Write-Host "Install it from https://cli.github.com/, then run this script again."
    exit 1
}

$longDescriptions = @($labels | Where-Object { $_.Description.Length -gt 100 })
if ($longDescriptions.Count -gt 0) {
    Write-Host "One or more label descriptions are longer than GitHub's 100 character limit:"
    foreach ($label in $longDescriptions) {
        Write-Host "- $($label.Name): $($label.Description.Length) characters"
    }
    Write-Host "Shorten these descriptions before running label setup."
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
    $existingJson = & gh label list --limit 200 --json name 2> $null
    $labelListExitCode = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $oldPreference
}
if ($labelListExitCode -ne 0) {
    Write-Host "Could not read labels from GitHub."
    exit 1
}

$existingLabels = @()
if ($existingJson) {
    $existingLabels = @($existingJson | ConvertFrom-Json | ForEach-Object { $_.name })
}

foreach ($label in $labels) {
    if ($existingLabels -contains $label.Name) {
        Write-Host "Updating label: $($label.Name)"
        $labelExitCode = Invoke-VisibleNative { gh label edit $label.Name --description $label.Description --color $label.Color }
    }
    else {
        Write-Host "Creating label: $($label.Name)"
        $labelExitCode = Invoke-VisibleNative { gh label create $label.Name --description $label.Description --color $label.Color }
    }

    if ($labelExitCode -ne 0) {
        Write-Host "Failed while processing label: $($label.Name)"
        exit 1
    }
}

Write-Host ""
Write-Host "Label setup complete."
