#!/bin/bash
# Fuzzel launcher — replaces rofi-launcher.sh on Hyprland.
#
#   drun (default) : launch .desktop applications (fuzzel native mode)
#   run            : run any executable found in PATH (dmenu-style)
#
# fuzzel has no rofi-style "combi" mode that merges both lists, so the two
# are split into modes. ALT+Space uses drun, which covers normal app launching.

# Source PATH for custom bins (same set the old rofi launcher exported)
export PATH="$HOME/.applications/bin:$HOME/.npm-global/bin:$HOME/.pyenv/bin:$PATH"

MODE="${1:-drun}"

case "$MODE" in
  run)
    # Build a sorted, de-duplicated list of executables in PATH and run the pick.
    sel=$(echo "$PATH" | tr ':' '\n' | while read -r dir; do
            [ -d "$dir" ] && find -L "$dir" -maxdepth 1 -type f -executable -printf '%f\n' 2>/dev/null
          done | sort -u | fuzzel --dmenu --prompt 'run>  ')
    [ -n "$sel" ] && setsid -f "$sel" >/dev/null 2>&1
    ;;
  drun|*)
    fuzzel
    ;;
esac
