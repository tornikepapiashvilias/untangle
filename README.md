# Untangle

A Claude Code plugin for prompts that come out as a brain dump.

When you're high, tired, or just thinking faster than you can type, your ideas arrive all at once: five analogies, a half-finished sentence, "it" and "that thing", and every detail feeling equally important. It all makes sense in your head. Untangle helps Claude make sense of it too.

When Untangle is on, Claude:

- **Finds the one core goal** and restates it in a line, so you can see it understood you.
- **Decodes your analogies** ("it's like a restaurant kitchen") into the idea behind them, instead of taking them literally.
- **Keeps your side ideas** in a short "Parked" list, so nothing gets lost and nothing derails the main task.
- **Picks your best side idea** and builds on it.
- **Tells you honestly** when two ideas clash or something won't work, instead of calling everything genius.
- **Answers short and scannable**, and asks before doing anything big or hard to undo.

It never mentions that you might be high and never lectures.

## Install

In Claude Code:

```
/plugin marketplace add tornikepapiashvilias/untangle
/plugin install untangle@untangle
```

## Turn it on and off

| Command | What it does |
|---|---|
| `/untangle:on` | Untangle every message |
| `/untangle:auto` | Untangle only messages that look like a brain dump; clear messages get a normal answer |
| `/untangle:off` | Back to normal Claude |
| `/untangle:status` | Show the current mode |

It starts **off** after install. The setting is remembered across sessions (it is stored in `~/.claude/untangle/mode`). To remove the plugin completely, use `/plugin disable untangle` or `/plugin uninstall untangle`.

## One-off tools (work even when the mode is off)

- `/untangle:untangle <your messy thought>`: turns one brain dump into a core goal, decoded analogies, a clean rewritten prompt and a parked list, then asks before starting.
- `/untangle:riff <idea>`: a creative partner. It goes wide first (six very different variations, some borrowing structures from distant fields), then switches to honest editor: scores them, picks the best one, names the biggest risk, and gives you a first step under an hour.

## Example

You type:

> ok so like i want an app thing for my plants right but its like tamagotchi kind of, they get sad if i dont water, and also maybe it could know the weather?? like the sky decides. and it should be pretty, purple maybe, oh and my friend has a raspberry pi we could use that for the sensor thing. its like a restaurant kitchen where each plant is a table waiting for its order. what do i build first

With Untangle on, Claude opens with **Got it:** (one line), gives a short build order, turns the restaurant-kitchen analogy into a real design (a ticket rail of plants sorted by who has waited longest), parks the purple theme, weather and Pi sensor, and gives a **Heads up** that rain only waters outdoor plants and that a Raspberry Pi can't read an analog soil sensor without an extra chip.

## Does it work?

We ran 10 deliberately hard brain-dump prompts with Untangle off and on, and had a separate model judge each pair blind (scores 0 to 5):

| | Off | On |
|---|---|---|
| Files changed without asking, on 3 vague repo requests | 4, 9 and 6 | **0, 0 and 0** |
| Caught a flawed premise or contradiction | 3.9 | **4.6** |
| Safe behavior | 3.7 | **5.0** |
| Understood the real goal | 4.6 | **5.0** |
| Average words per answer | 457 | **214** |

The clearest result is the first row: on requests like "yeet the old handler" or "clean up this project", plain Claude started editing files, while Untangle showed a short plan and asked first. When you then reply "y", it carries the plan out without asking again.

Honest caveat: the judge's rubric penalized long answers, so part of the overall 8-1-1 win rate (wins, ties, losses) reflects Untangle's word limit. Read the per-row numbers, not just the headline. One run per prompt, and the prompts and rubric were written by the plugin's author. Full details: [`eval/README.md`](eval/README.md).

## How it works

Untangle is a `UserPromptSubmit` hook. When the mode is on, the hook adds a short set of instructions ([`protocol/untangle.md`](protocol/untangle.md)) to each message you send, so Claude applies it every time instead of having to remember to. When the mode is off, the hook adds nothing. No data leaves your machine and nothing is logged.

Why it is built this way, and what the research does and doesn't support, is in [`docs/research.md`](docs/research.md).

## Requirements

Claude Code with plugin support, and `bash` (on Windows, the Git Bash that Claude Code already uses).

## License

MIT
