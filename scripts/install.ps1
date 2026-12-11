<#
.SYNOPSIS
  Installs everything in this repo into Claude Code on this computer.

.DESCRIPTION
  1. Adds every marketplace listed in plugins.json.
  2. Installs every plugin listed in plugins.json (user scope).
  3. Initialises the git submodules in vendor/, then links every folder in
     skills/ and every entry in skills.json into ~/.claude/skills/ with a
     directory junction, so the copy Claude uses is always this repo's copy.

  Safe to run again: anything already there is skipped.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\install.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')

Assert-ClaudeCli
$Manifest = Read-Manifest

Write-Host '== Marketplaces' -ForegroundColor Cyan
$known = @(Get-ClaudeJson @('plugin', 'marketplace', 'list', '--json') | ForEach-Object { $_.name })
foreach ($m in $Manifest.marketplaces) {
  if ($known -contains $m.name) {
    Write-Host "  ok    $($m.name)"
  } else {
    Write-Host "  add   $($m.name) ($($m.source))"
    & claude plugin marketplace add $m.source
    Test-LastExit "claude plugin marketplace add $($m.source)"
  }
}

Write-Host '== Plugins' -ForegroundColor Cyan
$installed = @(Get-ClaudeJson @('plugin', 'list', '--json') | ForEach-Object { $_.id })
foreach ($p in $Manifest.plugins) {
  if ($installed -contains $p.id) {
    Write-Host "  ok    $($p.id)"
  } else {
    Write-Host "  add   $($p.id)"
    & claude plugin install $p.id
    Test-LastExit "claude plugin install $($p.id)"
  }
}

Write-Host '== Skills' -ForegroundColor Cyan
& git -C $Repo submodule update --init
Test-LastExit 'git submodule update --init'
Sync-SkillLinks

Complete-Run 'Done. Start a new Claude Code session to load new plugins and skills.'
