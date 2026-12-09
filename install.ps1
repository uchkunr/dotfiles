#Requires -Version 7
<#
  Symlink dotfiles on Windows. Symlinks need Developer Mode or an elevated shell.
  Anything already in the way is moved to <name>.bak-<timestamp>.
#>
$ErrorActionPreference = 'Stop'
$Dot = $PSScriptRoot
$Stamp = Get-Date -Format 'yyyyMMddHHmmss'

function Set-Link([string]$Source, [string]$Target) {
  $src = Join-Path $Dot $Source
  $item = Get-Item -LiteralPath $Target -Force -ErrorAction Ignore
  if ($item -and $item.LinkTarget -eq $src) { "ok      $Target"; return }
  if ($item) {
    Move-Item -LiteralPath $Target "$Target.bak-$Stamp"
    "backup  $Target.bak-$Stamp"
  }
  New-Item -ItemType Directory -Force (Split-Path $Target) | Out-Null
  New-Item -ItemType SymbolicLink -Path $Target -Target $src | Out-Null
  "linked  $Target"
}

$platform = Join-Path $Dot 'config\alacritty\platform.toml'
Remove-Item -LiteralPath $platform -Force -ErrorAction Ignore
New-Item -ItemType SymbolicLink -Path $platform -Target 'windows.toml' | Out-Null

Set-Link 'shell\profile.ps1'    $PROFILE.CurrentUserCurrentHost
Set-Link 'shell\bashrc'         "$HOME\.bashrc"
Set-Link 'config\starship.toml' "$HOME\.config\starship.toml"
Set-Link 'config\alacritty'     "$env:APPDATA\alacritty"
Set-Link 'config\nvim'          "$env:LOCALAPPDATA\nvim"
Set-Link 'config\ccstatusline'  "$HOME\.config\ccstatusline"
