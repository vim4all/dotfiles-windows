# i3 "scratchpad show" for GlazeWM (Alt+-): bring back a minimized window
# from the keyboard, so the Windows taskbar is not the only way back.
#
# Takes a minimized window from the current workspace first; if there is none
# there, the first one on any workspace, and goes to it. One window per press.
# Alt+Shift+- (toggle-minimized) is the other half: i3's "move scratchpad".

$cli = 'C:\Program Files\glzr.io\GlazeWM\cli\glazewm.exe'

function Find-Minimized($node) {
    foreach ($c in $node.children) {
        if ($c.type -eq 'window' -and $c.state.type -eq 'minimized') { $c }
        elseif ($c.children) { Find-Minimized $c }
    }
}

$workspaces = (& $cli query workspaces | ConvertFrom-Json).data.workspaces
$current = @($workspaces | Where-Object hasFocus) + @($workspaces | Where-Object { -not $_.hasFocus })
$win = $current | ForEach-Object { Find-Minimized $_ } | Select-Object -First 1
if (-not $win) { exit }

& $cli command --id $win.id toggle-minimized | Out-Null
& $cli command focus --container-id $win.id | Out-Null
