# i3's Obsidian overlay for GlazeWM (Alt+O; i3: obsidian-toggle.py).
#
# - Obsidian not running        → start it, then show it.
# - Shown here (floating)       → hide it (minimize: i3's "move scratchpad").
# - Anywhere else / tiled / minimized → bring it to the current workspace,
#   floating, centred, 85% of the screen, on top and focused.

$cli = 'C:\Program Files\glzr.io\GlazeWM\cli\glazewm.exe'
$exe = 'D:\Soft\Obsidian\Obsidian.exe'
if (-not (Test-Path $exe)) { $exe = "$env:LOCALAPPDATA\Programs\Obsidian\Obsidian.exe" }

function Find-Obsidian($node, $ws) {
    foreach ($c in $node.children) {
        if ($c.type -eq 'window' -and $c.processName -eq 'Obsidian') {
            [pscustomobject]@{ Win = $c; Workspace = $ws }
        } elseif ($c.children) { Find-Obsidian $c $ws }
    }
}

function Get-State {
    $workspaces = (& $cli query workspaces | ConvertFrom-Json).data.workspaces
    [pscustomobject]@{
        Focused = ($workspaces | Where-Object hasFocus | Select-Object -First 1).name
        Found   = $workspaces | ForEach-Object { Find-Obsidian $_ $_.name } | Select-Object -First 1
    }
}

$s = Get-State
if (-not $s.Found) {
    Start-Process $exe
    for ($i = 0; $i -lt 40 -and -not $s.Found; $i++) { Start-Sleep -Milliseconds 500; $s = Get-State }
    if (-not $s.Found) { exit 1 }
    Start-Sleep -Milliseconds 800   # let Obsidian finish its first layout
    $s = Get-State
}

$w = $s.Found.Win
$here = $s.Found.Workspace -eq $s.Focused

if ($here -and $w.state.type -eq 'floating') {
    & $cli command --id $w.id set-minimized | Out-Null
    exit
}

if ($w.state.type -eq 'minimized') { & $cli command --id $w.id toggle-minimized | Out-Null }
# Only move when it is elsewhere: moving to the current workspace would send it
# to the previous one (toggle_workspace_on_refocus, glazewm#1397).
if (-not $here) { & $cli command --id $w.id move --workspace $s.Focused | Out-Null }
& $cli command --id $w.id set-floating --shown-on-top=true --centered=true --width 85% --height 85% | Out-Null
& $cli command focus --container-id $w.id | Out-Null
