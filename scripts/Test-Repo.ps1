<#
.SYNOPSIS
    Check that CAD binaries are stored in Git LFS and that no oversized
    non-LFS files were committed.

.DESCRIPTION
    Runs offline against the local repository. It does not download LFS
    objects and does not modify anything. Exit code 0 means the repository
    is healthy; exit code 1 means at least one problem was found.

.PARAMETER MaxNonLfsMB
    Largest file allowed outside LFS, in megabytes. Default 5.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Repo.ps1
#>
[CmdletBinding()]
param(
    [int]$MaxNonLfsMB = 5
)

$ErrorActionPreference = 'Stop'
$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) {
    Write-Error 'Not inside a Git repository.'
    exit 2
}
Push-Location $repoRoot

try {
    $cadExtensions = @(
        '.sldprt', '.sldasm', '.slddrw', '.sldlfp', '.sldblk',
        '.prtdot', '.asmdot', '.drwdot', '.slddrt',
        '.sldbomtbt', '.sldholtbt', '.sldwldtbt',
        '.step', '.stp', '.iges', '.igs', '.x_t', '.x_b', '.jt', '.3dxml',
        '.stl', '.3mf', '.obj', '.dwg', '.dxf'
    )

    $tracked = @(git ls-files)
    if ($LASTEXITCODE -ne 0) { throw 'git ls-files failed.' }

    $lfsNames = @()
    try {
        $lfsNames = @(git lfs ls-files --name-only 2>$null)
    }
    catch {
        $lfsNames = @()
    }

    $lfsSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($name in $lfsNames) {
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        [void]$lfsSet.Add(($name -replace '\\', '/'))
    }

    $problems = New-Object 'System.Collections.Generic.List[string]'
    $warnings = New-Object 'System.Collections.Generic.List[string]'
    $rows = New-Object 'System.Collections.Generic.List[object]'

    $cadCount = 0
    $lfsCadCount = 0

    foreach ($file in $tracked) {
        $ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()
        if ($cadExtensions -notcontains $ext) { continue }

        $cadCount++
        $normalized = $file -replace '\\', '/'
        $attrLine = (git check-attr filter -- $file) -join ''
        $attrLfs = $attrLine -match 'filter:\s*lfs'
        $inLfs = $lfsSet.Contains($normalized)

        $status = 'OK'
        if (-not $attrLfs) {
            $problems.Add("NOT MATCHED by .gitattributes: $file (add a pattern before committing)")
            $status = 'NO-ATTR'
        }
        elseif (-not $inLfs) {
            $problems.Add("NOT IN LFS: $file (committed as a normal Git object)")
            $status = 'NO-LFS'
        }
        else {
            $lfsCadCount++
            $item = Get-Item -LiteralPath $file -ErrorAction SilentlyContinue
            if ($item -and $item.Length -lt 200) {
                $firstLine = Get-Content -LiteralPath $file -TotalCount 1 -ErrorAction SilentlyContinue
                if ($firstLine -like 'version https://git-lfs.github.com/*') {
                    $warnings.Add("POINTER ONLY: $file (run 'git lfs pull')")
                    $status = 'POINTER'
                }
            }
        }

        $sizeText = ''
        $item = Get-Item -LiteralPath $file -ErrorAction SilentlyContinue
        if ($item) { $sizeText = ('{0:N0} KB' -f ($item.Length / 1KB)) }

        $rows.Add([pscustomobject]@{
            Status = $status
            Size   = $sizeText
            File   = $file
        })
    }

    $limitBytes = [int64]$MaxNonLfsMB * 1MB
    foreach ($file in $tracked) {
        $normalized = $file -replace '\\', '/'
        if ($lfsSet.Contains($normalized)) { continue }

        $size = 0
        try { $size = [int64](git cat-file -s ":$file") } catch { continue }
        if ($size -gt $limitBytes) {
            $mb = [math]::Round($size / 1MB, 1)
            $problems.Add("OVERSIZED outside LFS: $file ($mb MB > $MaxNonLfsMB MB)")
        }
    }

    Write-Host ''
    Write-Host '  SolidWorkz repository health check' -ForegroundColor Cyan
    Write-Host '  ---------------------------------' -ForegroundColor Cyan
    Write-Host ("  Repository : " + $repoRoot)
    Write-Host ("  CAD files  : {0} tracked, {1} in LFS" -f $cadCount, $lfsCadCount)
    Write-Host ''

    if ($rows.Count -gt 0) {
        $rows | Format-Table -AutoSize | Out-String | Write-Host
    }
    else {
        Write-Host '  No CAD files tracked yet.' -ForegroundColor Yellow
    }

    foreach ($warning in $warnings) {
        Write-Host ("  WARN  " + $warning) -ForegroundColor Yellow
    }
    foreach ($problem in $problems) {
        Write-Host ("  FAIL  " + $problem) -ForegroundColor Red
    }

    Write-Host ''
    if ($problems.Count -gt 0) {
        Write-Host ("  Result: {0} problem(s). Fix them before pushing." -f $problems.Count) -ForegroundColor Red
        exit 1
    }

    if ($warnings.Count -gt 0) {
        Write-Host '  Result: files are tracked correctly, but some content is not downloaded.' -ForegroundColor Yellow
    }
    else {
        Write-Host '  Result: OK. Every CAD file is stored in Git LFS.' -ForegroundColor Green
    }
    exit 0
}
finally {
    Pop-Location
}
