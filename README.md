# dotfiles · Windows

The Windows side of my desktop: the same keys and look as the
[Linux dotfiles](https://github.com/vim4all/dotfiles) (i3) and the
[macOS ones](https://github.com/vim4all/dotfiles-macos) (AeroSpace). Terminal work happens in WSL, which uses the Linux dotfiles as-is.

| Linux (i3) | Windows | Config here |
|---|---|---|
| i3 | [GlazeWM](https://github.com/glzr-io/glazewm) | `glazewm/config.yaml` |
| rofi (`Alt+D`) | [Flow Launcher](https://www.flowlauncher.com) | `flowlauncher/Themes/Catppuccin Mocha.xaml` |
| i3status | Zebar (GlazeWM's bar) | starter pack for now |
| kitty + tmux | Windows Terminal → WSL (tmux, nvim, bash from the Linux repo) | — |

## Key rules (same on all three platforms)

| Modifier | Layer | For |
|---|---|---|
| `Alt` | desktop (GlazeWM) | windows, workspaces, apps |
| `Ctrl+H J K L` | tmux + nvim (in WSL) | moving between panes and nvim splits |
| `Ctrl+a`, then a letter | my tools (tmux) | lazygit, files, scripts … |
| `Ctrl+a`, then `Ctrl`+letter | tmux itself | windows, splits, sessions |
| `Win` | Windows | `Win+Space` switches keyboard layout us ↔ ua |

## GlazeWM · `Alt`

| Key | Action |
|---|---|
| `Alt + H J K L` / arrows | focus |
| `Alt + Shift + H J K L` / arrows | move window |
| `Alt + B` / `V` | next window opens right / below |
| `Alt + E` | toggle split direction |
| `Alt + F` | fullscreen |
| `Alt + Shift + Space` / `Alt + Space` | toggle floating / focus tiling ↔ floating |
| `Alt + R` | resize mode (`HJKL`/arrows, `Enter`/`Esc`) |
| `Alt + 1 – 0` | workspace 1–10 (again = back to the previous one) |
| `Alt + Shift + 1 – 0` | move window to workspace 1–10 |
| `Alt + Esc` | previous workspace |
| `Alt + Enter` | Windows Terminal |
| `Alt + D` | Flow Launcher (program picker) |
| `Alt + Shift + Q` | close window |
| `Alt + Shift + C` / `R` / `E` | reload config / redraw / exit GlazeWM |
| `Alt + Shift + Esc` | pause all GlazeWM keys until pressed again (Windows-only escape hatch) |

Not available in GlazeWM: tabbed/stacking layouts (`Alt+W`/`Alt+S`), focus parent, scratchpad.

## Install

```powershell
git clone https://github.com/vim4all/dotfiles-windows.git D:\dotfiles\windows
cd D:\dotfiles\windows
.\install.ps1 -Deps   # winget: GlazeWM, Flow Launcher; then the steps below
.\install.ps1         # GLAZEWM_CONFIG_PATH -> this repo, Flow theme, start at sign-in
.\sync.ps1 -Clone     # the Linux and macOS repos next to this one (D:\dotfiles\linux, \macos)
```

Then in WSL, link the Linux repo (it is now at `/mnt/d/dotfiles/linux`) and run its installer
for tmux, nvim and bash:

```bash
ln -s /mnt/d/dotfiles/linux ~/dotfiles && cd ~/dotfiles && ./install.sh --deps
```

Flow Launcher settings by hand: Theme = Catppuccin Mocha, hotkey empty (GlazeWM opens Flow on `Alt+D`).

## Keeping the three repos in step

```powershell
.\sync.ps1            # pull all three repos, list commits not pushed, check the Alt keys match
.\sync.ps1 -Push      # also push the clean ones that are ahead
```

Git for the Linux repo runs inside WSL (it has symlinks). The key check lists the
`Alt` keys that are not bound in i3, GlazeWM and AeroSpace alike; the full table is
`wsl python3 ../linux/tools/keymap-check.py --all`. More in the Linux README's
[Three platforms](https://github.com/vim4all/dotfiles#three-platforms).

## Look

Catppuccin Mocha everywhere; accent mauve `#cba6f7`, unfocused `#313244`;
4 px gaps, square corners, no gaps around a single window.
