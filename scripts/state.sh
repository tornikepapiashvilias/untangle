#!/usr/bin/env bash
# Shared helpers: where the on/off state lives.
UNTANGLE_HOME="${UNTANGLE_HOME:-$HOME/.claude/untangle}"
STATE_FILE="$UNTANGLE_HOME/mode"
read_mode() {
  local m=""
  [ -f "$STATE_FILE" ] && m="$(tr -d '[:space:]' < "$STATE_FILE")"
  case "$m" in on|auto|off) echo "$m" ;; *) echo "off" ;; esac
}
