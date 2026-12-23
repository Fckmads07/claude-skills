<#
.SYNOPSIS
  Brings this repo and Claude Code up to date with each other.

.DESCRIPTION
  1. Pulls the latest commits of this repo (when it has a GitHub remote).
  2. Moves every skill submodule in vendor/ to its latest commit, refreshes
     every marketplace and updates every plugin in plugins.json.
  3. Adds any plugin installed in Claude Code but missing from plugins.json
     (plugins synced from claude.ai and those built into Claude Code are left
     out: the app manages those).
  4. Writes the installed versions back into plugins.json.
  5. Re-links skills/ and skills.json entries into ~/.claude/skills/.

  Then review the changes with `git diff` and commit them.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\update.ps1
#>
[CmdletBinding()]
param(
  # Only record what is installed; don't pull or update anything.
  [switch]$NoUpdate
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')

Assert-ClaudeCli

if (-not $NoUpdate) {
  if (& git -C $Repo remote) {
    Write-Host '== git pull' -ForegroundColor Cyan
    & git -C $Repo pull --ff-only
    if ($LASTEXITCODE -ne 0) { throw 'git pull failed. Commit or stash your local changes in this repo, then run again.' }
  }

  Write-Host '== Skill submodules (vendor/)' -ForegroundColor Cyan
  & git -C $Repo submodule update --init --remote
  Test-LastExit 'git submodule update --init --remote'

  Write-Host '== Marketplaces' -ForegroundColor Cyan
  & claude plugin marketplace update
  Test-LastExit 'claude plugin marketplace update'

  Write-Host '== Plugins' -ForegroundColor Cyan
  foreach ($p in (Read-Manifest).plugins) {
    Write-Host "  update $($p.id)"
    & claude plugin update $p.id
    Test-LastExit "claude plugin update $($p.id)"
  }
}

Write-Host '== plugins.json' -ForegroundColor Cyan
$Manifest = Read-Manifest
$changed = $false
$installed = @(Get-ClaudeJson @('plugin', 'list', '--json') | Where-Object { $_.scope -ne 'synced' -and $_.id -notlike '*@builtin' })
$marketplaces = @(Get-ClaudeJson @('plugin', 'marketplace', 'list', '--json'))

foreach ($i in $installed) {
  $entry = $Manifest.plugins | Where-Object { $_.id -eq $i.id }
  if ($entry) {
    if ($entry.version -ne $i.version) {
      Write-Host "  $($i.id): $($entry.version) -> $($i.version)"
      $entry.version = $i.version
      $changed = $true
    }
  } else {
    Write-Host "  new   $($i.id) $($i.version). Fill in its description, homepage and license in plugins.json." -ForegroundColor Yellow
    $Manifest.plugins += [pscustomobject]@{
      id          = $i.id
      description = ''
      homepage    = ''
      license     = ''
      version     = $i.version
      added       = $(if ($i.installedAt) { ([datetime]$i.installedAt).ToString('yyyy-MM-dd') } else { (Get-Date).ToString('yyyy-MM-dd') })
    }
    $changed = $true
  }
  $mpName = ($i.id -split '@')[-1]
  if (-not ($Manifest.marketplaces | Where-Object { $_.name -eq $mpName })) {
    $mp = $marketplaces | Where-Object { $_.name -eq $mpName }
    if ($mp) {
      $src = if ($mp.repo) { $mp.repo } elseif ($mp.url) { $mp.url } else { $mp.path }
      Write-Host "  new   marketplace $mpName ($src)" -ForegroundColor Yellow
      $Manifest.marketplaces += [pscustomobject]@{ name = $mpName; source = $src }
      $changed = $true
    }
  }
}

foreach ($p in $Manifest.plugins) {
  if (-not ($installed | Where-Object { $_.id -eq $p.id })) {
    Write-Warning "$($p.id) is in plugins.json but not installed here. Run scripts\install.ps1, or remove it from plugins.json."
  }
}
if ($changed) { Save-Manifest $Manifest } else { Write-Host '  up to date' }

Write-Host '== Skills' -ForegroundColor Cyan
Sync-SkillLinks

Complete-Run 'Done. Check `git status`, update README.md and CHANGELOG.md if something changed, then commit.'
