#!/usr/bin/env bash
# UserPromptSubmit hook. Whatever this prints is added to Claude's context
# for the prompt being sent. Prints nothing when Untangle is off.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$DIR")"
. "$DIR/state.sh"
input="$(cat)"
mode="$(read_mode)"
[ "$mode" = "off" ] && exit 0

# --- Get the prompt text out of the hook's JSON input -----------------------
# No "prompt" key at all: nothing for us to do.
case "$input" in *'"prompt"'*) ;; *) exit 0 ;; esac

# Prefer a real JSON parser (node, then Python); fall back to a bash walk.
# `parsed` tracks success, so a legitimately empty prompt doesn't fall through,
# and Windows Store "python" stubs (which exit non-zero) are skipped cleanly.
prompt=""; parsed=0
if command -v node >/dev/null 2>&1; then
  if prompt="$(printf '%s' "$input" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(String(JSON.parse(s).prompt||""))}catch(e){process.exit(3)}})' 2>/dev/null)"; then
    parsed=1
  fi
fi
if [ "$parsed" -eq 0 ]; then
  for py in python3 python; do
    command -v "$py" >/dev/null 2>&1 || continue
    if prompt="$(printf '%s' "$input" | "$py" -c 'import sys,json
try: sys.stdout.write(str(json.load(sys.stdin).get("prompt") or ""))
except Exception: sys.exit(3)' 2>/dev/null)"; then
      parsed=1; break
    fi
  done
fi
if [ "$parsed" -eq 0 ]; then
  # Read the "prompt" string up to its first unescaped quote, so pasted JSON
  # like ["a","b"] stays intact. Capped so a huge paste can't hit the timeout;
  # the first 4000 characters are plenty to count words and spot a command.
  # Anchor on "prompt" followed by a colon: inside another value it would
  # appear escaped (\"prompt\") and without the colon.
  rest="${input#*\"prompt\":}"
  [ "$rest" = "$input" ] && rest="${input#*\"prompt\" :}"
  rest="${rest#*\"}"
  prompt=""; esc=0; i=0; n=${#rest}
  [ "$n" -gt 4000 ] && n=4000
  while [ $i -lt $n ]; do
    c="${rest:$i:1}"; i=$((i+1))
    if [ $esc -eq 1 ]; then
      case "$c" in n|t|r) prompt+=" " ;; *) prompt+="$c" ;; esac; esc=0
    elif [ "$c" = "\\" ]; then esc=1
    elif [ "$c" = '"' ]; then break
    else prompt+="$c"; fi
  done
fi

# Trim leading whitespace.
trimmed="${prompt#"${prompt%%[![:space:]]*}"}"

# --- Never inject on slash commands (they carry their own instructions). ----
case "$trimmed" in /*) exit 0 ;; esac

# --- Short yes/no replies get a one-line reminder instead of the full block.
# After Claude asks "Go ahead? (y/n)", "y" must run the plan without another
# round of planning, and "no"/"stop" must not run it.
words=$(printf '%s' "$trimmed" | wc -w | tr -d ' ')
[ "${words:-0}" -eq 0 ] && exit 0   # empty prompt: nothing to untangle
if [ "${words:-0}" -le 4 ]; then
  norm="$(printf '%s' "$trimmed" | tr '[:upper:]' '[:lower:]' | tr -d '.!,?' | tr -s '[:space:]' ' ' | sed 's/ *$//')"
  yes_re='^(y|ye|yes|yep|yeah|ya|yup|k|ok|okay|sure|go|go ahead|go for it|do it|yes do it|yes go ahead|ok do it|ship it|lgtm|sounds good)$'
  no_re='^(n|no|nope|nah|stop|cancel|wait|hold on|dont|don.t)$'
  if [[ "$norm" =~ $yes_re ]]; then
    echo "<untangle-confirm>If you just proposed a plan, the user approved it: carry it out now without repeating Got it or asking again. Finish with a summary under 80 words. If there was no plan, just reply briefly.</untangle-confirm>"
    exit 0
  elif [[ "$norm" =~ $no_re ]]; then
    echo "<untangle-confirm>The user declined or paused. Do not carry out the proposed plan or change anything. In one short line, ask what they want instead.</untangle-confirm>"
    exit 0
  fi
fi

if [ "$mode" = "auto" ]; then
  # Short, clean commands ("run the tests", "fix line 42") pass straight through.
  [ "${words:-0}" -lt "${UNTANGLE_AUTO_MIN_WORDS:-25}" ] && exit 0
  cat "$ROOT/protocol/auto-prefix.md" "$ROOT/protocol/untangle.md"
else
  cat "$ROOT/protocol/untangle.md"
fi
exit 0
