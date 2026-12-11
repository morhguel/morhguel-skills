<#
.SYNOPSIS
  Links the smart-focus skill into the Copilot skills folder and checks its dependencies.

.DESCRIPTION
  Creates (or refreshes) a directory junction <SkillsRoot>\smart-focus -> <repo>\skills\smart-focus,
  so `git pull` in this repo updates the installed skill. Warns when chief-of-staff is not installed
  anywhere smart-focus looks for it.

.PARAMETER SkillsRoot
  Folder the Copilot harness loads personal skills from. Default: ~\.copilot\skills

.PARAMETER Force
  Replace an existing smart-focus folder that is a real directory rather than a link
  (it is renamed to smart-focus.backup-<timestamp>, not deleted).
#>
[CmdletBinding()]
param(
    [string]$SkillsRoot = (Join-Path $HOME '.copilot\skills'),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'skills\smart-focus'
$skillFile = Join-Path $source 'SKILL.md'
if (-not (Test-Path $skillFile)) {
    throw "Cannot find $skillFile. Run install.ps1 from the smart-focus repo."
}

$versionLine = Select-String -Path $skillFile -Pattern '^# smart-focus (v[\d\.]+)' | Select-Object -First 1
$version = if ($versionLine) { $versionLine.Matches[0].Groups[1].Value } else { 'unknown version' }

if (-not (Test-Path $SkillsRoot)) {
    New-Item -ItemType Directory -Path $SkillsRoot | Out-Null
}

$target = Join-Path $SkillsRoot 'smart-focus'
if (Test-Path $target) {
    $item = Get-Item $target -Force
    $isLink = [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
    if ($isLink) {
        # Removing a junction removes the link only, never the files it points to.
        [IO.Directory]::Delete($target)
    }
    elseif ($Force) {
        $backup = "$target.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Rename-Item -Path $target -NewName (Split-Path $backup -Leaf)
        Write-Host "Existing folder moved to $backup"
    }
    else {
        throw "$target exists and is not a link. Re-run with -Force to move it aside."
    }
}

New-Item -ItemType Junction -Path $target -Target $source | Out-Null
Write-Host "smart-focus $version linked: $target -> $source"

$cosRoots = @(
    (Join-Path $HOME '.copilot\skills'),
    (Join-Path $HOME '.agents\skills'),
    (Join-Path $HOME '.claude\skills')
)
$cos = $cosRoots | Where-Object { Test-Path (Join-Path $_ 'chief-of-staff\SKILL.md') } | Select-Object -First 1
if ($cos) {
    Write-Host "chief-of-staff found in $cos"
}
else {
    Write-Warning ("chief-of-staff not found in {0}. Install it, or set 'dispatcher' to " +
        "smart-focus-delegation or native in a project's .github/smart-focus.md." -f ($cosRoots -join ', '))
}
