# Windows settings for a tiling setup, applied at once and kept for the next
# sign-in. Run by install.ps1; safe to run again.
#   - No window, menu and taskbar animations, no transparency: GlazeWM moves
#     windows all the time, and each move otherwise waits for an animation.
#   - Shortest key-repeat delay, fastest repeat (i3 side: xset r rate).
#   - Taskbar auto-hidden: Zebar shows workspaces and status at the top, so the
#     taskbar only takes space. It comes back at the bottom edge or with Win.
# Undo: Settings > Accessibility > Visual effects (Animation effects,
# Transparency effects); Settings > Personalization > Taskbar > Taskbar
# behaviours (Automatically hide); Control Panel > Keyboard (Repeat delay).

if (-not ('DotTweaks' -as [type])) {
  Add-Type @'
using System; using System.Runtime.InteropServices;
public static class DotTweaks {
  [StructLayout(LayoutKind.Sequential)] public struct ANIMATIONINFO { public uint cbSize; public int iMinAnimate; }
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int l, t, r, b; }
  [StructLayout(LayoutKind.Sequential)] public struct APPBARDATA {
    public uint cbSize; public IntPtr hWnd; public uint uCallbackMessage; public uint uEdge; public RECT rc; public IntPtr lParam; }
  [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint action, uint uParam, IntPtr pvParam, uint flags);
  [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint action, uint uParam, ref ANIMATIONINFO pvParam, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr FindWindow(string cls, string title);
  [DllImport("shell32.dll")] public static extern UIntPtr SHAppBarMessage(uint msg, ref APPBARDATA data);
}
'@
}

$save = 3   # SPIF_UPDATEINIFILE | SPIF_SENDCHANGE: apply now and keep

# Minimize/maximize animation (SPI_SETANIMATION)
$ai = New-Object DotTweaks+ANIMATIONINFO
$ai.cbSize = 8; $ai.iMinAnimate = 0
[void][DotTweaks]::SystemParametersInfo(0x0049, 8, [ref]$ai, $save)
# Window open/close and in-window animations (SPI_SETCLIENTAREAANIMATION),
# menu fade (SPI_SETMENUANIMATION), menu delay 400 ms -> 0 (SPI_SETMENUSHOWDELAY)
[void][DotTweaks]::SystemParametersInfo(0x1043, 0, [IntPtr]::Zero, $save)
[void][DotTweaks]::SystemParametersInfo(0x1003, 0, [IntPtr]::Zero, $save)
[void][DotTweaks]::SystemParametersInfo(0x006B, 0, [IntPtr]::Zero, $save)
# Key repeat: delay 0 = 250 ms (SPI_SETKEYBOARDDELAY), speed 31 = fastest
[void][DotTweaks]::SystemParametersInfo(0x0017, 0, [IntPtr]::Zero, $save)
[void][DotTweaks]::SystemParametersInfo(0x000B, 31, [IntPtr]::Zero, $save)

$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty -Path $adv -Name TaskbarAnimations -Type DWord -Value 0
$pers = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
Set-ItemProperty -Path $pers -Name EnableTransparency -Type DWord -Value 0

# Auto-hide the taskbar (ABM_SETSTATE, ABS_AUTOHIDE); Explorer keeps the setting.
$tray = [DotTweaks]::FindWindow('Shell_TrayWnd', $null)
if ($tray -ne [IntPtr]::Zero) {
  $ab = New-Object DotTweaks+APPBARDATA
  $ab.cbSize = [Runtime.InteropServices.Marshal]::SizeOf($ab)
  $ab.hWnd = $tray
  $ab.lParam = [IntPtr]1
  [void][DotTweaks]::SHAppBarMessage(0x0A, [ref]$ab)
}

Write-Host "Windows tweaks: animations off, key delay 250 ms, taskbar auto-hidden"
