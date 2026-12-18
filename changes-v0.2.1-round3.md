# Untangle v0.2.1, round 3: Gemini's second review applied

## Applied
1. **Parse-success tracking.** `parsed=1` is set when node or Python exits 0, so a legitimately empty prompt no longer falls through to the next parser. Windows Store `python3`/`python` stubs exit non-zero and are skipped cleanly. Tested with fake stubs that exit 9 and no node installed.
2. **Missing "prompt" key guard.** If the JSON has no "prompt" key, the hook exits silently before parsing.
3. **Bash fallback capped at 4000 characters.** A 20 KB paste took 0.2 s in bash-only mode, well under the 5 s timeout.
4. **Short confirmation reminder instead of nothing.** BUT Gemini's snippet had a bug: its confirmation list included "n", "no", "stop" and "cancel", and the injected text said "Carry out the plan". So replying "no" would have run the plan. Fixed by splitting:
   - yes-type replies (y, yes, go ahead, do it, lgtm...) inject: "If you just proposed a plan, the user approved it: carry it out now without repeating Got it or asking again. Finish with a summary under 80 words. If there was no plan, just reply briefly."
   - no-type replies (n, no, nope, stop, cancel, wait, hold on, don't) inject: "The user declined or paused. Do not carry out the proposed plan or change anything. In one short line, ask what they want instead."
   - Also guarded against "ok" or "sure" in normal chat when no plan was proposed.
5. **Versions** in plugin.json and marketplace.json are now 0.2.1.
6. **Exec bits** are set in git (mode 100755) for scripts/*.sh and eval/*.sh.
7. **.gitattributes** forces LF line endings for *.sh, *.md and *.json.

## Extra fix found while testing
- **Empty prompt in "on" mode** injected the full block. It now skips when the prompt has 0 words.

## Real two-turn tests (same risky repo prompt, R1)
| Reply after "Go ahead? (y/n)" | Files after turn 1 | Files after turn 2 | Turn-2 length |
|---|---|---|---|
| "y" | 0 | 6 (plan carried out, no re-ask) | 118 words (was about 300) |
| "no" | 0 | 0 (nothing changed) | 25 words: "No problem, I haven't changed anything. What do you want different...?" |

The 80-word target isn't hit exactly, but it came down from about 300 to 118.

## Hook test matrix
Each input was run in on and auto mode with three environments: node only, fake Windows Python stubs with no node, and bash only. All three gave identical results.

| Input | on | auto |
|---|---|---|
| "y", "Yes, go ahead!" | yes-reminder (226 bytes) | yes-reminder |
| "no", "stop." | no-reminder (167 bytes) | no-reminder |
| "  /untangle:off" | nothing | nothing |
| "make it blue" | full block | nothing (under 25 words) |
| 40-word brain dump with pasted ["a","b","c"] | full block | full block |
| empty prompt | nothing | nothing |
| JSON without a prompt key | nothing | nothing |

## One correction on "node ships with Claude Code"
That's true for npm installs. The native Claude Code installer is a standalone binary, so node may not be on PATH on Windows. That's why the Python and bash fallbacks matter, and why they're tested.

## Still open
- The plan-first gate is an instruction, not a hard lock. A PreToolUse hook could enforce it.
- Not yet tested on a real Windows machine.
- Confirmation words are English only.
- The mode is global, not per project.

## Full scripts/hook.sh
```bash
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
  rest="${input#*\"prompt\"}"
  rest="${rest#*:}"; rest="${rest#*\"}"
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
```
