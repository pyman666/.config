<#
.SYNOPSIS
  Sync configuration files between this repo and their native (live) paths.

.DESCRIPTION
  One-way copy along a fixed source->target table. The NATIVE (live) paths
  are the source of truth; the repo is the backup. Never commits.

  Direction (git semantics):
    (default) push : native -> repo   back up live configs into the repo
    -Pull          : repo   -> native  restore repo copies onto live paths

  Run with no args to back up. Use -Pull only to restore onto a new machine
  or to roll back. Always run -WhatIf first if unsure. After a push, review
  `git status` and commit manually; the script never commits.

.PARAMETER Pull
  Copy repo -> native (restore) instead of the default native -> repo (backup).

.PARAMETER WhatIf
  Print planned actions without copying anything.

.PARAMETER Verbose
  Also list files that are already identical (skipped).

.EXAMPLE
  .\sync.ps1 -WhatIf        # preview backup (native -> repo)
  .\sync.ps1                # back up live configs into the repo
  .\sync.ps1 -Pull -WhatIf  # preview restore (repo -> native)
  .\sync.ps1 -Pull          # restore repo copies onto live paths

.NOTES
  Secrets and machine-specific absolute paths must NOT be committed. Files
  that contain them belong in local/ (gitignored by the leading * rule) or
  need .example sanitization before being added to the sync table.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
  [switch]$Pull
)

$ErrorActionPreference = 'Stop'

$repo = $PSScriptRoot
$copilotHome = if ($env:COPILOT_HOME) { $env:COPILOT_HOME } else { Join-Path $env:USERPROFILE '.copilot' }

# repo-relative path -> native absolute path.
# Native (live) paths are the source of truth; the repo holds the backup.
# Default direction copies native -> repo (push/backup). -Pull reverses it.
$map = [ordered]@{
  'claude/settings.json' = Join-Path $env:USERPROFILE '.claude\settings.json'
  'copilot/settings.json' = Join-Path $copilotHome 'settings.json'
  'opencode/opencode.json' = Join-Path $env:USERPROFILE '.config\opencode\opencode.json'
  'pi/models.json'     = Join-Path $env:USERPROFILE '.pi\agent\models.json'
  'pi/settings.json'   = Join-Path $env:USERPROFILE '.pi\agent\settings.json'
  'agy/config.json'   = Join-Path $env:USERPROFILE '.gemini\config\config.json'
  'agy/GEMINI.md'   = Join-Path $env:USERPROFILE '.gemini\config\GEMINI.md'
  'vscode/settings.json' = Join-Path $env:APPDATA 'Code\User\settings.json'
  # 'git/gitconfig' intentionally NOT synced: the live ~/.gitconfig contains
  # Bosch-internal URLs and a work email that must not land in the personal
  # GitHub repo. Re-add only if you sanitize it first.
  'windows-terminal/settings.json' = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
  'wezterm/wezterm.lua' = Join-Path $env:USERPROFILE '.config\wezterm\wezterm.lua'
  # Windows herdr reads %APPDATA%\herdr\config.toml; the XDG-style
  # ~/.config/herdr/config.toml is NOT read on Windows.
  'herdr/config.toml'  = Join-Path $env:APPDATA 'herdr\config.toml'
}

# pwsh profile and vimrc are NOT in this table: they are deployed as one-line
# dot-source stubs that point at the repo copy, so the repo file is the live
# one and needs no syncing. See AGENTS.md section 5.

function Test-SameFile([string]$a, [string]$b) {
  if (-not (Test-Path $a) -or -not (Test-Path $b)) { return $false }
  return (Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash -eq `
         (Get-FileHash -LiteralPath $b -Algorithm SHA256).Hash
}

function Copy-One([string]$src, [string]$dst) {
  $dstDir = Split-Path -Parent $dst
  if (-not (Test-Path $dstDir)) {
    New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
  }
  Copy-Item -LiteralPath $src -Destination $dst -Force
}

$changed = 0
$skipped = 0
$missing = 0

foreach ($entry in $map.GetEnumerator()) {
  $relPath = $entry.Key
  $repoPath = Join-Path $repo $relPath
  $nativePath = $entry.Value

  if ($Pull) {
    $src = $repoPath; $dst = $nativePath; $srcLabel = 'repo'; $dstLabel = 'native'
  } else {
    $src = $nativePath; $dst = $repoPath; $srcLabel = 'native'; $dstLabel = 'repo'
  }

  if (-not (Test-Path $src)) {
    Write-Host "[MISS] $relPath  ($srcLabel side not found: $src)" -ForegroundColor Yellow
    $missing++
    continue
  }

  if (Test-SameFile $src $dst) {
    if ($VerbosePreference -eq 'Continue') {
      Write-Host "[SKIP] $relPath  (identical)" -ForegroundColor DarkGray
    }
    $skipped++
    continue
  }

  if ($PSCmdlet.ShouldProcess($relPath, "$srcLabel -> $dstLabel")) {
    Copy-One $src $dst
    Write-Host "[SYNC] $relPath  ($srcLabel -> $dstLabel)" -ForegroundColor Green
    $changed++
  }
}

Write-Host ''
Write-Host "Done. changed=$changed skipped=$skipped missing=$missing" -ForegroundColor Cyan

if (-not $Pull -and $changed -gt 0) {
  Write-Host 'Backed up native configs into the repo. This script never commits - review then commit:' -ForegroundColor Cyan
  Write-Host '  git -C $repo status --short; git -C $repo diff' -ForegroundColor Cyan
}
if ($Pull -and $changed -gt 0) {
  Write-Host 'Restored repo copies onto live paths.' -ForegroundColor Cyan
}
