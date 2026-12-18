# i3's Alt+Esc for GlazeWM (i3: focus-last.py): back to the window you were
# just in, on any workspace or monitor; again returns. Minimized windows (the
# scratchpad here) and closed ones are skipped. No history yet: the previous
# workspace, as before.
#   focus-last.ps1           jump
#   focus-last.ps1 -Daemon   record focus changes (GlazeWM startup_commands);
#                            ends with GlazeWM, when its event stream closes
param([switch]$Daemon)
. (Join-Path $PSScriptRoot 'desk-lib.ps1')

function Read-History { @(Read-Json $HistoryFile | ForEach-Object { $_ }) }   # PS 5.1: unroll the array

if ($Daemon) {
    $mutex = New-Object Threading.Mutex($false, 'Local\vim4all-focus-last')
    if (-not $mutex.WaitOne(0)) { exit }
    & $cli sub -e focus_changed | ForEach-Object {
        try { $c = ($_ | ConvertFrom-Json).data.focusedContainer } catch { return }
        if (-not $c -or $c.type -ne 'window') { return }
        $ids = @($c.id) + @(Read-History | Where-Object { $_ -ne $c.id }) | Select-Object -First 20
        Write-Json $HistoryFile @($ids)
    }
    exit
}

$focused = (Get-Glaze focused).focused.id
$open = @{}
foreach ($w in (Get-Glaze windows).windows) { if ($w.state.type -ne 'minimized') { $open[$w.id] = $true } }
$target = Read-History | Where-Object { $_ -ne $focused -and $open.ContainsKey($_) } | Select-Object -First 1
if ($target) { & $cli command focus --container-id $target | Out-Null }
else { & $cli command focus --recent-workspace | Out-Null }
