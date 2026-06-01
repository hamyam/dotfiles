# Hyprland / Wayland Cheatsheet

Mod key = **SUPER** (Win key). Ported from dwm — keybinds mirror the old dwm `config.h`.
Layout = **master** (one master area + stack), `mfact` 0.55.

## Launchers & apps
| Keys | Action |
|------|--------|
| `SUPER + Return` | Open terminal (foot) |
| `ALT + Space` | App launcher (fuzzel) |
| `SUPER + P` | Password menu (fuzzel-pass) |
| `SUPER + CTRL + L` | Lock screen (hyprlock) |

## Windows & focus
| Keys | Action |
|------|--------|
| `SUPER + J` / `SUPER + K` | Focus next / previous window in stack |
| `SUPER + SHIFT + C` *or* `SUPER + SHIFT + Q` | Close focused window |
| `SUPER + SHIFT + Space` | Toggle floating ⇄ tiled |
| `SUPER + F` | Toggle floating (same as above) |
| `SUPER + M` | Fullscreen / maximize (monocle) |
| `SUPER + Tab` | Jump to previous workspace |

### Floating windows
- **Toggle** the focused window: `SUPER + SHIFT + Space` (or `SUPER + F`).
- **Move** a floating window: hold `SUPER` + **left-drag** with mouse.
- **Resize** a floating window: hold `SUPER` + **right-drag** with mouse.
- **Auto-float specific apps** — add a rule in `hyprland.conf` (0.53+ syntax):
  ```
  windowrule = match:class ^(pavucontrol)$, float on
  ```
  Get a window's class with: `hyprctl clients | grep class` (while it's open).
  Currently auto-floated: GIMP, PCManFM, Thunderbird compose/write.

## Master layout (tiling)
| Keys | Action |
|------|--------|
| `SUPER + I` / `SUPER + D` | Add / remove a master window |
| `SUPER + H` / `SUPER + L` | Shrink / grow master area (mfact ∓0.05) |
| `SUPER + SHIFT + Return` | Swap focused window with master (zoom) |
| `SUPER + T` | Force master layout |
| `SUPER + Space` | Cycle layout orientation |

## Workspaces (dwm "tags")
| Keys | Action |
|------|--------|
| `SUPER + 1…9` | Switch to workspace 1–9 |
| `SUPER + SHIFT + 1…9` | Send focused window to workspace 1–9 (stay put) |
| `SUPER + A` / `SUPER + S` | Previous / next workspace |

> Note: Hyprland workspaces are exclusive, so dwm's multi-tag view/toggletag
> (`MOD+Ctrl+N`, `MOD+0`, etc.) have no equivalent and were dropped.

## Monitors
| Keys | Action |
|------|--------|
| `SUPER + ,` / `SUPER + .` | Focus monitor left / right |
| `SUPER + SHIFT + ,` / `SUPER + SHIFT + .` | Move window to monitor left / right |

## Look / bar / misc
| Keys | Action |
|------|--------|
| `SUPER + G` | Bump gaps (in 8 / out 12) |
| `SUPER + B` | Toggle Waybar |
| `Print` | Screenshot region (hyprshot) |
| `SHIFT + Print` | Screenshot full output |
| `SUPER + CTRL + SHIFT + Q` | Quit Hyprland |

## Media / volume keys
| Keys | Action |
|------|--------|
| `Volume Up` / `Down` | Adjust volume ±5% (wpctl) |
| `Mute` | Toggle mute |
| `Play` / `Next` / `Prev` | Media control (playerctl) |

## Handy `hyprctl` commands
| Command | What it does |
|---------|--------------|
| `hyprctl monitors` | List monitors + real connector names (DP-1, etc.) |
| `hyprctl clients` | List open windows (class, title, workspace) |
| `hyprctl activewindow` | Info on the focused window |
| `hyprctl reload` | Reload config without restarting |
| `hyprctl configerrors` | Show config parse errors |
| `hyprctl keyword <opt> <val>` | Change a setting live (e.g. `general:gaps_in 8`) |

## Config files
| File | Purpose |
|------|---------|
| `~/.config/hypr/hyprland.conf` | Main config (monitors, binds, rules) |
| `~/.config/hypr/hyprlock.conf` | Lock screen |
| `~/.config/hypr/hypridle.conf` | Idle / auto-lock timers |

---
*Wiki: https://wiki.hypr.land/ — note: since 0.55, hyprlang config is deprecated in favor of Lua (hyprlang still works for now).*
