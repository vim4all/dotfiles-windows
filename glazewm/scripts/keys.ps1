# i3's key cheat sheet for GlazeWM (Alt+/; i3: keys --rofi): a searchable list
# of every GlazeWM key, read from config.yaml. Each key's text is the comment
# above its entry (minus the "i3: ..." part), else its command; section
# headers (# ── Focus ──) become the Group column. Type to filter, Esc closes.

$config = if ($env:GLAZEWM_CONFIG_PATH) { $env:GLAZEWM_CONFIG_PATH } else { Join-Path $PSScriptRoot '..\config.yaml' }
$lines = [IO.File]::ReadAllLines($config, [Text.Encoding]::UTF8)

# Box-drawing line and arrow as char codes: Windows PowerShell 5.1 reads this
# BOM-less file as ANSI, so literal non-ASCII characters would not match.
$hr = [char]0x2500; $arrow = [char]0x2192
$rows = New-Object System.Collections.Generic.List[object]
$mode = 'normal'; $group = ''; $comment = @(); $cmd = ''; $section = ''
foreach ($l in $lines) {
    if ($l -match '^(\w+):') { $section = $Matches[1]; $comment = @(); continue }
    if ($section -eq 'binding_modes' -and $l -match "^\s+- name: '([^']+)'") { $mode = $Matches[1]; $comment = @(); continue }
    if ($section -notin 'keybindings', 'binding_modes') { continue }
    if ($l -match "^\s*#\s*$hr+\s*(.+?)\s*$hr") { $group = $Matches[1]; $comment = @(); continue }
    if ($l -match '^\s*#\s?(.*)$') { $comment += $Matches[1]; continue }
    if ($l -match "^\s*- commands: \[(.*)\]") { $cmd = $Matches[1] -replace "'", ''; continue }
    if ($l -match "^\s*bindings: \[(.*)\]") {
        $keys = ($Matches[1] -replace "'", '') -split ',\s*'
        # "i3: $mod+grave toggle-kbd.py → next keyboard layout. More detail…"
        #   → "next keyboard layout": drop the i3 key, keep what it does on
        #   Windows (after the arrow) and only the first sentence.
        $text = (($comment -join ' ') -replace '^i3:\s*\S+\s*', '').Trim()
        $i = $text.IndexOf($arrow); if ($i -ge 0) { $text = $text.Substring($i + 1).Trim() }
        $i = $text.IndexOf('. '); if ($i -gt 0) { $text = $text.Substring(0, $i) }
        if (-not $text) { $text = $cmd }
        $where = if ($section -eq 'binding_modes') { "mode: $mode" } else { $group }
        foreach ($k in $keys) {
            $pretty = ($k -split '\+' | ForEach-Object {
                switch ($_) { 'oem_minus' {'-'} 'oem_plus' {'='} 'oem_tilde' {'`'} 'oem_question' {'/'} 'oem_8' {'`'} 'oem_comma' {','} 'oem_period' {'.'} default { $_.Substring(0,1).ToUpper() + $_.Substring(1) } }
            }) -join '+'
            # One row per key: Alt+` is bound twice (oem_tilde and oem_8)
            if (-not ($rows | Where-Object { $_.Key -eq $pretty -and $_.Group -eq $where })) {
                $rows.Add([pscustomobject]@{ Key = $pretty; Does = $text; Group = $where })
            }
        }
        $comment = @(); $cmd = ''
        continue
    }
    if ($l.Trim() -eq '') { $comment = @() }
}

# Main keys first, then the keys inside binding modes (resize, exit)
@($rows | Where-Object Group -notlike 'mode:*') + @($rows | Where-Object Group -like 'mode:*') |
    Out-GridView -Title 'GlazeWM keys' -Wait
