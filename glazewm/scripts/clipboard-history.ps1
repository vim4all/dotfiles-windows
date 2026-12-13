# i3's clipboard picker for GlazeWM (Alt+Shift+V; i3: rofi + greenclip):
# opens Windows clipboard history (Win+V). Needs clipboard history on:
# Settings > System > Clipboard (install.ps1 turns it on).
Add-Type -Namespace Win32 -Name Clip -MemberDefinition @'
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, System.UIntPtr extra);
'@
$KEYUP = 2
# Let go of the Alt+Shift still held from the shortcut, or Windows sees Win+Alt+Shift+V
foreach ($vk in 0x10, 0x12) { [Win32.Clip]::keybd_event($vk, 0, $KEYUP, [UIntPtr]::Zero) }
[Win32.Clip]::keybd_event(0x5B, 0, 1, [UIntPtr]::Zero)          # Left Win down (extended)
[Win32.Clip]::keybd_event(0x56, 0, 0, [UIntPtr]::Zero)          # V
[Win32.Clip]::keybd_event(0x56, 0, $KEYUP, [UIntPtr]::Zero)
[Win32.Clip]::keybd_event(0x5B, 0, 1 -bor $KEYUP, [UIntPtr]::Zero)
