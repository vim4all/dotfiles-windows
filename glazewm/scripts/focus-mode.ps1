# i3's focus mode for GlazeWM (Alt+Shift+F; i3: focus-mode.py): one key for
# "heads down". On: the window goes fullscreen, Do Not Disturb (priority only),
# a Pomodoro starts in WSL. Off: all undone. It also ends by itself when the
# Pomodoro's work phase is over (desk.ps1), so the break reaches you.
#   focus-mode.ps1 [toggle | on | off [REASON] | status]
param([string]$Cmd = 'toggle', [string]$Reason = '')
. (Join-Path $PSScriptRoot 'desk-lib.ps1')

switch ($Cmd) {
    'toggle' { if (Test-Path $FocusFile) { Disable-FocusMode } else { Enable-FocusMode } }
    'on'     { Enable-FocusMode }
    'off'    { Disable-FocusMode $Reason }
    'status' { if (Test-Path $FocusFile) { 'on' } else { 'off' } }
}
