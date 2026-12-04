<#
.SYNOPSIS
    Prepare a fresh clone of the SolidWorkz repository.

.DESCRIPTION
    Verifies Git and Git LFS, enables the LFS filters for this clone,
    downloads the CAD content, and runs the repository health check.
    Safe to run more than once.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-Repo.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot

try {
    Write-Host ''
    Write-Host '  SolidWorkz - repository setup' -ForegroundColor Cyan
    Write-Host '  -----------------------------' -ForegroundColor Cyan

    $git = Get-Command git -ErrorAction SilentlyContinue
    if (-not $git) {
        throw 'Git is not installed. Install Git for Windows from https://git-scm.com/download/win and reopen the terminal.'
    }

    $lfs = Get-Command git-lfs -ErrorAction SilentlyContinue
    if (-not $lfs) {
        throw 'Git LFS is not installed. Install it with "git lfs install" or reinstall Git for Windows with LFS enabled.'
    }

    Write-Host ("  Git      : " + (git --version))
    Write-Host ("  Git LFS  : " + (git lfs version 2>&1 | Select-Object -First 1))

    $top = git rev-parse --show-toplevel 2>$null
    if (-not $top) {
        throw "This folder is not a Git repository: $repoRoot"
    }

    Write-Host '  Enabling LFS filters for this clone...'
    git lfs install --local
    if ($LASTEXITCODE -ne 0) { throw 'git lfs install --local failed.' }

    Write-Host '  Downloading CAD content (git lfs pull)...'
    git lfs pull
    if ($LASTEXITCODE -ne 0) {
        Write-Warning 'git lfs pull failed. You may be offline or out of LFS bandwidth; run "git lfs pull" again later.'
    }

    $remote = git remote get-url origin 2>$null
    if ($remote) {
        Write-Host ("  Remote   : " + $remote)
    }
    else {
        Write-Warning 'No "origin" remote is configured. Add it with: git remote add origin https://github.com/GabroH/SolidWorkz.git'
    }

    Write-Host ''
    Write-Host '  Running repository health check...' -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot 'Test-Repo.ps1')
    $checkExit = $LASTEXITCODE

    Write-Host ''
    if ($checkExit -eq 0) {
        Write-Host '  Ready. Read docs/WORKFLOW.md, claim a [LOCK] issue, then start a branch.' -ForegroundColor Green
    }
    else {
        Write-Warning 'The health check reported problems above. Fix them before committing CAD.'
    }

    exit $checkExit
}
finally {
    Pop-Location
}
