# The i3 bar's extra blocks for Zebar (i3: i3status-bt.py), every 2 s into
# %LOCALAPPDATA%\vim4all\status.json, which the bar reads:
#   inbox   lines waiting in the Obsidian inbox (Alt+N captures there)
#   pom     the Pomodoro timer running in WSL (pom.py): time left
#   focus   focus mode is on (Alt+Shift+F); ends it when the Pomodoro's work
#           phase is over, or after 3 h
#   nudge   minutes of keyboard/mouse use without a 5-minute pause and with no
#           Pomodoro running; at 50 min (then every 20) a toast suggests a break
# Started hidden by GlazeWM (startup_commands), one copy; ends with GlazeWM.
. (Join-Path $PSScriptRoot 'desk-lib.ps1')

$mutex = New-Object Threading.Mutex($false, 'Local\vim4all-desk')
if (-not $mutex.WaitOne(0)) { exit }

Add-Type -Namespace VimDesk -Name Idle -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
[DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO plii);
public static double Seconds() {
    var i = new LASTINPUTINFO(); i.cbSize = (uint)Marshal.SizeOf(i);
    if (!GetLastInputInfo(ref i)) return 0;
    return unchecked((uint)System.Environment.TickCount - i.dwTime) / 1000.0;
}
'@

$NudgeShow  = 30 * 60   # show the block from here
$NudgeAfter = 50 * 60   # first toast
$NudgeAgain = 20 * 60   # then every ...
$IdleReset  = 5 * 60    # this long without input counts as a break
$FocusMax   = 3 * 3600

$activeSince = $null; $nudgedAt = $null
$inboxTime = $null; $inboxCount = 0

while (Get-Process glazewm -ErrorAction SilentlyContinue) {
    $now = Get-Now
    $pom = Get-PomState
    $status = [ordered]@{ inbox = 0; pom = $null; focus = $null; nudge = $null }

    # Inbox: captured lines ("- ...") still there; read again only when changed
    $item = Get-Item $Inbox -ErrorAction SilentlyContinue
    if ($item) {
        if ($item.LastWriteTime -ne $inboxTime) {
            $inboxTime = $item.LastWriteTime
            $inboxCount = @(Select-String -Path $Inbox -Pattern '^- ' -Encoding UTF8).Count
        }
        $status.inbox = $inboxCount
    }

    # Pomodoro
    if ($pom -and $pom.phase -ne 'wait') {
        $rem = if ($pom.paused) { [double]$pom.remaining } else { [math]::Max(0, $pom.ends_at - $now) }
        $status.pom = [ordered]@{ phase = $pom.phase; rem = [int][math]::Ceiling($rem); total = $pom.total; paused = [bool]$pom.paused }
    } elseif ($pom) {
        $status.pom = [ordered]@{ phase = 'wait'; next = $pom.next }
    }

    # Focus mode, and its end at the break
    $fs = Read-Json $FocusFile
    if ($fs) {
        $phase = if ($pom) { $pom.phase } else { $null }
        $reason = $null
        if ($phase -eq 'work' -and -not $fs.seen_work) {
            $fs.seen_work = $true
            Write-Json $FocusFile $fs
        } elseif ($fs.seen_work -and $phase -ne 'work') {
            $reason = 'Pomodoro done: break time'
        }
        if ($now - $fs.since -gt $FocusMax) { $reason = 'On for 3 hours' }
        if ($reason) { Disable-FocusMode $reason }
        else { $status.focus = [ordered]@{ mins = [int][math]::Floor(($now - $fs.since) / 60) } }
    }

    # Break nudge (hyperfocus guard)
    $idle = [VimDesk.Idle]::Seconds()
    if (Test-Path $NudgeReset) {
        Remove-Item $NudgeReset -ErrorAction SilentlyContinue
        $activeSince = $now; $nudgedAt = $null
    }
    if ($idle -ge $IdleReset) {
        $activeSince = $null; $nudgedAt = $null           # away or locked: that was a break
    } elseif ($pom) {
        $activeSince = $now; $nudgedAt = $null            # the Pomodoro takes care of breaks
    } else {
        if ($null -eq $activeSince) { $activeSince = $now - $idle }
        $streak = $now - $activeSince
        if ($streak -ge $NudgeAfter -and ($null -eq $nudgedAt -or $now - $nudgedAt -ge $NudgeAgain)) {
            $nudgedAt = $now
            Show-Toast "$([int][math]::Floor($streak / 60)) min without a break" `
                'Stand up, water, look out of the window: 5 minutes. Click the timer in the bar to start a Pomodoro.'
        }
        if ($streak -ge $NudgeShow) {
            $level = if ($streak -lt $NudgeAfter) { 0 } elseif ($streak -lt 90 * 60) { 1 } else { 2 }
            $status.nudge = [ordered]@{ mins = [int][math]::Floor($streak / 60); level = $level }
        }
    }

    try { Write-Json $StatusFile $status } catch { }
    Start-Sleep -Seconds 2
}
