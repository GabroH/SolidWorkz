<#
.SYNOPSIS
    Create the labels and milestones used by the project on GitHub.

.DESCRIPTION
    Optional. Requires the GitHub CLI (gh) installed and authenticated with
    admin access to the repository. It is idempotent: existing labels are
    updated, existing milestones are left alone. It does not touch branch
    protection; that checklist is printed at the end.

.EXAMPLE
    gh auth login
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-GitHub.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$gh = Get-Command gh -ErrorAction SilentlyContinue
if (-not $gh) {
    throw 'GitHub CLI not found. Install it from https://cli.github.com/ then run "gh auth login".'
}

gh auth status 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw 'GitHub CLI is not authenticated. Run "gh auth login" first.'
}

$repo = (gh repo view --json nameWithOwner --jq '.nameWithOwner' 2>$null)
if (-not $repo) {
    throw 'Cannot determine the repository. Run this script inside the SolidWorkz clone.'
}
Write-Host ("  Repository: " + $repo) -ForegroundColor Cyan

$labels = @(
    @{ Name = 'design';      Color = '1D76DB'; Description = 'Geometry or assembly change' },
    @{ Name = 'bug';         Color = 'D73A4A'; Description = 'Something is broken' },
    @{ Name = 'task';        Color = '0E8A16'; Description = 'Non-CAD work' },
    @{ Name = 'lock';        Color = 'FBCA04'; Description = 'A CAD file is claimed; do not edit it' },
    @{ Name = 'docs';        Color = '0075CA'; Description = 'Documentation only' },
    @{ Name = 'bom';         Color = '5319E7'; Description = 'Bill of materials / purchasing' },
    @{ Name = 'blocked';     Color = 'B60205'; Description = 'Waiting on a decision, part or person' },
    @{ Name = 'needs-review'; Color = 'F9D0C4'; Description = 'PR is ready for a reviewer' },
    @{ Name = 'p1';          Color = 'B60205'; Description = 'Do this first' },
    @{ Name = 'p2';          Color = 'D93F0B'; Description = 'Normal priority' },
    @{ Name = 'p3';          Color = 'FBCA04'; Description = 'Nice to have' }
)

Write-Host ''
Write-Host '  Labels' -ForegroundColor Cyan
foreach ($label in $labels) {
    gh label create $label.Name --color $label.Color --description $label.Description --force 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host ("    ok  " + $label.Name)
    }
    else {
        Write-Warning ("    failed  " + $label.Name)
    }
}

$milestones = @(
    @{ Title = 'M0 - Kickoff';         Description = 'Repo set up, team onboarded, drivetrain concept chosen' },
    @{ Title = 'M1 - Concept review';  Description = 'Layout assembly, mass budget, major interfaces agreed' },
    @{ Title = 'M2 - Detailed design'; Description = 'Every part modeled, drawings and BOM complete' },
    @{ Title = 'M3 - Build';           Description = 'Parts received/printed, assembly fits, wiring clearance checked' },
    @{ Title = 'M4 - Competition';     Description = 'Robot tested, spare parts packed, release tagged' }
)

Write-Host ''
Write-Host '  Milestones' -ForegroundColor Cyan
$existing = @()
try {
    $existingJson = gh api "repos/$repo/milestones?state=all&per_page=100" 2>$null
    if ($existingJson) {
        $existing = @($existingJson | ConvertFrom-Json | ForEach-Object { $_.title })
    }
}
catch {
    $existing = @()
}

foreach ($milestone in $milestones) {
    if ($existing -contains $milestone.Title) {
        Write-Host ("    skip  " + $milestone.Title + ' (already exists)')
        continue
    }
    gh api -X POST "repos/$repo/milestones" -f title=$milestone.Title -f description=$milestone.Description 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host ("    ok    " + $milestone.Title)
    }
    else {
        Write-Warning ("    failed  " + $milestone.Title)
    }
}

Write-Host ''
Write-Host '  Branch protection (do this in the browser)' -ForegroundColor Cyan
Write-Host '  Settings -> Branches -> Add branch protection rule -> main:'
Write-Host '    [x] Require a pull request before merging (1 approval)'
Write-Host '    [x] Dismiss stale approvals when new commits are pushed'
Write-Host '    [x] Require status checks: CAD files are in Git LFS'
Write-Host '    [x] Require conversation resolution'
Write-Host '    [x] Do not allow bypassing the above settings'
Write-Host '    [ ] Allow force pushes (leave OFF)'
Write-Host '    [ ] Allow deletions (leave OFF)'
Write-Host ''
