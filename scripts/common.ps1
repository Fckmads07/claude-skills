# Shared helpers for install.ps1 and update.ps1. Not meant to be run on its own.

$script:Repo = Split-Path -Parent $PSScriptRoot
$script:ManifestPath = Join-Path $script:Repo 'plugins.json'
$script:ClaudeSkills = Join-Path $HOME '.claude\skills'

function Assert-ClaudeCli {
  if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    throw 'The claude CLI was not found. Install Claude Code first: https://claude.com/claude-code'
  }
}

# Native commands (git, claude) don't stop the script when they fail, even with
# $ErrorActionPreference = 'Stop'. Call this right after one to record a failure.
$script:Failed = @()
function Test-LastExit([string]$What) {
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "$What failed (exit code $LASTEXITCODE)."
    $script:Failed += $What
  }
}

# Ends the script: exit code 1 and a list of what failed, if anything did.
function Complete-Run([string]$DoneMessage) {
  Write-Host ''
  if ($script:Failed.Count) {
    Write-Warning ("These steps failed: " + ($script:Failed -join '; ') + '. Fix them and run the script again (it skips what is already done).')
    exit 1
  }
  Write-Host $DoneMessage -ForegroundColor Green
}

function Read-Manifest {
  Get-Content -Raw -Encoding UTF8 $script:ManifestPath | ConvertFrom-Json
}

function Save-Manifest($Manifest) {
  $json = $Manifest | ConvertTo-Json -Depth 10
  # Write UTF-8 without a BOM so the file stays clean on GitHub.
  [System.IO.File]::WriteAllText($script:ManifestPath, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
  # Windows PowerShell 5.1 indents JSON oddly; re-indent it with Node when present.
  if (Get-Command node -ErrorAction SilentlyContinue) {
    & node -e "const fs=require('fs'),p=process.argv[1];fs.writeFileSync(p,JSON.stringify(JSON.parse(fs.readFileSync(p,'utf8').replace(/^\uFEFF/,'')),null,2)+'\n')" $script:ManifestPath
  }
}

function Get-ClaudeJson([string[]]$CliArgs) {
  $out = (& claude @CliArgs) -join "`n"
  if ($LASTEXITCODE -ne 0) { throw "claude $($CliArgs -join ' ') failed:`n$out" }
  # Windows PowerShell 5.1 returns a JSON array as one object; unroll it
  # so callers get one item per element.
  foreach ($item in ($out | ConvertFrom-Json)) { $item }
}

function Read-SkillsManifest {
  $path = Join-Path $script:Repo 'skills.json'
  if (-not (Test-Path $path)) { return @() }
  @((Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json).skills)
}

# Every skill to link: my own skills/<name>/ folders, plus the entries in skills.json
# (skills by other people, kept as submodules in vendor/).
function Get-SkillSources {
  foreach ($d in (Get-ChildItem -Directory (Join-Path $script:Repo 'skills') -ErrorAction SilentlyContinue)) {
    if (Test-Path (Join-Path $d.FullName 'SKILL.md')) { [pscustomobject]@{ Name = $d.Name; Path = $d.FullName } }
  }
  foreach ($s in (Read-SkillsManifest)) {
    [pscustomobject]@{ Name = $s.name; Path = (Join-Path $script:Repo ($s.path -replace '/', '\')) }
  }
}

# Links every skill into ~/.claude/skills/<name> with a directory junction.
function Sync-SkillLinks {
  New-Item -ItemType Directory -Force $script:ClaudeSkills | Out-Null
  $sources = @(Get-SkillSources)
  if ($sources.Count -eq 0) { Write-Host '  (no skills yet)'; return }
  foreach ($s in $sources) {
    if (-not (Test-Path (Join-Path $s.Path 'SKILL.md'))) {
      Write-Warning "skip  $($s.Name): no SKILL.md in $($s.Path). Run: git submodule update --init"
      continue
    }
    $target = Join-Path $script:ClaudeSkills $s.Name
    if (Test-Path $target) {
      $item = Get-Item $target -Force
      if ($item.LinkType -eq 'Junction' -and @($item.Target) -contains $s.Path) {
        Write-Host "  ok    $($s.Name)"
      } else {
        Write-Warning "skip  $($s.Name): $target already exists and is not a link to this repo. Move it away and run again."
      }
    } else {
      New-Item -ItemType Junction -Path $target -Target $s.Path | Out-Null
      Write-Host "  link  $($s.Name)"
    }
  }
}
