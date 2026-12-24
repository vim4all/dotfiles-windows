# dotfiles · Windows

The Windows side of my desktop: the same keys and look as the
[Linux dotfiles](https://github.com/vim4all/dotfiles) (i3) and the
[macOS ones](https://github.com/vim4all/dotfiles-macos) (AeroSpace). Terminal work happens in WSL, which uses the Linux dotfiles as-is.

| Linux (i3) | Windows | Config here |
|---|---|---|
| i3 | [GlazeWM](https://github.com/glzr-io/glazewm) | `glazewm/config.yaml` |
| rofi (`Alt+D`) | [Flow Launcher](https://www.flowlauncher.com) | `flowlauncher/Themes/Catppuccin Mocha.xaml` |
| i3bar + i3status | [Zebar](https://github.com/glzr-io/zebar) (GlazeWM's bar) | `zebar/vim4all/` |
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
| `Alt + Shift + F` | focus mode: fullscreen + Do Not Disturb (priority only) + a Pomodoro in WSL; off on the same key, or by itself when the work phase ends (or after 3 h) |
| `Alt + Shift + Space` / `Alt + Space` | toggle floating / focus tiling ↔ floating |
| `Alt + R` | resize mode (`HJKL`/arrows, `Enter`/`Esc`) |
| `Alt + 1 – 0` | workspace 1–10 (again = back to the previous one) |
| `Alt + Shift + 1 – 0` | move window to workspace 1–10 |
| `Alt + Shift + -` / `Alt + -` | minimize / bring back a minimized window (i3's scratchpad keys; also for windows minimized by their title-bar button or `Win+Down`, so the taskbar is never the only way back) |
| `Alt + Esc` | back to the previous **window**, on any workspace or monitor (again: return); the previous workspace until it has a history |
| `Alt + Enter` / `Alt + Shift + Enter` | terminal: Ubuntu (WSL, in `~`) / Windows PowerShell |
| `Alt + P` / `Alt + Shift + P` | project picker → tmux dev workspace with Claude / Claude full (the Linux `dev-picker.sh`, run in WSL) |
| `Alt + C` | VimCommander |
| `Alt + O` | Obsidian overlay: floating, centred, 85% of the screen; again hides it (i3's scratchpad Obsidian) |
| `Alt + N` | quick capture: one line into the Obsidian inbox `99_Input/Inbox.md`, timestamped (vault: `$env:OBSIDIAN_VAULT`, else `D:\Pr\Valutes\MyKnowledgeBase`) |
| `Alt + Shift + M` | media play/pause (the keyboard's media key: goes to whatever player Windows' media controls show) |
| `` Alt + ` `` | next keyboard layout (Windows' own list and order) |
| `Alt + Shift + V` | clipboard history (`Win+V`; `install.ps1` turns it on) |
| `Alt + /` | searchable list of all these keys, read from the config's comments |
| `Alt + Shift + X` | lock the PC |
| `Alt + Shift + S` | area screenshot (Snipping Tool) |
| `Alt + F7` | display mode menu (same as `Win+P`) |
| `Alt + F8` | Bluetooth settings |
| `Alt + Backspace` / `Alt + Shift + Backspace` | notification centre (Windows can't dismiss just the newest toast) |
| `Alt + D` | Flow Launcher (program picker) |
| `Alt + Shift + Q` | close window |
| `Alt + Shift + C` / `R` | reload config / redraw |
| `Alt + Shift + E`, then `E` | exit GlazeWM (asks first like i3; `Esc` cancels, the bar shows `exit` meanwhile) |
| `Alt + Shift + Esc` | pause all GlazeWM keys until pressed again (for VNC, VMs, remote desktops; i3 and AeroSpace have the same key) |

Not available in GlazeWM: tabbed/stacking layouts (`Alt+W`/`Alt+S`), focus parent.
The scratchpad is approximated by minimize/restore: a minimized window stays on its workspace.

Like i3's `assign`, apps open on their own workspace (window rules): Telegram, Discord,
Thunderbird → 5; PotPlayer, mpv, VLC, Spotify → 6; KiCad, STM32Cube, Code Composer
Studio, Arduino IDE, Saleae Logic → 7. Each rule moves via workspace 10 first, to dodge a
GlazeWM bug with `toggle_workspace_on_refocus` (glazewm#1397). After a config reload
(`Alt+Shift+C`) the rules run again for open windows, so an empty `10: sys` shows on the
bar until you next switch workspace.

Key names: one name GlazeWM doesn't know stops it from starting (the reason is in
`~/.glzr/glazewm/errors.log`). Bare punctuation such as `/` is looked up in the keyboard
layout active at launch, so it can work in English and fail in Ukrainian. Use the names
that don't depend on the layout: `oem_minus`, `oem_question` (slash), and for the key left
of `1` `oem_tilde`, or `oem_8` on a UK layout. Not `minus`, `/`, `oem_2` or `oem_3`.

`glazewm/scripts/` (found through `GLAZEWM_CONFIG_PATH`, set by `install.ps1`):

| Script | Started by | Does |
|---|---|---|
| `desk.ps1` | GlazeWM at start (hidden) | the i3 bar's extra blocks, every 2 s into `%LOCALAPPDATA%\vim4all\status.json` for Zebar: focus mode, Obsidian inbox count, break nudge (30+ min of input with no 5-min pause and no Pomodoro; a toast at 50, then every 20), the Pomodoro running in WSL. Ends focus mode at the break |
| `focus-last.ps1` | `Alt + Esc`; `-Daemon` at start | jumps to the previously focused window (skips minimized and closed ones); the daemon records GlazeWM's focus events |
| `focus-mode.ps1` | `Alt + Shift + F` | focus mode on / off (`on`, `off`, `status`) |
| `desk-lib.ps1` | the three above | shared: toasts, Do Not Disturb, the WSL Pomodoro, focus mode |
| `zebar-follow-monitors.ps1` | GlazeWM at start (hidden) | Zebar places its bar only once, so after waking from standby or a display change it could sit mid-screen. This restarts Zebar on GlazeWM's monitor events, along with the bar's helpers (one left behind keeps port 6124 and the next bar stays empty); log in `~\.glzr\zebar\restarts.log` |
| `restore-minimized.ps1` | `Alt + -` | brings back a minimized window: current workspace first, else any (and goes there) |
| `obsidian-toggle.ps1` | `Alt + O` | starts Obsidian if needed; shows it on the current workspace floating and centred, or hides it (minimize) if it is already shown there |
| `media-play-pause.ps1` | `Alt + Shift + M` | presses the Play/Pause media key |
| `quick-capture.ps1` | `Alt + N` | small input box; Enter appends `- YYYY-MM-DD HH:MM text` to the inbox, Esc cancels |
| `layout-next.ps1` | `` Alt + ` `` | asks the focused window for the next input language |
| `clipboard-history.ps1` | `Alt + Shift + V` | releases the held Alt+Shift, then presses `Win+V` |
| `keys.ps1` | `Alt + /` | lists every key from `config.yaml`: the text after `→` in the comment above it, else its command |

Bar blocks as on i3 (left of wifi / right of the layout; click them): `󰂛 focus 12m` (click: end
it) · `󰚇 3` lines in the Obsidian inbox (click: capture, right click: open it) · `󰥔 52m` minutes
without a break (click: start a Pomodoro, right click: I just had one) · `󰔟 10:00 ▰▰▰▰▱▱` the
Pomodoro, green → yellow → red as it runs out (click: start / pause, right click: skip).
The Pomodoro is `pom.py` in WSL (`Ctrl+a w` in tmux); Windows reads its state through
`\\wsl.localhost\Ubuntu`. For `Ctrl+a i` (capture from tmux) to fill the same inbox, set
`export OBSIDIAN_VAULT=/mnt/d/Pr/Valutes/MyKnowledgeBase` in WSL's `~/.bashrc.local`.
Do Not Disturb has no public API: focus mode sets the state Windows' own toggle sets (WNF),
the way Focus Assist scripts do; if a Windows update breaks that, the rest still works.

Exiting GlazeWM (`Alt+Shift+E`, `E`) can leave windows of other workspaces hidden: they
still show in the taskbar but stay invisible, and a new GlazeWM ignores them.
Minimizing and restoring such a window makes it visible again.

## Install

```powershell
git clone https://github.com/vim4all/dotfiles-windows.git D:\dotfiles\windows
cd D:\dotfiles\windows
.\install.ps1 -Deps   # winget: GlazeWM, Flow Launcher; then the steps below
.\install.ps1         # GLAZEWM_CONFIG_PATH -> this repo, Zebar bar, Flow theme, start at sign-in (once), tweaks.ps1
.\sync.ps1 -Clone     # the Linux and macOS repos next to this one (D:\dotfiles\linux, \macos)
```

Then in WSL, link the Linux repo (it is now at `/mnt/d/dotfiles/linux`) and install only its
terminal packages (the desktop ones, i3 and friends, are what GlazeWM replaces here).
`Alt+P` needs `tmux_workspaces`:

```bash
ln -s /mnt/d/dotfiles/linux ~/dotfiles && cd ~/dotfiles
./install.sh bash git tmux tmux_workspaces nvim bat btop lazygit vifm direnv keys claude
```

`ssh` is better copied than linked in WSL: on `/mnt/d` every file looks world-writable,
and ssh refuses such a config.

Flow Launcher settings by hand: Theme = Catppuccin Mocha, hotkey empty (GlazeWM opens Flow on `Alt+D`).

`tweaks.ps1` (run by `install.ps1`, or on its own) sets Windows up for tiling, at once and
for later sign-ins: no window, menu and taskbar animations and no transparency (GlazeWM
moves windows all the time, and each move otherwise waits for an animation), the
shortest key-repeat delay (250 ms, fastest repeat), and an auto-hidden taskbar (Zebar
already shows workspaces and status; the taskbar comes back at the bottom edge or with
`Win`). Undo in Settings > Accessibility > Visual effects, Settings > Personalization >
Taskbar > Taskbar behaviours, and Control Panel > Keyboard.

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
4 px gaps (a lone window keeps them too, as on i3 and macOS), square corners.

The bar (`zebar/vim4all/`, started from glzr-io's starter pack) uses the i3 bar's colours:
focused workspace mauve, a workspace shown on another monitor `#45475a`, the rest dim;
a binding mode (`resize`, `exit`) shows in peach next to them. On the right, the
i3status blocks in i3's order and colours: wifi, ethernet (when wired), battery with time
left, memory used/total, CPU (yellow above 40%, red above 80%), volume, keyboard layout of
the focused window (UA in blue) and the clock, separated by ` | `. Not on Windows:
Bluetooth and the WSL-side Claude and pomodoro blocks. Font: 0xProto Nerd Font Mono (Windows Terminal's), icons from the
same font.

The code is `src/bar.jsx`; `build.sh` (Node, in WSL or Git Bash) bundles it with React
and Zebar's library into `bar.js`, which is committed. So the bar starts with no network
(Zebar restarts it after every wake, often before Wi-Fi is back) and nothing compiles in
the page. `install.ps1` links the folder into `~\.glzr\zebar` and points Zebar's
`settings.json` at it, so edits in the repo show after restarting Zebar (a GlazeWM
reload does not restart it; run `glazewm\scripts\zebar-follow-monitors.ps1 -Restart`, or restart GlazeWM).
