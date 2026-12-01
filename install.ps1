# Bootstrap this Nushell config on Windows with Scoop:
#
#   irm https://raw.githubusercontent.com/mathieu-talarian/nushell-config/main/install.ps1 | iex
#
# Or, from a clone:  .\install.ps1 [-NoTools]
#   -NoTools   only nushell + config, skip starship/carapace/CLI tools
#
# Run as a normal user (Scoop refuses an elevated shell). Safe to re-run:
# installed apps are skipped, an existing clone is fast-forwarded, plugins
# are re-registered.

param([switch]$NoTools)

$ErrorActionPreference = 'Stop'
$RepoUrl = if ($env:NUSHELL_CONFIG_REPO) { $env:NUSHELL_CONFIG_REPO } else { 'https://github.com/mathieu-talarian/nushell-config.git' }
$MinNuVersion = [version]'0.116.0'
# nu's $nu.default-config-dir on Windows
$ConfigDir = Join-Path $env:APPDATA 'nushell'

# CLI tools the config expects (aliases, hooks, keybindings).
# carapace-bin lives in the `extras` bucket, the rest in `main`.
# Node, yarn and pnpm are NOT installed with Scoop: use Volta (`scoop install
# volta`, then `volta install node yarn pnpm` — node first, or Volta's shims loop).
# pyenv-win is NOT installed with Scoop either: msiexec refuses to traverse
# Scoop's junctions (current/, persist/) on Windows 11 (error 1620 /
# ERROR_UNTRUSTED_MOUNT_POINT), so `pyenv install` fails. Clone it instead:
#   git clone https://github.com/pyenv-win/pyenv-win ~/.pyenv
# then set PYENV, PYENV_ROOT, PYENV_HOME to ~/.pyenv/pyenv-win and prepend its
# bin + shims to the user PATH (https://github.com/pyenv-win/pyenv-win#installation).
$Tools = 'starship', 'extras/carapace-bin', 'zoxide', 'atuin', 'eza', 'bat', 'fd', 'fzf', 'direnv', 'neovim',
         'vivid', 'grep', 'xh', 'topgrade'

function Info($m) { Write-Host "==> $m" -ForegroundColor Blue }
function Ok($m)   { Write-Host " v $m" -ForegroundColor Green }
function Warn($m) { Write-Host " ! $m" -ForegroundColor Yellow }

function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'User') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'Machine')
}

function Install-Scoop {
    if (Get-Command scoop -ErrorAction SilentlyContinue) { Ok 'scoop already installed'; return }
    Info 'Installing Scoop (https://scoop.sh)'
    Invoke-RestMethod https://get.scoop.sh | Invoke-Expression
    Refresh-Path
}

function Install-ScoopApps([string[]]$apps) {
    $installed = (scoop list 6>$null | ForEach-Object Name)
    $missing = $apps | Where-Object { ($_ -split '/')[-1] -notin $installed }
    if ($missing) { scoop install @missing }
}

function Install-Nushell {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Install-ScoopApps 'git' }
    if ($Tools -match '^extras/' -and -not (scoop bucket list | Where-Object Name -eq 'extras')) {
        scoop bucket add extras
    }
    Install-ScoopApps 'nu'
    Refresh-Path
    $v = [version](nu --version)
    if ($v -lt $MinNuVersion) {
        Info "nushell $v is older than $MinNuVersion, updating"
        scoop update nu
        $v = [version](nu --version)
        if ($v -lt $MinNuVersion) { throw "nushell $v is older than $MinNuVersion" }
    }
    Ok "nushell $v"
}

function Install-Tools {
    Info "Installing CLI tools: $($Tools -join ' ')"
    Install-ScoopApps $Tools
    Refresh-Path
    $missing = 'starship', 'carapace', 'zoxide', 'atuin', 'eza', 'bat', 'fd', 'fzf', 'direnv', 'nvim' |
        Where-Object { -not (Get-Command $_ -ErrorAction SilentlyContinue) }
    if ($missing) { Warn "missing (config still loads, related aliases won't work): $missing" }
    else { Ok 'all tools installed' }
}

function Install-Config {
    $isClone = (Test-Path (Join-Path $ConfigDir '.git')) -and
               ((git -C $ConfigDir remote get-url origin 2>$null) -match 'nushell-config')
    if ($isClone) {
        Info "Updating existing config in $ConfigDir"
        git -C $ConfigDir pull --ff-only --quiet
    } else {
        if (Test-Path $ConfigDir) {
            # A first `nu` run creates a default config dir: keep it aside.
            $backup = "$ConfigDir.bak.$(Get-Date -Format yyyyMMdd-HHmmss)"
            Move-Item $ConfigDir $backup
            Warn "moved existing $ConfigDir to $backup"
        }
        Info "Cloning config into $ConfigDir"
        git clone --quiet $RepoUrl $ConfigDir
    }
    Ok "config at $ConfigDir ($(git -C $ConfigDir rev-parse --short HEAD))"
}

function Register-Plugins {
    # Core plugins must match nu's version: take them from Scoop's nu install.
    $dir = Join-Path (scoop prefix nu) ''
    $plugins = 'gstat', 'formats', 'query', 'inc', 'polars' |
        ForEach-Object { Join-Path $dir "nu_plugin_$_.exe" } | Where-Object { Test-Path $_ }
    if (-not $plugins) { Warn "no nu_plugin_*.exe found in $dir"; return }
    foreach ($p in $plugins) {
        nu -c "plugin add '$p'" *> $null   # no -n: it disables the plugin registry
        if ($LASTEXITCODE -eq 0) { Ok "plugin $(Split-Path $p -Leaf)" }
        else { Warn "could not register $(Split-Path $p -Leaf)" }
    }
}

function Test-Config {
    Info 'Loading the config once to check it (also generates starship/zoxide/atuin init)'
    nu --config (Join-Path $ConfigDir 'config.nu') --env-config (Join-Path $ConfigDir 'env.nu') -c 'exit 0'
    if ($LASTEXITCODE -ne 0) { throw 'config failed to load: see the error above' }
    Ok 'config loads cleanly'
}

Install-Scoop
Install-Nushell
if (-not $NoTools) { Install-Tools }
Install-Config
Register-Plugins
Test-Config

Write-Host ''
Ok 'Done. Run `nu` (or set it as the default profile in Windows Terminal).'
