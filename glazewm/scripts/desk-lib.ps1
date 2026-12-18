# Shared by desk.ps1, focus-mode.ps1 and focus-last.ps1 (dot-sourced): paths,
# JSON files, toasts, Do Not Disturb, the Pomodoro timer in WSL, focus mode.
# The same features as on i3 (i3status-bt.py, focus-mode.py, focus-last.py).
# ASCII only: Windows PowerShell 5.1 reads BOM-less files as ANSI.

$cli   = 'C:\Program Files\glzr.io\GlazeWM\cli\glazewm.exe'
$desk  = Join-Path $env:LOCALAPPDATA 'vim4all'
$FocusFile   = Join-Path $desk 'focus-mode.json'    # focus mode on: {since, id, seen_work}
$HistoryFile = Join-Path $desk 'focus-last.json'    # focused window ids, newest first
$StatusFile  = Join-Path $desk 'status.json'        # what the Zebar bar shows (desk.ps1)
$NudgeReset  = Join-Path $desk 'nudge-reset'        # bar right click: "I just had a break"
$vault = if ($env:OBSIDIAN_VAULT) { $env:OBSIDIAN_VAULT } else { 'D:\Pr\Valutes\MyKnowledgeBase' }
$Inbox = Join-Path $vault '99_Input\Inbox.md'
$Distro = 'Ubuntu'
New-Item -ItemType Directory -Force $desk | Out-Null

function Get-Now { [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() / 1000.0 }

function Read-Json($path) {
    try { Get-Content $path -Raw -ErrorAction Stop | ConvertFrom-Json } catch { $null }
}

function Write-Json($path, $value) {
    $tmp = "$path.$PID.tmp"
    [IO.File]::WriteAllText($tmp, (ConvertTo-Json -InputObject $value -Compress -Depth 5),
        (New-Object Text.UTF8Encoding $false))
    Move-Item -Force $tmp $path
}

function Show-Toast($title, $body) {
    try {
        [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
        [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
        $t = [Security.SecurityElement]::Escape($title)
        $b = [Security.SecurityElement]::Escape($body)
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $xml.LoadXml("<toast><visual><binding template='ToastGeneric'><text>$t</text><text>$b</text></binding></visual></toast>")
        # PowerShell's own app id: toasts need a registered app to show
        $app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show(
            [Windows.UI.Notifications.ToastNotification]::new($xml))
    } catch { }
}

# Do Not Disturb (Focus Assist) has no public API. This is the state Windows'
# own toggle writes (WNF_SHEL_QUIETHOURS_ACTIVE_PROFILE_CHANGED):
# 0 off, 1 priority only (Settings > Notifications > priority list), 2 alarms only.
function Set-DoNotDisturb([int]$level) {
    if (-not ('VimDesk.Wnf' -as [type])) {
        Add-Type -Namespace VimDesk -Name Wnf -MemberDefinition @'
[DllImport("ntdll.dll")] static extern int NtUpdateWnfStateData(ref ulong name, byte[] buf, int len, System.IntPtr type, System.IntPtr scope, uint stamp, uint check);
public static int Set(int profile) {
    ulong name = 0x0D83063EA3BF1C75UL;
    return NtUpdateWnfStateData(ref name, System.BitConverter.GetBytes(profile), 4, System.IntPtr.Zero, System.IntPtr.Zero, 0, 0);
}
'@
    }
    try { [void][VimDesk.Wnf]::Set($level) } catch { }
}

# ~/.cache/pom/state.json of pom.py in WSL, through \\wsl.localhost
function Get-WslHome {
    $cache = Join-Path $desk 'wsl-home.txt'
    $h = if (Test-Path $cache) { (Get-Content $cache -Raw).Trim() } else { '' }
    if (-not $h) {
        $h = "$(& wsl.exe -d $Distro -e sh -c 'echo $HOME' 2>$null)".Trim()
        if ($h -notmatch '^/') { return $null }
        Set-Content -Path $cache -Value $h -Encoding Ascii
    }
    "\\wsl.localhost\$Distro" + ($h -replace '/', '\')
}

function Get-PomState {
    $h = Get-WslHome
    if (-not $h) { return $null }
    $f = Join-Path $h '.cache\pom\state.json'
    $st = Read-Json $f
    if (-not $st) { return $null }
    # The timer's PID lives in WSL, so a file left by a killed pom is told by
    # its age instead: past its end by a minute, or waiting for half a day
    $now = Get-Now
    if ($st.phase -in 'work', 'short', 'long') {
        if (-not $st.paused -and $st.ends_at -and $st.ends_at -lt $now - 60) { return $null }
    } elseif ($st.phase -eq 'wait') {
        if ((Get-Item $f).LastWriteTime -lt (Get-Date).AddHours(-12)) { return $null }
    } else { return $null }
    $st
}

function Invoke-Pom($cmd) {
    Start-Process wsl.exe -WindowStyle Hidden -ArgumentList "-d $Distro -e bash -lc 'python3 ~/.config/tmux_workspaces/pom.py $cmd'"
}

function Get-Glaze($what) {
    try { (& $cli query $what | ConvertFrom-Json).data } catch { $null }
}

# Focus mode: fullscreen + Do Not Disturb + a Pomodoro (focus-mode.ps1, Alt+Shift+F).
# desk.ps1 ends it when the Pomodoro's work phase is over.
function Enable-FocusMode {
    if (Test-Path $FocusFile) { return }
    $st = [ordered]@{ since = (Get-Now); id = $null; seen_work = $false }
    $w = (Get-Glaze focused).focused
    if ($w -and $w.type -eq 'window' -and $w.state.type -ne 'fullscreen') {
        & $cli command --id $w.id set-fullscreen | Out-Null
        $st.id = $w.id                                  # undo only what we did
    }
    Write-Json $FocusFile $st
    Show-Toast 'Focus mode on' 'Notifications wait until the break'
    Start-Sleep -Milliseconds 1500                      # let that one show first
    Set-DoNotDisturb 1
    Invoke-Pom start                                    # leaves a running timer alone
}

function Disable-FocusMode([string]$reason = '') {
    $st = Read-Json $FocusFile
    if (-not $st) { return }
    Remove-Item $FocusFile -ErrorAction SilentlyContinue
    Set-DoNotDisturb 0
    if ($st.id) {
        $w = (Get-Glaze windows).windows | Where-Object { $_.id -eq $st.id }
        if ($w -and $w.state.type -eq 'fullscreen') { & $cli command --id $st.id toggle-fullscreen | Out-Null }
    }
    $mins = [int][math]::Floor(((Get-Now) - $st.since) / 60)
    $msg = if ($reason) { "$reason - $mins min focused" } else { "$mins min focused" }
    Show-Toast 'Focus mode off' $msg
}
