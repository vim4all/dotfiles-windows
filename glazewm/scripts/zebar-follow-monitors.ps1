# Keep the Zebar bar where it belongs when the display changes.
#
# Zebar places its bar once, when it starts, and never again. After the display
# changes under it (waking from standby, a scaling change, a monitor plugged in
# or out) the bar can end up in the middle of the screen. GlazeWM does notice
# those changes, so this listens to its monitor events and restarts Zebar once
# the display has settled.
#
# Started hidden by GlazeWM (startup_commands); it ends on its own when GlazeWM
# exits, because the event stream closes. Restarts are logged to
# ~\.glzr\zebar\restarts.log.

$cli    = 'C:\Program Files\glzr.io\GlazeWM\cli\glazewm.exe'
$log    = Join-Path $env:USERPROFILE '.glzr\zebar\restarts.log'
$settle = 3    # seconds to wait for the display to finish changing
$quiet  = 10   # events within this many seconds of a restart belong to it

$zebar = (Get-Command zebar -ErrorAction SilentlyContinue).Source
if (-not $zebar) { $zebar = 'C:\Program Files\glzr.io\Zebar\zebar.exe' }

$last = [datetime]::MinValue
& $cli sub -e monitor_added monitor_updated monitor_removed | ForEach-Object {
    if (((Get-Date) - $last).TotalSeconds -lt $quiet) { return }
    Start-Sleep -Seconds $settle
    Get-Process zebar -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Milliseconds 500
    Start-Process $zebar
    $last = Get-Date
    Add-Content -Path $log -Value ('{0:yyyy-MM-dd HH:mm:ss}  display changed, Zebar restarted' -f $last)
}
