# Keep the Zebar bar where it belongs when the display changes.
#
# Zebar places its bar once, when it starts, and never again. After the display
# changes under it (waking from standby, a scaling change, a monitor plugged in
# or out) the bar can end up in the middle of the screen. GlazeWM does notice
# those changes, so this listens to its monitor events and, once the display
# has settled, restarts Zebar, but only if a bar is actually out of place:
# GlazeWM also reports changes that don't move the bar (a remote-desktop or VNC
# window, the keyboard cover), and restarting for those made the bar blink.
#
# Zebar is always stopped together with the helpers it started: the bar's status
# feed (FEED in bar.jsx) inherits Zebar's port, 6124, and if it outlives Zebar the
# next one can't serve its page, so the bar is there but empty. A feed left over
# from a crashed Zebar is cleared when this starts and before each restart.
#
# -Restart: only restart Zebar that way, then exit (after editing the bar).
#
# Started hidden by GlazeWM (startup_commands); it ends on its own when GlazeWM
# exits, because the event stream closes. Restarts are logged to
# ~\.glzr\zebar\restarts.log.

param([switch]$Restart)

$cli    = 'C:\Program Files\glzr.io\GlazeWM\cli\glazewm.exe'
$log    = Join-Path $env:USERPROFILE '.glzr\zebar\restarts.log'
$settle = 3    # seconds to wait for the display to finish changing
$quiet  = 10   # events within this many seconds of a check belong to it

$zebar = (Get-Command zebar -ErrorAction SilentlyContinue).Source
if (-not $zebar) { $zebar = 'C:\Program Files\glzr.io\Zebar\zebar.exe' }

Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public struct ZebarRect { public int L, T, R, B; }
public static class ZebarWin {
  delegate bool Cb(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] static extern bool EnumWindows(Cb cb, IntPtr p);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out ZebarRect r);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  // The visible bar windows ("Tauri Window") of the given processes
  public static List<ZebarRect> Bars(int[] pids) {
    var bars = new List<ZebarRect>();
    EnumWindows((h, p) => {
      uint pid; GetWindowThreadProcessId(h, out pid);
      var c = new StringBuilder(64); GetClassName(h, c, 64);
      ZebarRect r;
      if (Array.IndexOf(pids, (int)pid) >= 0 && IsWindowVisible(h) && c.ToString() == "Tauri Window" && GetWindowRect(h, out r))
        bars.Add(r);
      return true;
    }, IntPtr.Zero);
    return bars;
  }
}
'@

# True when every monitor has a bar along its top edge, as wide as the monitor
function Test-BarsInPlace {
    $pids = @(Get-Process zebar -ErrorAction SilentlyContinue | ForEach-Object Id)
    if (-not $pids) { return $false }
    $bars = [ZebarWin]::Bars([int[]]$pids)
    $monitors = (& $cli query monitors | ConvertFrom-Json).data.monitors
    foreach ($m in $monitors) {
        $ok = $bars | Where-Object {
            [math]::Abs($_.L - $m.x) -le 2 -and [math]::Abs($_.T - $m.y) -le 2 -and
            [math]::Abs(($_.R - $_.L) - $m.width) -le 2
        }
        if (-not $ok) { return $false }
    }
    return $true
}

# Status feeds whose Zebar is gone
function Get-LeftoverFeeds {
    $zebars = @(Get-Process zebar -ErrorAction SilentlyContinue | ForEach-Object Id)
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object {
        $_.CommandLine -match 'vim4all\\status\.json' -and $_.CommandLine -match 'while \(\$true\)' -and
        $_.ParentProcessId -notin $zebars
    }
}

function Restart-Zebar {
    if (Get-Process zebar -ErrorAction SilentlyContinue) { taskkill /IM zebar.exe /T /F | Out-Null }
    Start-Sleep -Milliseconds 500
    Get-LeftoverFeeds | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Process $zebar
}

if ($Restart) { Restart-Zebar; exit }

if (Get-LeftoverFeeds) {
    Restart-Zebar
    Add-Content -Path $log -Value ('{0:yyyy-MM-dd HH:mm:ss}  leftover status feed cleared, Zebar restarted' -f (Get-Date))
}

$last = [datetime]::MinValue
& $cli sub -e monitor_added monitor_updated monitor_removed | ForEach-Object {
    if (((Get-Date) - $last).TotalSeconds -lt $quiet) { return }
    Start-Sleep -Seconds $settle
    $last = Get-Date
    if (Test-BarsInPlace) { return }
    Restart-Zebar
    $last = Get-Date
    Add-Content -Path $log -Value ('{0:yyyy-MM-dd HH:mm:ss}  display changed, bar out of place, Zebar restarted' -f $last)
}
