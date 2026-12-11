# Shared PowerShell 7 profile, loaded from $PROFILE on every PC.
# Edit it here, then `git push`; other PCs pick it up on their next Update-DevTools.

$DotfilesRoot = Split-Path -Parent $PSScriptRoot

function Test-Tool([string]$Name) { [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

# Prompt theme
if (Test-Tool oh-my-posh) {
    oh-my-posh init pwsh --config "$DotfilesRoot\oh-my-posh\theme.omp.json" | Invoke-Expression
}

# Modern replacements for classic commands (arguments are passed through)
if (Test-Tool eza) {
    if (Test-Path alias:ls) { Remove-Item alias:ls -Force }
    function ls { eza @args }
    function la { eza -la @args }
    function ll { eza -la --icons --git @args }
}
if (Test-Tool bat)   { if (Test-Path alias:cat) { Remove-Item alias:cat -Force }; function cat { bat @args } }
if (Test-Tool fd)    { function find { fd @args } }
if (Test-Tool rg)    { function grep { rg @args } }
if (Test-Tool dust)  { function du { dust @args } }
if (Test-Tool btop)  { function top { btop @args } }
if (Test-Tool delta) { if (Test-Path alias:diff) { Remove-Item alias:diff -Force }; function diff { git diff @args | delta } }

# Fuzzy helpers
function fzfselect { fzf @args }
function vcode { fd | fzf | ForEach-Object { code $_ } }
function vbat { fd .ps1 | fzf --multi | ForEach-Object { bat $_ } }
function rmf { fd | fzf --multi | ForEach-Object { Remove-Item $_ -Confirm } }

# Smart cd (z <folder>)
if (Test-Tool zoxide) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# Update everything: first these dotfiles, then all tools through topgrade.
function Update-DevTools {
    if (Test-Tool git) {
        Write-Host 'Updating dotfiles...' -ForegroundColor Cyan
        git -C $DotfilesRoot pull --ff-only
    }
    topgrade @args
}
