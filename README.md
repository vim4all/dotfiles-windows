# dotfiles · Windows

The Windows side of my desktop: the same keys and look as the
[Linux dotfiles](https://github.com/vim4all/dotfiles) (i3) and the macOS ones
(AeroSpace). Terminal work happens in WSL, which uses the Linux dotfiles as-is.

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
| `Alt + Shift + P` | pause all GlazeWM keys (Windows-only escape hatch) |

Not available in GlazeWM: tabbed/stacking layouts (`Alt+W`/`Alt+S`), focus parent, scratchpad.

## Install

```powershell
.\install.ps1 -Deps   # winget: GlazeWM, Flow Launcher; then the steps below
.\install.ps1         # GLAZEWM_CONFIG_PATH -> this repo, Flow theme, start at sign-in
```

In WSL, clone the Linux dotfiles and run its `install.sh` for tmux, nvim and bash.

## Look

Catppuccin Mocha everywhere; accent mauve `#cba6f7`, unfocused `#313244`;
4 px gaps, square corners, no gaps around a single window.
