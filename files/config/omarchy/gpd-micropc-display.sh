#!/bin/bash
# Restore GPD MicroPC DSI-1 rotation only when it is not already transform 3.
# Timed re-modesets cause a visible jump; only react to Hyprland events.
set -euo pipefail

SOCKET="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/hypr/${HYPRLAND_INSTANCE_SIGNATURE:-}/.socket2.sock"

apply_if_needed() {
  local state transform scale position
  state=$(hyprctl monitors all -j 2>/dev/null) || return 0
  transform=$(printf '%s' "$state" | jq -r '.[] | select(.name == "DSI-1" and .disabled != true) | .transform' | head -1)
  [[ "$transform" == "3" ]] && return 0
  [[ -n "$transform" ]] || return 0

  scale=$(printf '%s' "$state" | jq -r '.[] | select(.name == "DSI-1" and .disabled != true) | .scale' | head -1)
  [[ $scale =~ ^[0-9]+([.][0-9]+)?$ ]] || scale=1
  position=$(printf '%s' "$state" | jq -r '.[] | select(.name == "DSI-1" and .disabled != true) | "\(.x)x\(.y)"' | head -1)
  [[ $position =~ ^-?[0-9]+x-?[0-9]+$ ]] || position="0x0"

  hyprctl eval "hl.monitor({ output = \"DSI-1\", mode = \"preferred\", position = \"$position\", scale = $scale, transform = 3 })" >/dev/null 2>&1 || true
}

apply_if_needed

[[ -S $SOCKET ]] || exit 0
socat -U - "UNIX-CONNECT:$SOCKET" | while read -r event; do
  case "$event" in
    configreloaded\>\>* | monitoradded\>\>* | monitoraddedv2\>\>* | monitorremoved\>\>* | monitorremovedv2\>\>*)
      apply_if_needed
      ;;
  esac
done
