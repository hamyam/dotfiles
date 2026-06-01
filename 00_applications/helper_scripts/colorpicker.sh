#!/bin/sh
# Pick a screen color with hyprpicker and copy it to the clipboard.
# Usage: colorpicker.sh [hex|rgb|hsl|hsv|cmyk]   (default: hex)
#
# Note: do NOT pass -q to hyprpicker -- it suppresses the color on stdout.
# hyprpicker writes the picked color to stdout and its logs to stderr.

fmt="${1:-hex}"

col=$(hyprpicker -f "$fmt" 2>/dev/null)
[ $? -ne 0 ] && exit 1
[ -z "$col" ] && exit 0

printf '%s' "$col" | wl-copy
notify-send -t 2000 "Color copied" "$col" 2>/dev/null
