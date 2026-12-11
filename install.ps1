# Dotfiles installer for Windows. Safe to run again at any time.
#
#   irm https://raw.githubusercontent.com/2bfr33/dotfiles/main/install.ps1 | iex
#
# Works from Windows PowerShell 5.1 or PowerShell 7. Run as a normal user (not admin).

& {
    $ErrorActionPreference = 'Stop'
    $RepoUrl = 'https://github.com/2bfr33/dotfiles.git'
    $Dotfiles = Join-Path $HOME 'dotfiles'

    function Write-Step([string]$Text) { Write-Host "`n==> $Text" -ForegroundColor Cyan }

    function Update-SessionPath {
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                    [Environment]::GetEnvironmentVariable('Path', 'User')
        $shims = Join-Path $HOME 'scoop\shims'
        if ((Test-Path $shims) -and ($env:Path -notlike "*$shims*")) { $env:Path += ";$shims" }
    }

    function Test-Tool([string]$Name) { [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

    function Install-WithWinget([string]$Command, [string]$Id) {
        if (Test-Tool $Command) { Write-Host "  ${Command}: already installed"; return }
        Write-Host "  ${Command}: installing $Id"
        winget install --id $Id -e --source winget --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) { Write-Warning "winget could not install $Id (exit $LASTEXITCODE)." }
        Update-SessionPath
    }

    Update-SessionPath

    # 1. Base programs from winget
    Write-Step 'Programs (winget)'
    if (-not (Test-Tool winget)) { throw 'winget is missing. Install "App Installer" from Microsoft Store first.' }
    Install-WithWinget git        'Git.Git'
    Install-WithWinget pwsh       'Microsoft.PowerShell'
    Install-WithWinget oh-my-posh 'JanDeDobbeleer.OhMyPosh'
    Install-WithWinget topgrade   'topgrade-rs.topgrade'

    # 2. Command-line tools from scoop
    Write-Step 'Command-line tools (scoop)'
    if (-not (Test-Tool scoop)) {
        Write-Host '  installing scoop'
        Invoke-RestMethod https://get.scoop.sh | Invoke-Expression
        Update-SessionPath
    }
    $scoopTools = [ordered]@{
        eza = 'eza'; bat = 'bat'; fd = 'fd'; rg = 'ripgrep'; fzf = 'fzf'
        dust = 'dust'; btop = 'btop'; delta = 'delta'; zoxide = 'zoxide'
    }
    foreach ($tool in $scoopTools.GetEnumerator()) {
        if (Test-Tool $tool.Key) { Write-Host "  $($tool.Key): already installed"; continue }
        scoop install $tool.Value
        if ($LASTEXITCODE -ne 0) { Write-Warning "scoop could not install $($tool.Value)." }
    }

    # 3. Get or update this repository
    Write-Step "Dotfiles in $Dotfiles"
    if (Test-Path (Join-Path $Dotfiles '.git')) {
        git -C $Dotfiles pull --ff-only
    } else {
        git clone $RepoUrl $Dotfiles
        if ($LASTEXITCODE -ne 0) { throw "git clone $RepoUrl failed." }
    }

    # 4. PowerShell 7 profile -> load the shared profile
    Write-Step 'PowerShell profile'
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $profilePath = Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1'
    $loader = '. "$HOME\dotfiles\powershell\profile.ps1"'
    New-Item -ItemType Directory -Force -Path (Split-Path $profilePath) | Out-Null
    if ((Test-Path $profilePath) -and ((Get-Content $profilePath -Raw) -notmatch [regex]::Escape($loader))) {
        $backup = "$profilePath.$(Get-Date -Format yyyyMMdd-HHmmss).bak"
        Copy-Item $profilePath $backup
        Write-Host "  old profile saved to $backup"
    }
    Set-Content -Path $profilePath -Value $loader -Encoding UTF8
    Write-Host "  $profilePath"

    # 5. topgrade -> include the shared settings
    Write-Step 'topgrade settings'
    $topgradeConfig = Join-Path $env:APPDATA 'topgrade.toml'
    $shared = (Join-Path $Dotfiles 'topgrade\topgrade.toml') -replace '\\', '/'
    $include = "[include]`npaths = [`"$shared`"]`n"
    if ((Test-Path $topgradeConfig) -and ((Get-Content $topgradeConfig -Raw) -ne $include)) {
        Copy-Item $topgradeConfig "$topgradeConfig.$(Get-Date -Format yyyyMMdd-HHmmss).bak"
    }
    [IO.File]::WriteAllText($topgradeConfig, $include)
    Write-Host "  $topgradeConfig"

    # 6. Nerd Font for the prompt icons
    Write-Step 'Font (Meslo Nerd Font)'
    try { oh-my-posh font install meslo } catch { Write-Warning "Font install failed: $_" }

    Write-Host "`nDone. Open a new PowerShell 7 (pwsh) window." -ForegroundColor Green
    Write-Host 'In Windows Terminal set the font to "MesloLGM Nerd Font" (Settings > Profiles > Defaults > Appearance).'
    Write-Host 'Update everything any time with: Update-DevTools'
}
