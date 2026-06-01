#!/bin/sh
# Window switcher — fuzzel over every open Hyprland window (all monitors).
# Pick by title/class and jump to it; Hyprland switches workspace/monitor
# as needed. Handy on dual 1440p where windows hide on the other screen.
#
# fuzzel theming (gruvbox) comes from ~/.config/fuzzel/fuzzel.ini.

# Each line is "<address>\t<label>". --with-nth 2 displays only the label,
# but fuzzel still returns the full original line, so we recover the address.
sel=$(hyprctl -j clients \
  | jq -r '.[]
      | select(.mapped == true and (.title | length) > 0)
      | "\(.address)\t[\(.workspace.name)] \(.title)  ·  \(.class)"' \
  | fuzzel --dmenu --prompt 'win>  ' --with-nth 2 --nth-delimiter '	')

[ -n "$sel" ] || exit 0

addr=$(printf '%s' "$sel" | cut -f1)
hyprctl dispatch focuswindow "address:$addr"
