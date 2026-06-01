# New-machine setup — Hyprland desktop (Void Linux + NVIDIA)

Checklist for bringing up this Hyprland/Wayland setup on a fresh machine. Assumes
**Void Linux (glibc, runit+elogind)** with an **NVIDIA GPU**, matching the original box.

The repo is a direct `$HOME` mirror (no stow/install script): paths like
`.config/hypr/` map straight onto `~/.config/hypr/`.

> Things this repo does **not** carry (all `/etc` / system-level): packages, NVIDIA
> kernel setup, the greetd login stack, and the wallpaper + GTK icon theme. They're
> all covered below.

---

## 1. Deploy the dotfiles

```sh
git clone git@github.com:hamyam/dotfiles.git
cd dotfiles && git checkout hyprland
# copy the tree into $HOME (review first; --dry-run to preview)
rsync -av --exclude '.git' ./ "$HOME/"
```

Make the helper scripts executable if the bit didn't survive:

```sh
chmod +x ~/00_applications/helper_scripts/*.sh ~/.config/waybar/scripts/*.sh
```

---

## 2. Install packages

Hyprland is **not** in the official Void repos — add the third-party repo first:

```sh
# /etc/xbps.d/hyprland-void.conf  →  sofijacom/hyprland-void (maintained fork)
sudo xbps-install -S
```

Then install (names may drift; `xbps-query -Rs <name>` to confirm):

- **Compositor & ecosystem:** `hyprland` (from the repo above), `hypridle`,
  `hyprlock`, `hyprpaper`, `hyprshade`, `hyprpicker`, `hyprshot`, `hyprpolkitagent`
- **Terminal / bar / launcher / notifications:** `foot`, `waybar`, `fuzzel`, `dunst`
- **Clipboard:** `cliphist`, `wl-clipboard` (provides `wl-copy`/`wl-paste`)
- **Screenshots:** `grim`, `slurp` (used by `hyprshot`)
- **Audio:** `pipewire`, `wireplumber` (`wpctl`), `pipewire-pulse`, `pasystray`,
  `playerctl`
- **Password menu:** `pass`, `gnupg` (`gpg`), `wtype`
- **Misc:** `jq`
- **Login stack:** `greetd`, `greetd-gtkgreet`, `cage`, `seatd`
- **NVIDIA:** `nvidia` (proprietary driver, dkms), `nvidia-libs`, plus the
  `linux6.x` + `linux6.x-headers` you intend to boot

Fonts (FiraCode Nerd Font) ship in `~/.fonts/` — run `fc-cache -f` after deploy.

---

## 3. NVIDIA / Wayland enablement  ⚠️ remember the two gotchas

1. **Module load order — blacklist nouveau on the kernel cmdline, not just
   modprobe.d.** nouveau coldplugs early and binds the GPU before nvidia loads
   (`NVRM: already bound to nouveau`). Edit `/etc/default/grub`:

   ```
   GRUB_CMDLINE_LINUX_DEFAULT="... rd.driver.blacklist=nouveau modprobe.blacklist=nouveau nouveau.modeset=0 nvidia_drm.modeset=1"
   ```

2. **modeset / fbdev** — `/etc/modprobe.d/nvidia.conf`:
   ```
   options nvidia_drm modeset=1 fbdev=1
   ```
   And `/etc/dracut.conf.d/nvidia.conf`:
   ```
   add_drivers+=" nvidia nvidia_modeset nvidia_uvm nvidia_drm "
   omit_drivers+=" nouveau "
   ```

Then regenerate and reboot:

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo dracut --force
```

---

## 4. Login stack — greetd + gtkgreet (in cage) + seatd

**Do not use lightdm / an X11 greeter.** Its X→Wayland VT/seat handoff never makes
the session the *active* seat, so Hyprland can't become DRM master and crashes on
startup (`Session is not active` → `DRM Backend failed` → SIGABRT).

1. Enable seatd and add yourself to its group (greetd runs as a runit service, not a
   logind session, so libseat needs the seatd socket):
   ```sh
   sudo ln -s /etc/sv/seatd /var/service/
   sudo usermod -aG _seatd _greeter
   sudo usermod -aG _seatd "$USER"
   ```
2. `/etc/greetd/config.toml` — run the greeter as `_greeter` on a free VT (e.g. vt7),
   command = `/etc/greetd/greeter.sh`.
3. `/etc/greetd/greeter.sh` — `cage -s -- gtkgreet`, exporting the NVIDIA wlroots env:
   ```sh
   export WLR_NO_HARDWARE_CURSORS=1
   export WLR_DRM_DEVICES=/dev/dri/card0      # the NVIDIA card — verify ordering (§5)
   export GBM_BACKEND=nvidia-drm
   export __GLX_VENDOR_LIBRARY_NAME=nvidia
   exec cage -s -- gtkgreet
   ```
4. `/etc/greetd/environments` — session choices, e.g. `Hyprland`.
5. Enable greetd: `sudo ln -s /etc/sv/greetd /var/service/`.

---

## 5. Per-machine config edits  ⚠️ these are hardware/user-specific

Edit **`~/.config/hypr/hyprland.conf`** before first login:

- **GPU env (lines ~24–31):** kept as-is for NVIDIA. Verify the card ordering —
  `AQ_DRM_DEVICES=/dev/dri/card0:/dev/dri/card1` assumes **card0 = NVIDIA**. Check
  with `ls -l /dev/dri/by-path/` or `cat /sys/class/drm/card*/device/uevent`. Swap if
  the new machine enumerates them differently. (AQ_DRM_DEVICES is **colon-separated**,
  so never use `by-path` names — they contain colons and get mis-split.)
- **Monitors:** ships as catch-all `monitor = , preferred, auto, 1`, so it boots, but
  resolution/refresh/scale/placement are auto-guessed. For explicit layout run
  `hyprctl monitors` to get the real output names, then use the commented examples
  (lines ~17–18): `monitor = DP-1, 2560x1440@144, 0x0, 1`.
- **Username paths:** `hyprland.conf` and the `.desktop` files hardcode
  `/home/jradix/...` ($launcher/$clip/$windows/$nightshade, fuzzel-pass, screenshot,
  and the `WALLPAPER` env). If the new user isn't `jradix`, search/replace them:
  ```sh
  grep -rl /home/jradix ~/.config/hypr ~/.local/share/applications ~/00_applications
  ```

---

## 6. Assets not in the repo

- **Wallpaper:** `set-wallpaper.sh` reads `$WALLPAPER` → `~/.wallpaper/office.png`
  (not committed, ~12 MB). Copy it over, or repoint the `WALLPAPER` env in
  `hyprland.conf`. Without it the desktop is blank.
- **GTK icon theme:** `gtk-{3,4}.0/settings.ini` set `gtk-icon-theme-name=Gruvbox-Dark`
  (91 MB, intentionally not committed). Build/install it from
  Fausto-Korpsvart's Gruvbox-GTK-Theme and copy its bundled `Gruvbox-Dark` (oomox)
  dir to `~/.local/share/icons/Gruvbox-Dark`. Otherwise icons fall back to default.
- **Cursor theme** *is* in the repo (`~/.local/share/icons/Sunset-cursors-gruvbox`) —
  nothing to do.

---

## 7. System sanity checks

- **Timezone:** ensure `/etc/localtime` points at the zone **file**, not the
  directory (a broken symlink-to-dir made the clock read UTC last time):
  ```sh
  sudo ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime
  ```

---

## 8. First-login verification

After rebooting into Hyprland from greetd, confirm:

- [ ] gtkgreet renders in cage on NVIDIA (no frozen/blank greeter)
- [ ] Hyprland starts; `hyprctl monitors` shows both outputs
- [ ] waybar + dunst up; wallpaper applied (`set-wallpaper.sh`)
- [ ] `Alt+Space` launcher, `$mod+V` clipboard, `$mod+W` windows, `Print` screenshot
- [ ] cliphist captures both `Ctrl+C` **and** highlighted (primary) text — two
      watchers are in `exec-once`
- [ ] Color picker (`hyprpicker.desktop`) copies to clipboard via `setsid -f`
- [ ] cursor is `Sunset-cursors-gruvbox`; GTK apps (Thunar) are gruvbox-themed

See `~/.config/hypr/CHEATSHEET.md` for the full keybind reference.

---

## 9. Helper scripts reference

All live in `~/00_applications/helper_scripts/` and are wired into `hyprland.conf`
keybinds / `exec-once` (and a couple of `.desktop` entries). Most take a subcommand;
the **default** (no arg) is in **bold**.

| Script | Bound to | Subcommands | Notes |
|---|---|---|---|
| `fuzzel-launcher.sh` | `Alt+Space` | **`drun`**, `run` | App launcher (drun) or any-PATH-binary (dmenu-style). Replaces rofi-launcher. |
| `fuzzel-clipboard.sh` | `$mod+V` | **`pick`**, `wipe` | cliphist front-end. Store daemons run from `exec-once`. |
| `fuzzel-windows.sh` | `$mod+W` | — | Jump to any open window across all monitors/workspaces. |
| `fuzzel-pass.sh` | `$mod+P` | — | `pass(1)` menu: pick entry → action (autotype/type/copy/open/show). Needs `pass`, `gpg`, `wtype`. |
| `nightshade.sh` | `$mod+N`, waybar | **`toggle`**, `status` | Blue-light filter via hyprshade. `status` emits waybar JSON. Schedule in `hyprshade.toml`. |
| `screenshot.sh` | `Print` / `Shift+Print` / `Ctrl+Print` | **`region`**, `window`, `full` | Wraps `hyprshot`; pins an explicit save dir (see below). |
| `set-wallpaper.sh` | `exec-once` | `[path]` | Applies wallpaper over hyprpaper IPC. Uses `$1`, else `$WALLPAPER` env. |
| `colorpicker.sh` | `hyprpicker.desktop` | `[hex\|rgb\|hsl\|hsv\|cmyk]` | hyprpicker → `wl-copy`. Launched via `setsid -f` so the clipboard daemon survives. |

**Per-machine gotcha:** `screenshot.sh` pins its own save directory because
`XDG_PICTURES_DIR` is unset on this setup (no `~/.config/user-dirs.dirs`, which is
git-ignored). Either keep that pinned dir or create `user-dirs.dirs` on the new
machine, or `hyprshot` dumps screenshots straight into `$HOME`.
