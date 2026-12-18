#!/usr/bin/env bash
# Usage: set-mode.sh on|off|auto|status
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/state.sh"
want="$(echo "${1:-status}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
case "$want" in
  on|off|auto)
    mkdir -p "$UNTANGLE_HOME" && printf '%s\n' "$want" > "$STATE_FILE"
    echo "Untangle mode is now: $want" ;;
  status|"")
    echo "Untangle mode is: $(read_mode)" ;;
  *)
    echo "Unknown mode '$want'. Use on, off, auto or status." >&2; exit 1 ;;
esac
