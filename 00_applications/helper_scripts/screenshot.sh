#!/bin/bash
# screenshot.sh — Hyprland screenshot helper (wraps hyprshot).
#
# Why a wrapper: hyprshot saves to $XDG_PICTURES_DIR, which is unset on this
# machine (no ~/.config/user-dirs.dirs), so plain `hyprshot -m region` dumps
# files straight into $HOME. We pin an explicit save dir, ensure it exists,
# and expose a rofi menu so the entry works from the launcher too.
#
# Usage:
#   screenshot.sh region   # drag-select a region   (default)
#   screenshot.sh window   # click a window
#   screenshot.sh full     # whole focused monitor
#   screenshot.sh menu     # rofi picker of the above (used by the .desktop)

set -euo pipefail

SAVEDIR="${SCREENSHOT_DIR:-$HOME/Pictures/Screenshots}"
mkdir -p "$SAVEDIR"

shot() {
    # hyprshot copies to clipboard and sends its own notification.
    # -o sets the save folder; mode is passed straight through.
    hyprshot -m "$1" -o "$SAVEDIR"
}

MODE="${1:-region}"

case "$MODE" in
    region)            shot region ;;
    window)            shot window ;;
    full|output|screen) shot output ;;
    menu)
        choice=$(printf '%s\n' "Region" "Window" "Full screen" \
            | rofi -dmenu -i -p "Screenshot")
        case "$choice" in
            Region)      shot region ;;
            Window)      shot window ;;
            "Full screen") shot output ;;
            *) exit 0 ;;   # dismissed
        esac
        ;;
    *)
        echo "screenshot: unknown mode '$MODE' (use region|window|full|menu)" >&2
        exit 1
        ;;
esac
