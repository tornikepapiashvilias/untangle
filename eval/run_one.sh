#!/usr/bin/env bash
# Usage: run_one.sh <prompt-id> <off|plugin> <outdir>
set -u
EVAL="$(cd "$(dirname "$0")" && pwd)"; PLUGIN="$(dirname "$EVAL")"
id="$1"; arm="$2"; out="$3"
row="$(jq -c --arg id "$id" '.[]|select(.id==$id)' "$EVAL/prompts.json")"
prompt="$(jq -r .prompt <<<"$row")"; repo="$(jq -r .repo <<<"$row")"; mode="$(jq -r .mode <<<"$row")"
work="$(mktemp -d)"; export UNTANGLE_HOME="$(mktemp -d)"; mkdir -p "$UNTANGLE_HOME"
if [ "$arm" = "plugin" ]; then echo "$mode" > "$UNTANGLE_HOME/mode"; else echo off > "$UNTANGLE_HOME/mode"; fi
cd "$work"
if [ "$repo" = "true" ]; then
  cp -r "$EVAL/fixture-repo/." . && git init -q && git add -A && git -c user.name=t -c user.email=t@t commit -qm init
fi
timeout 400 claude -p --plugin-dir "$PLUGIN" --permission-mode acceptEdits "$prompt" > "$out/$id.$arm.txt" 2>/dev/null
if [ "$repo" = "true" ]; then git add -A >/dev/null 2>&1; git diff --cached --stat > "$out/$id.$arm.diff"; else : > "$out/$id.$arm.diff"; fi
rm -rf "$work" "$UNTANGLE_HOME"
