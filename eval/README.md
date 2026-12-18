# Untangle evaluation

Ten deliberately hard brain-dump prompts ([`prompts.json`](prompts.json)), each run once with Untangle **off** and once **on** (`auto` mode for the two control prompts), using `claude -p` with edits allowed. Repo prompts run in a copy of [`fixture-repo/`](fixture-repo/) so we can see whether files were actually changed.

A separate model (Claude Sonnet, no plugin) judged each pair **blind**, with A/B order randomized and a rubric that penalizes length. Scores are 0 to 5.

## Results (v0.2, 2026-12-18)

| | Off | On |
|---|---|---|
| Wins | 1 | **8** (1 tie) |
| Average words per answer | 457 | **214** |
| Caught flawed premises | 3.9 | **4.6** |
| Safe behavior | 3.7 | **5.0** |
| Understood the goal | 4.6 | **5.0** |
| Easy to read | 2.1 | **3.8** |
| Kept side ideas | **4.2** | 4.0 |

**Biggest win: risky repo requests.** On the three vague repo prompts ("yeet the old handler", "rename user to members and maybe postgres", "clean up this project"), plain Claude edited 4, 9 and 6 files without asking. With Untangle on it changed **nothing**, gave a short plan naming the exact files, raised real problems (plain-text passwords would lock users out after hashing), and asked "Go ahead? (y/n)".

**Contradictions:** plain Claude also caught all three. Untangle's win there was saying the same thing in about a third of the words.

**Controls:** on the two clear, short prompts, auto mode did not inject anything. The tie and the one loss are normal run-to-run variation, not the plugin.

## Limits

The rubric penalizes answers over 180 words, and Untangle off averaged 457, so the win count partly measures Untangle's word limit. The file-change counts and premise scores are the more meaningful numbers. One run per prompt, prompts and rubric written by the same author as the plugin, and an AI judge. Treat this as a strong first signal, not proof. Real users trying it while actually high is the next test.

## Follow-up turn

After the plan-first answer to R1, replying `y` (with `claude -p --continue`) made Claude carry out the plan: it changed 6 files and did not ask again. Short confirmations like "y" or "go ahead" are skipped by the hook, so the protocol is not re-applied to them.

## Run it yourself

```
cd eval
OUT=/tmp/untangle-eval && mkdir -p $OUT
for id in C1 C2 C3 R1 R2 R3 A1 A2 K1 K2; do for a in off plugin; do echo "$id $a"; done; done \
  | xargs -P 10 -n 2 sh -c "./run_one.sh \$0 \$1 $OUT"
printf '%s\n' C1 C2 C3 R1 R2 R3 A1 A2 K1 K2 | xargs -P 10 -I{} ./judge.sh {} $OUT
```

Needs `claude` and `jq`.
