# Keep the three dotfiles repos (Linux, Windows, macOS) in step, side by side.
#   .\sync.ps1           pull every repo found next to this one, then show what is not pushed
#   .\sync.ps1 -Clone    also clone the repos that are missing
#   .\sync.ps1 -Push     also push repos that have commits to push (clean ones only)
# Same job as sync.sh in the Linux and macOS repos. Repos are looked up in the parent
# folder as linux|dotfiles, windows|dotfiles-windows, macos|dotfiles-macos.
# The Linux repo has symlinks, so it is handled by git inside WSL, not Git for Windows.
param([switch]$Clone, [switch]$Push)
$ErrorActionPreference = 'Continue'
$here = $PSScriptRoot
$root = Split-Path $here -Parent
$short = (Split-Path $here -Leaf) -in 'linux', 'windows', 'macos'

function RepoName($p) { if ($p -eq 'linux') { 'dotfiles' } else { "dotfiles-$p" } }

function ToWsl($path) { (& wsl.exe --cd ~ -e wslpath -a ($path -replace '\\', '/')).Trim() }

# Run git in a repo: through WSL for the Linux one, Git for Windows otherwise
function G($p, $dir) {
    $rest = $args
    if ($p -eq 'linux') { & wsl.exe --cd ~ -e git -C (ToWsl $dir) @rest } else { & git -C $dir @rest }
}

foreach ($p in 'linux', 'windows', 'macos') {
    $dir = $null
    foreach ($n in $p, (RepoName $p)) {
        if (Test-Path (Join-Path $root "$n\.git")) { $dir = Join-Path $root $n; break }
    }
    if (-not $dir) {
        if (-not $Clone) { Write-Host "-- ${p}: not found next to this repo (.\sync.ps1 -Clone)"; continue }
        $n = if ($short) { $p } else { RepoName $p }
        $dir = Join-Path $root $n
        $url = "https://github.com/vim4all/$(RepoName $p).git"
        Write-Host "-- ${p}: cloning into $dir"
        if ($p -eq 'linux') { & wsl.exe --cd ~ -e git clone --recurse-submodules -q $url (ToWsl $dir) }
        else { & git clone -q $url $dir }
        if ($LASTEXITCODE) { continue }
    }
    Write-Host "-- ${p}: $dir"
    G $p $dir fetch -q --recurse-submodules=on-demand
    if ($LASTEXITCODE) { Write-Host "   fetch failed"; continue }
    $dirty = G $p $dir status --porcelain
    G $p $dir rev-parse -q --verify '@{u}' | Out-Null
    $hasUp = -not $LASTEXITCODE
    if ($dirty) {
        Write-Host "   uncommitted changes - not pulled:"
        G $p $dir status --short | ForEach-Object { "     $_" }
    } elseif (-not $hasUp) {
        Write-Host "   branch has no upstream - not pulled"
    } else {
        G $p $dir pull -q --ff-only --recurse-submodules
        if ($LASTEXITCODE) { Write-Host "   cannot fast-forward: merge or rebase by hand" }
    }
    if ($hasUp) {
        $behind, $ahead = (G $p $dir rev-list --left-right --count '@{u}...HEAD') -split '\s+'
        if ([int]$behind -gt 0) { Write-Host "   $behind commit(s) behind" }
        if ([int]$ahead -gt 0) {
            if ($Push -and -not (G $p $dir status --porcelain)) {
                G $p $dir push -q
                if (-not $LASTEXITCODE) { Write-Host "   pushed $ahead commit(s)" }
            } else {
                Write-Host "   $ahead commit(s) to push"
                G $p $dir log --oneline '@{u}..HEAD' | ForEach-Object { "     $_" }
            }
        }
    }
}

# Do the Alt keys still match across i3, GlazeWM and AeroSpace? (python3 in WSL)
foreach ($n in 'linux', 'dotfiles') {
    $check = Join-Path $root "$n\tools\keymap-check.py"
    if (Test-Path $check) {
        Write-Host "`n-- window-manager keys (tools/keymap-check.py --all for the full table)"
        & wsl.exe --cd ~ -e python3 (ToWsl $check) --root (ToWsl $root) | Select-Object -Last 1
        break
    }
}
