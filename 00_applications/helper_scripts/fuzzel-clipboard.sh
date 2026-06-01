#!/bin/sh
# Clipboard history picker — cliphist + fuzzel.
# The store daemon (`wl-paste --watch cliphist store`) is launched from
# hyprland.conf; this script is the interactive front-end.
#
#   pick (default) : choose an entry from history and copy it back
#   wipe           : clear the entire clipboard history
#
# fuzzel theming (gruvbox) comes from ~/.config/fuzzel/fuzzel.ini.

case "${1:-pick}" in
  wipe)
    cliphist wipe
    notify-send -t 1500 "Clipboard" "history cleared" 2>/dev/null
    ;;
  pick|*)
    # cliphist list emits "<id>\t<preview>"; decode maps the pick back to the
    # original bytes (images, multiline, etc.) before copying.
    cliphist list \
      | fuzzel --dmenu --prompt 'clip>  ' \
      | cliphist decode \
      | wl-copy
    ;;
esac
