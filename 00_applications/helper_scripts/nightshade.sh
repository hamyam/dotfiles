#!/bin/sh
# Blue-light / night shade toggle — hyprshade.
# Uses hyprshade's built-in `blue-light-filter` shader (in /usr/share/hyprshade).
# An automatic sunset/sunrise schedule is configured in
# ~/.config/hypr/hyprshade.toml and started via `hyprshade auto` at login;
# this script is the manual override + waybar status reporter.
#
#   toggle (default) : flip the blue-light filter on/off
#   status           : print waybar JSON ({"text","tooltip","class"})

SHADER="blue-light-soft"   # gentle custom shader in ~/.config/hypr/shaders/

case "${1:-toggle}" in
  status)
    cur=$(hyprshade current 2>/dev/null)
    if [ -n "$cur" ]; then
      printf '{"text":"󰌶","tooltip":"Night shade ON (%s)","class":"on"}\n' "$cur"
    else
      printf '{"text":"󰌵","tooltip":"Night shade off","class":"off"}\n'
    fi
    ;;
  toggle|*)
    hyprshade toggle "$SHADER"
    if [ -n "$(hyprshade current 2>/dev/null)" ]; then
      notify-send -t 1500 "Night shade" "blue-light filter ON" 2>/dev/null
    else
      notify-send -t 1500 "Night shade" "filter off" 2>/dev/null
    fi
    # nudge waybar to refresh the module immediately
    pkill -RTMIN+8 waybar 2>/dev/null
    ;;
esac
