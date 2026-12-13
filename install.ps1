# Set up these dotfiles on Windows.
#   .\install.ps1            point GlazeWM at this repo, install the Flow theme
#   .\install.ps1 -Deps      also install GlazeWM, Zebar and Flow Launcher (winget)
#
# GlazeWM reads its config from $env:GLAZEWM_CONFIG_PATH, so the repo file is
# used directly (no copy, no symlink - symlinks need admin or Developer Mode).
# Flow Launcher only loads themes from its own folder, so the theme is copied.
param([switch]$Deps)
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot

if ($Deps) {
    winget install --id glzr-io.glazewm -e
    winget install --id Flow-Launcher.Flow-Launcher -e
}

# GlazeWM: use the repo config (user environment variable, read at GlazeWM start)
$cfg = Join-Path $repo 'glazewm\config.yaml'
[Environment]::SetEnvironmentVariable('GLAZEWM_CONFIG_PATH', $cfg, 'User')
Write-Host "GLAZEWM_CONFIG_PATH = $cfg (restart GlazeWM to pick it up)"

# Flow Launcher: Catppuccin Mocha theme
$themes = Join-Path $env:APPDATA 'FlowLauncher\Themes'
New-Item -ItemType Directory -Force $themes | Out-Null
Copy-Item (Join-Path $repo 'flowlauncher\Themes\*.xaml') $themes -Force
Write-Host "Flow theme copied to $themes"
Write-Host "In Flow settings: Theme = Catppuccin Mocha, hotkey empty (GlazeWM opens Flow on Alt+D)"

# Zebar: the bar from zebar\vim4all. Zebar finds packs in ~\.glzr\zebar, so the
# repo folder is linked there (a junction: no admin needed), and settings.json
# starts its "bar" widget. The old settings.json is kept as settings.json.bak.
$zebar = Join-Path $env:USERPROFILE '.glzr\zebar'
New-Item -ItemType Directory -Force $zebar | Out-Null
$pack = Join-Path $zebar 'vim4all'
if (-not (Test-Path $pack)) {
    New-Item -ItemType Junction -Path $pack -Target (Join-Path $repo 'zebar\vim4all') | Out-Null
    Write-Host "Zebar pack linked: $pack"
}
$zs = Join-Path $zebar 'settings.json'
$want = @'
{
  "$schema": "https://github.com/glzr-io/zebar/raw/v3.3.1/resources/settings-schema.json",
  "startupConfigs": [
    { "pack": "vim4all", "widget": "bar", "preset": "default" }
  ]
}
'@
if (-not (Test-Path $zs) -or (Get-Content $zs -Raw) -notmatch '"pack":\s*"vim4all"') {
    if (Test-Path $zs) { Copy-Item $zs "$zs.bak" -Force }
    [IO.File]::WriteAllText($zs, $want, (New-Object Text.UTF8Encoding $false))
    Write-Host "Zebar set to start the vim4all bar (restart Zebar or GlazeWM to see it)"
}

# Start GlazeWM at sign-in (it starts Zebar and Flow Launcher itself), unless
# its installer already does (HKCU Run entry): a second copy only fails with
# "Another instance of the application is already running".
$startup = [Environment]::GetFolderPath('Startup')
$lnk = Join-Path $startup 'GlazeWM.lnk'
$run = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name GlazeWM -ErrorAction SilentlyContinue
if ($run) {
    if (Test-Path $lnk) { Remove-Item $lnk; Write-Host "Removed $lnk (GlazeWM's installer already starts it)" }
} elseif (-not (Test-Path $lnk)) {
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $s.TargetPath = 'C:\Program Files\glzr.io\GlazeWM\glazewm.exe'
    $s.WorkingDirectory = 'C:\Program Files\glzr.io\GlazeWM'
    $s.Save()
    Write-Host "GlazeWM added to sign-in startup"
}

# Clipboard history (Win+V) for Alt+Shift+V, i3's greenclip picker. Takes
# effect at the next sign-in, or press "Turn on" in the Win+V panel now.
if (-not (Test-Path 'HKCU:\Software\Microsoft\Clipboard')) { New-Item -Path 'HKCU:\Software\Microsoft\Clipboard' | Out-Null }
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Clipboard' -Name EnableClipboardHistory -Type DWord -Value 1
Write-Host "Clipboard history turned on (Alt+Shift+V / Win+V)"

# No animations, short key-repeat delay, auto-hidden taskbar (see tweaks.ps1)
& (Join-Path $repo 'tweaks.ps1')
