# i3's keyboard layout toggle for GlazeWM (Alt+`; i3: toggle-kbd.py): the
# focused window switches to the next Windows input language, the same as
# Windows' own layout hotkey. Order: Settings > Time & language > Language.
Add-Type -Namespace Win32 -Name Layout -MemberDefinition @'
[DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern bool PostMessage(System.IntPtr hWnd, uint msg, System.IntPtr wParam, System.IntPtr lParam);
'@
$WM_INPUTLANGCHANGEREQUEST = 0x0050
$INPUTLANGCHANGE_FORWARD = 0x0002
$HKL_NEXT = 1
[void][Win32.Layout]::PostMessage([Win32.Layout]::GetForegroundWindow(), $WM_INPUTLANGCHANGEREQUEST, [IntPtr]$INPUTLANGCHANGE_FORWARD, [IntPtr]$HKL_NEXT)
