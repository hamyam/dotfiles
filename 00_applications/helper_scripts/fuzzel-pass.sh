#!/usr/bin/env bash
# fuzzel-pass — a menu-driven pass(1) front-end for fuzzel on Hyprland.
#
# Replaces rofi-pass. fuzzel has no rofi-style custom keybindings (Alt+1,
# Alt+p, …), so instead of hotkeys you pick an entry and then pick an action
# from a second menu.
#
# Flow:  pick entry  ->  pick action (autotype / type / copy / open / show)
#
# Wayland gotchas (see hyprpicker-rofi-clipboard memory):
#   * wl-copy forks a daemon that must outlive this script -> the clipboard
#     auto-clear runs under `setsid` so it survives after we exit.
#   * wtype needs the target window focused again after fuzzel closes, so we
#     sleep briefly before typing.

set -u

# ---- config -----------------------------------------------------------------
STORE="${PASSWORD_STORE_DIR:-$HOME/.password-store}"
USERNAME_FIELD="user"
URL_FIELD="url"
DEFAULT_AUTOTYPE=("$USERNAME_FIELD" ":tab" "pass")
CLIP_CLEAR=45          # seconds before the clipboard is wiped
TYPE_DELAY=12          # wtype per-keystroke delay (ms)
FOCUS_WAIT=0.2         # let focus return to the target window before typing
export PASSWORD_STORE_DIR="$STORE"

_fuzzel() { fuzzel --dmenu "$@"; }
_notify() { notify-send -t 2500 "pass" "$1" 2>/dev/null; }

# ---- pick an entry ----------------------------------------------------------
cd "$STORE" 2>/dev/null || { _notify "no password store at $STORE"; exit 1; }
shopt -s nullglob globstar
entries=(**/*.gpg)
[ ${#entries[@]} -eq 0 ] && { _notify "store is empty"; exit 1; }

entry=$(printf '%s\n' "${entries[@]%.gpg}" | sort | _fuzzel --prompt 'pass>  ')
[ -z "$entry" ] && exit 0

# ---- load the entry ---------------------------------------------------------
mapfile -t lines < <(pass show "$entry" 2>/dev/null)
[ ${#lines[@]} -eq 0 ] && { _notify "could not read $entry"; exit 1; }
password="${lines[0]}"

declare -A fields
has_otp=0
for line in "${lines[@]:1}"; do
  case "$line" in
    otpauth://*|otp_method:*) has_otp=1 ;;
    *": "*)
      key="${line%%: *}"
      fields["$key"]="${line#*: }"
      ;;
  esac
done
username="${fields[$USERNAME_FIELD]:-}"
url="${fields[$URL_FIELD]:-}"

# ---- clipboard helpers ------------------------------------------------------
copy_with_clear() {  # $1 = text, $2 = label
  printf '%s' "$1" | wl-copy
  _notify "copied $2 — clearing in ${CLIP_CLEAR}s"
  # detach so the wl-copy daemon + the clear survive this script exiting
  setsid -f bash -c "sleep $CLIP_CLEAR; printf '' | wl-copy --clear" >/dev/null 2>&1
}

type_text() {  # $1 = text
  sleep "$FOCUS_WAIT"
  printf '%s' "$1" | wtype -d "$TYPE_DELAY" -
}

do_autotype() {
  sleep "$FOCUS_WAIT"
  for word in "${DEFAULT_AUTOTYPE[@]}"; do
    case "$word" in
      ":tab")   wtype -k Tab ;;
      ":enter") wtype -k Return ;;
      "pass")   printf '%s' "$password" | wtype -d "$TYPE_DELAY" - ;;
      *)        printf '%s' "${fields[$word]:-}" | wtype -d "$TYPE_DELAY" - ;;
    esac
  done
}

# ---- build the action menu --------------------------------------------------
actions=("Autotype (user + pass)" "Type password" "Copy password")
[ -n "$username" ] && actions+=("Type username" "Copy username")
[ -n "$url" ]      && actions+=("Open URL" "Copy URL")
[ "$has_otp" -eq 1 ] && actions+=("Type OTP" "Copy OTP")
actions+=("Show entry")

action=$(printf '%s\n' "${actions[@]}" | _fuzzel --prompt "${entry##*/}>  ")
[ -z "$action" ] && exit 0

# ---- run the chosen action --------------------------------------------------
case "$action" in
  "Autotype (user + pass)") do_autotype ;;
  "Type password")          type_text "$password" ;;
  "Copy password")          copy_with_clear "$password" "password" ;;
  "Type username")          type_text "$username" ;;
  "Copy username")          copy_with_clear "$username" "username" ;;
  "Open URL")               setsid -f xdg-open "$url" >/dev/null 2>&1 ;;
  "Copy URL")               copy_with_clear "$url" "url" ;;
  "Type OTP")               type_text "$(pass otp "$entry" 2>/dev/null)" ;;
  "Copy OTP")               copy_with_clear "$(pass otp "$entry" 2>/dev/null)" "OTP" ;;
  "Show entry")
    field=$(printf '%s\n' "${lines[@]}" | _fuzzel --prompt 'show>  ')
    [ -n "$field" ] && copy_with_clear "${field#*: }" "field"
    ;;
esac
