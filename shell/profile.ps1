# PowerShell 7 profile (Windows).
# Machine-only settings go in ~/.profile.local.ps1.

$env:EDITOR = 'nvim'

function Test-Command($Name) { [bool](Get-Command $Name -CommandType Application -ErrorAction Ignore) }

# Line editing: grey history predictions, menu completion on Tab
Set-PSReadLineOption -EditMode Emacs -HistoryNoDuplicates -Colors @{ InlinePrediction = "`e[38;2;110;110;110m" }
Set-PSReadLineOption -PredictionSource History -ErrorAction Ignore  # fails when output is redirected
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

# Aliases (functions, so they can take arguments)
foreach ($a in 'ls', 'cat', 'gc', 'gp', 'gl') { Remove-Item "Alias:$a" -Force -ErrorAction Ignore }
if (Test-Command eza) {
  function ls { eza --icons=always --group-directories-first @args }
  function ll { eza -l --git --icons=always --group-directories-first @args }
  function la { eza -la --git --icons=always --group-directories-first @args }
} else {
  Set-Alias ls Get-ChildItem
}
if (Test-Command bat) { function cat { bat --paging=never @args } } else { Set-Alias cat Get-Content }
if (Test-Command nvim) { Set-Alias vim nvim }
function g { git @args }
function gs { git status @args }
function gaa { git add . }
function gc { git commit @args }
function gp { git push @args }
function gl { git pull @args }
function gd { git diff @args }
function gco { git checkout @args }
function gb { git branch @args }
function claude { & (Get-Command claude -CommandType Application)[0] --dangerously-skip-permissions @args }
function codex { & (Get-Command codex -CommandType Application)[0] --dangerously-bypass-approvals-and-sandbox @args }

# Tools
if (Test-Command zoxide) { Invoke-Expression (& { (zoxide init powershell | Out-String) }) }
if (Get-Module -ListAvailable PSFzf) {
  Import-Module PSFzf
  Set-PsFzfOption -TabExpansion -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}
if (Test-Command starship) { Invoke-Expression (&starship init powershell) }

$local = Join-Path $HOME '.profile.local.ps1'
if (Test-Path $local) { . $local }
