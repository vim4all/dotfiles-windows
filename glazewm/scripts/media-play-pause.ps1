# i3's `media play-pause` for GlazeWM (Alt+Shift+M): presses the keyboard's
# Play/Pause media key, so it goes to whatever player Windows' media controls
# point at (browser, Spotify, PotPlayer…).
Add-Type -Namespace Win32 -Name Keys -MemberDefinition @'
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, System.UIntPtr extra);
'@
$VK_MEDIA_PLAY_PAUSE = 0xB3
[Win32.Keys]::keybd_event($VK_MEDIA_PLAY_PAUSE, 0, 1, [UIntPtr]::Zero)   # 1 = extended key, down
[Win32.Keys]::keybd_event($VK_MEDIA_PLAY_PAUSE, 0, 3, [UIntPtr]::Zero)   # 3 = extended key, up
