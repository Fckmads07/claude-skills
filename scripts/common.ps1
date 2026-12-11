# Shared helpers for install.ps1 and update.ps1. Not meant to be run on its own.

$script:Repo = Split-Path -Parent $PSScriptRoot
$script:ManifestPath = Join-Path $script:Repo 'plugins.json'
$script:ClaudeSkills = Join-Path $HOME '.claude\skills'

function Assert-ClaudeCli {
  if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    throw 'The claude CLI was not found. Install Claude Code first: https://claude.com/claude-code'
  }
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
    & node -e "const fs=require('fs'),p=process.argv[1];fs.writeFileSync(p,JSON.stringify(JSON.parse(fs.readFileSync(p,'utf8').replace(/^﻿/,'')),null,2)+'\n')" $script:ManifestPath
  }
}

function Get-ClaudeJson([string[]]$CliArgs) {
  $out = (& claude @CliArgs) -join "`n"
  if ($LASTEXITCODE -ne 0) { throw "claude $($CliArgs -join ' ') failed:`n$out" }
  # Windows PowerShell 5.1 returns a JSON array as one object; unroll it
  # so callers get one item per element.
  foreach ($item in ($out | ConvertFrom-Json)) { $item }
}

# Links every skills/<name>/ folder that has a SKILL.md into ~/.claude/skills/<name>.
function Sync-SkillLinks {
  New-Item -ItemType Directory -Force $script:ClaudeSkills | Out-Null
  $skillDirs = @(Get-ChildItem -Directory (Join-Path $script:Repo 'skills') -ErrorAction SilentlyContinue |
    Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') })
  if ($skillDirs.Count -eq 0) { Write-Host '  (no skills in skills/ yet)'; return }
  foreach ($s in $skillDirs) {
    $target = Join-Path $script:ClaudeSkills $s.Name
    if (Test-Path $target) {
      $item = Get-Item $target -Force
      if ($item.LinkType -eq 'Junction' -and @($item.Target) -contains $s.FullName) {
        Write-Host "  ok    $($s.Name)"
      } else {
        Write-Warning "skip  $($s.Name): $target already exists and is not a link to this repo. Move it away and run again."
      }
    } else {
      New-Item -ItemType Junction -Path $target -Target $s.FullName | Out-Null
      Write-Host "  link  $($s.Name)"
    }
  }
}
