# i3's quick capture for GlazeWM (Alt+N; i3: quick-capture.sh): type a line,
# Enter appends it to the Obsidian inbox with a timestamp; Esc cancels.
#   - 2026-12-13 04:44 the line you typed
# Vault: $env:OBSIDIAN_VAULT, else D:\Pr\Valutes\MyKnowledgeBase.

$vault = if ($env:OBSIDIAN_VAULT) { $env:OBSIDIAN_VAULT } else { 'D:\Pr\Valutes\MyKnowledgeBase' }
$inbox = Join-Path $vault '99_Input\Inbox.md'

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# Catppuccin Mocha, like the rest of the desktop
$base = [System.Drawing.ColorTranslator]::FromHtml('#1e1e2e')
$surface = [System.Drawing.ColorTranslator]::FromHtml('#313244')
$text = [System.Drawing.ColorTranslator]::FromHtml('#cdd6f4')
$subtext = [System.Drawing.ColorTranslator]::FromHtml('#a6adc8')

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Quick capture'                      # GlazeWM window rule floats this title
$form.FormBorderStyle = 'FixedToolWindow'
$form.StartPosition = 'CenterScreen'
$form.TopMost = $true
$form.ShowInTaskbar = $false
$form.BackColor = $base
$form.ClientSize = New-Object System.Drawing.Size 640, 74
$form.KeyPreview = $true

$label = New-Object System.Windows.Forms.Label
$label.Text = 'capture  ->  99_Input/Inbox.md'
$label.ForeColor = $subtext
$label.Font = New-Object System.Drawing.Font 'Segoe UI', 9
$label.SetBounds(12, 8, 616, 18)

$box = New-Object System.Windows.Forms.TextBox
$box.BackColor = $surface
$box.ForeColor = $text
$box.BorderStyle = 'FixedSingle'
$box.Font = New-Object System.Drawing.Font 'Segoe UI', 12
$box.SetBounds(12, 32, 616, 30)

$form.Controls.AddRange(@($label, $box))
$form.Add_KeyDown({
    if ($_.KeyCode -eq 'Escape') { $form.Close() }
    elseif ($_.KeyCode -eq 'Enter') { $_.SuppressKeyPress = $true; $form.Tag = $box.Text; $form.Close() }
})
$form.Add_Shown({ $form.Activate(); $box.Focus() })
[void]$form.ShowDialog()

$line = "$($form.Tag)".Trim()
if (-not $line) { exit }

New-Item -ItemType Directory -Force (Split-Path $inbox) | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding $false
if (-not (Test-Path $inbox)) { [IO.File]::WriteAllText($inbox, "# Inbox`n`n", $utf8) }
# Start on a new line even if the file doesn't end with one
$prefix = ''
$bytes = [IO.File]::ReadAllBytes($inbox)
if ($bytes.Length -gt 0 -and $bytes[-1] -ne 10) { $prefix = "`n" }
[IO.File]::AppendAllText($inbox, "$prefix- $(Get-Date -Format 'yyyy-MM-dd HH:mm') $line`n", $utf8)
