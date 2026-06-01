#!/bin/sh
# Power menu for waybar — fuzzel (gruvbox theme from ~/.config/fuzzel/fuzzel.ini).
# Ported from rofi to keep one launcher theme across the session.
chosen=$(printf '  Lock\n󰍃  Logout\n  Reboot\n  Shutdown\n󰒲  Suspend' \
    | fuzzel --dmenu --prompt 'power>  ' --lines 5 --width 18)

case "$chosen" in
    *Lock)     hyprlock ;;
    *Logout)   hyprctl dispatch exit ;;
    *Reboot)   loginctl reboot ;;
    *Shutdown) loginctl poweroff ;;
    *Suspend)  loginctl suspend ;;
esac
