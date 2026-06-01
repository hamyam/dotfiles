#!/bin/sh
# set-wallpaper.sh — apply a wallpaper to every connected output via hyprpaper IPC.
#
# Path resolution: $1 if given, else $WALLPAPER (exported from hyprland.conf).
# Why a script instead of hyprpaper.conf: hyprpaper (0.8.4) does NOT expand
# environment variables in its config file, and a "," catch-all evaluated before
# NVIDIA's outputs appear applies to nothing. Driving it over IPC here fixes both.
#
# Live use:  set-wallpaper.sh ~/.wallpaper/skyline.png

WP="${1:-$WALLPAPER}"
[ -n "$WP" ] || { echo "set-wallpaper: no path (\$WALLPAPER unset and no arg given)" >&2; exit 1; }
[ -f "$WP" ] || { echo "set-wallpaper: file not found: $WP" >&2; exit 1; }

# hyprpaper's IPC comes up after the compositor; wait for it (NVIDIA is slow).
for _ in $(seq 1 50); do
    hyprctl hyprpaper listactive >/dev/null 2>&1 && break
    sleep 0.2
done

hyprctl hyprpaper preload "$WP" >/dev/null 2>&1   # 0.8.4 may 'error' here; harmless, wallpaper auto-loads
for m in $(hyprctl monitors | awk '/^Monitor/{print $2}'); do
    hyprctl hyprpaper wallpaper "$m,$WP" >/dev/null
done
hyprctl hyprpaper unload unused >/dev/null 2>&1
