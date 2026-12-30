# Requires -Version 5.1
<#
.SYNOPSIS
  Install the canonical clean-ui-ux skill for Claude Code, Codex, OpenCode, Antigravity, and OMP.
.EXAMPLE
  ./install.ps1 -All
  ./install.ps1 -Agent claude,codex -Scope project -Target C:\src\app
  ./install.ps1 -All -Copy
  ./install.ps1 -All -Uninstall
#>
[CmdletBinding()]
param(
  [string[]]$Agent = @(),
  [switch]$All,
  [ValidateSet('project', 'global')]
  [string]$Scope = 'global',
  [string]$Target = '',
  [switch]$Copy,
  [switch]$Force,
  [switch]$Uninstall,
  [switch]$DryRun,
  [switch]$Help
)

$ErrorActionPreference = 'Stop'
$AllAgents = @('claude', 'codex', 'opencode', 'antigravity', 'omp')
$Marker = '.clean-ui-ux-origin'
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Src = Join-Path $RepoRoot 'skills/clean-ui-ux'

if ($Help) {
  @'
clean-ui-ux installer (Windows PowerShell)

Usage:
  ./install.ps1 [-Agent <claude|codex|opencode|antigravity|omp|all>[,...]] [-All]
                [-Scope global|project] [-Target <path>] [-Copy] [-Force]
                [-Uninstall] [-DryRun] [-Help]

Defaults: -Scope global, -Agent = all five agents, symlink install.
Project scope deduplicates codex and antigravity onto <target>/.agents/skills/clean-ui-ux.
Existing paths not managed by this repo are skipped unless -Force is passed.
-Uninstall removes only symlinks / managed copies pointing at this repo.
Write access to every destination is checked before anything changes; if one is
not writable, the installer exits non-zero without modifying any destination.
'@
  exit 0
}

function Fail([string]$Message) { [Console]::Error.WriteLine("error: $Message"); exit 1 }
function Say([string]$Message) { Write-Host $Message }
function Warn([string]$Message) { Write-Warning $Message }
function Get-NormalizedPath([string]$Path) {
  $full = (Resolve-Path -LiteralPath $Path).ProviderPath
  if ($full.Length -gt 3) { $full = $full.TrimEnd('\', '/') }
  return $full
}

if (-not (Test-Path -LiteralPath (Join-Path $Src 'SKILL.md'))) {
  Fail "canonical skill not found at $Src"
}
$SrcReal = Get-NormalizedPath $Src

# Resolve agent list.
$Requested = @()
if ($Agent.Count -eq 0 -or $All) {
  $Requested = $AllAgents
} else {
  foreach ($a in $Agent) {
    if ($a -eq 'all') { $Requested += $AllAgents }
    elseif ($AllAgents -contains $a) { $Requested += $a }
    else { Fail "unknown agent '$a' (expected: claude, codex, opencode, antigravity, omp, all)" }
  }
}
$Requested = @($Requested | Select-Object -Unique)

# Resolve scope / target.
$HomeDir = $env:USERPROFILE
if ($Scope -eq 'project') {
  if ([string]::IsNullOrWhiteSpace($Target)) { $Target = (Get-Location).Path }
  if (-not (Test-Path -LiteralPath $Target -PathType Container)) { Fail "target directory does not exist: $Target" }
  $Target = Get-NormalizedPath $Target
} elseif (-not [string]::IsNullOrWhiteSpace($Target)) {
  Fail '-Target is only valid with -Scope project'
}

function Get-Destination([string]$Name) {
  if ($Scope -eq 'global') {
    $root = switch ($Name) {
      'claude' { Join-Path $HomeDir '.claude' }
      'codex' { Join-Path $HomeDir '.agents' }
      'opencode' { Join-Path $HomeDir '.config/opencode' }
      'antigravity' { Join-Path $HomeDir '.gemini/config' }
      'omp' { Join-Path $HomeDir '.omp/agent' }
    }
    return (Join-Path $root 'skills/clean-ui-ux')
  }
  $projectRoot = switch ($Name) {
    'claude' { '.claude' }
    'codex' { '.agents' }
    'opencode' { '.opencode' }
    'antigravity' { '.agents' }
    'omp' { '.omp' }
  }
  return (Join-Path (Join-Path $Target $projectRoot) 'skills/clean-ui-ux')
}

# Deduplicate destinations; collect agent labels per destination.
$Destinations = [ordered]@{}
foreach ($name in $Requested) {
  $dest = Get-Destination $name
  $key = $dest.ToLowerInvariant()
  if ($Destinations.Contains($key)) {
    $Destinations[$key].Agents = "$($Destinations[$key].Agents),$name"
  } else {
    $Destinations[$key] = [pscustomobject]@{ Path = $dest; Agents = $name }
  }
}

function Get-LinkItem([string]$Path) {
  try { return Get-Item -LiteralPath $Path -Force -ErrorAction Stop } catch { return $null }
}

function Test-OurLink([string]$Path) {
  $item = Get-LinkItem $Path
  if ($null -eq $item -or -not $item.LinkType) { return $false }
  try {
    $resolved = Get-NormalizedPath $Path
    return ($resolved -eq $SrcReal)
  } catch { return $false }
}

function Test-ManagedCopy([string]$Path) {
  $item = Get-LinkItem $Path
  if ($null -eq $item -or $item.LinkType -or -not $item.PSIsContainer) { return $false }
  $markerPath = Join-Path $Path $Marker
  if (-not (Test-Path -LiteralPath $markerPath -PathType Leaf)) { return $false }
  $origin = (Get-Content -LiteralPath $markerPath -TotalCount 1 -ErrorAction SilentlyContinue)
  return ($origin -eq $SrcReal)
}

function Test-InstallWouldSkip([string]$Path) {
  $existing = Get-LinkItem $Path
  if ($null -eq $existing) { return $false }
  if ($Force) { return $false }
  if (Test-OurLink $Path) { return $false }
  if (Test-ManagedCopy $Path) { return $false }
  return $true
}

function Get-WritableAncestor([string]$Path) {
  $p = $Path
  while (-not (Test-Path -LiteralPath $p)) {
    $parent = Split-Path -Parent $p
    if ([string]::IsNullOrEmpty($parent) -or $parent -eq $p) { break }
    $p = $parent
  }
  return $p
}

function Test-DirectoryWritable([string]$Dir) {
  if (-not (Test-Path -LiteralPath $Dir -PathType Container)) { return $false }
  $probe = Join-Path $Dir ('.clean-ui-ux-write-probe-' + [guid]::NewGuid().ToString('N'))
  try {
    [System.IO.File]::WriteAllText($probe, '')
    [System.IO.File]::Delete($probe)
    return $true
  } catch {
    return $false
  }
}

function Remove-Target([string]$Path, [string]$Reason) {
  if ($DryRun) { Say "[dry-run] would remove $Path ($Reason)"; return }
  $item = Get-LinkItem $Path
  if ($null -ne $item -and $item.PSIsContainer -and -not $item.LinkType) {
    Remove-Item -LiteralPath $Path -Recurse -Force
  } else {
    Remove-Item -LiteralPath $Path -Force
  }
  Say "removed $Path ($Reason)"
}

function Install-One([string]$Path, [string]$Labels) {
  $existing = Get-LinkItem $Path
  $existed = $false

  if ($null -ne $existing) {
    if (Test-OurLink $Path) {
      $existed = $true
      Remove-Target $Path 'existing link to this repo'
    } elseif (Test-ManagedCopy $Path) {
      $existed = $true
      Remove-Target $Path 'existing managed copy'
    } elseif ($Force) {
      Remove-Target $Path 'existing path (-Force)'
    } else {
      Warn "$Path exists and is not managed by this repo; skipping (use -Force to replace)"
      return
    }
  }

  if ($DryRun) {
    if ($Copy) { Say "[dry-run] would copy $SrcReal -> $Path ($Labels)" }
    else { Say "[dry-run] would symlink $Path -> $SrcReal ($Labels)" }
    return
  }

  $parent = Split-Path -Parent $Path
  if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }

  if ($Copy) {
    try {
      New-Item -ItemType Directory -Path $Path -Force | Out-Null
      Get-ChildItem -LiteralPath $SrcReal -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $Path -Recurse -Force
      }
      Set-Content -LiteralPath (Join-Path $Path $Marker) -Value $SrcReal
    } catch {
      Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction SilentlyContinue
      throw
    }
    if ($existed) { Say "updated copy: $Path ($Labels)" } else { Say "copied: $Path ($Labels)" }
    return
  }

  try {
    New-Item -ItemType SymbolicLink -Path $Path -Target $SrcReal -ErrorAction Stop | Out-Null
  } catch {
    New-Item -ItemType Junction -Path $Path -Target $SrcReal -ErrorAction Stop | Out-Null
  }
  if ($existed) { Say "updated symlink: $Path -> $SrcReal ($Labels)" }
  else { Say "symlinked: $Path -> $SrcReal ($Labels)" }
}

function Uninstall-One([string]$Path, [string]$Labels) {
  $existing = Get-LinkItem $Path
  if ($null -eq $existing) { Say "not installed: $Path ($Labels)"; return }
  if ($existing.LinkType) {
    if (Test-OurLink $Path) { Remove-Target $Path 'link to this repo' }
    else { Say "skip: $Path is a link managed elsewhere ($Labels)" }
    return
  }
  if (Test-ManagedCopy $Path) { Remove-Target $Path 'managed copy of this repo'; return }
  Say "skip: $Path exists and is not managed by this repo ($Labels)"
}

$Problems = 0
foreach ($entry in $Destinations.Values) {
  if ($Uninstall) {
    if (-not (Test-OurLink $entry.Path) -and -not (Test-ManagedCopy $entry.Path)) { continue }
  } elseif (Test-InstallWouldSkip $entry.Path) {
    continue
  }
  $ancestor = Get-WritableAncestor (Split-Path -Parent $entry.Path)
  if (-not (Test-DirectoryWritable $ancestor)) {
    Warn "cannot write to $ancestor (needed for $($entry.Path))"
    $Problems++
  }
}
if ($Problems -gt 0) {
  [Console]::Error.WriteLine("error: $Problems destination(s) are not writable; nothing was changed.")
  [Console]::Error.WriteLine('hint: fix permissions on the directories above, or install with -Scope project -Target <dir>.')
  exit 1
}

$Failed = 0
foreach ($entry in $Destinations.Values) {
  try {
    if ($Uninstall) { Uninstall-One $entry.Path $entry.Agents }
    else { Install-One $entry.Path $entry.Agents }
  } catch {
    $Failed++
    Warn "target failed: $($entry.Path) ($($_.Exception.Message))"
  }
}

if ($Failed -gt 0) {
  [Console]::Error.WriteLine("error: $Failed target(s) failed; see warnings above.")
  exit 1
}

if (-not $Uninstall) {
  Say ''
  Say 'Invoke clean-ui-ux:'
  foreach ($name in $Requested) {
    switch ($name) {
      'claude' { Say '  Claude Code  /clean-ui-ux                  (start a new session if it does not appear)' }
      'codex' { Say '  Codex        /skills or $clean-ui-ux        (restart Codex if it does not appear)' }
      'opencode' { Say '  OpenCode     auto, or @clean-ui-ux (v2)    (reload or start a new session)' }
      'antigravity' { Say '  Antigravity  auto, /clean-ui-ux, or /skills reload' }
      'omp' { Say '  OMP          /skill:clean-ui-ux            (restart omp if it does not appear)' }
    }
  }
  Say ''
  Say 'If any target above was skipped, resolve it and re-run.'
}
