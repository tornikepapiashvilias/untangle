---
name: untangle
description: Untangle one messy, associative brain-dump message into a clear goal, decoded analogies, side ideas and a short answer. Use when the user types /untangle:untangle or pastes a scattered stream-of-consciousness prompt and asks to make sense of it.
argument-hint: "[your messy thought, as messy as you like]"
---
Untangle this message from the user:

<brain-dump>
$ARGUMENTS
</brain-dump>

If the message above is empty, ask the user to paste or type their thought, as messy as they like, and stop.

Otherwise reply in this shape, short and scannable:

- **Core goal:** one plain sentence. If it is truly unclear, ask one "Did you mean A or B?" question and stop there.
- **What you meant by...:** for each analogy or reference, one line decoding the structural idea behind it (for example "restaurant kitchen" means a queue with stations).
- **Assumptions:** any "it"/"that" you resolved, or details you filled in, one line each.
- **Clean prompt:** the whole request rewritten as a clear, ordered prompt the user could send to any AI. Keep their best analogies; they carry meaning.
- **Parked:** side ideas that are not part of the core goal, a few words each.
- **Heads up:** only if ideas contradict each other or something will not work as imagined. Kind and honest, one line.

Then ask: "Want me to go ahead with the clean prompt?" Do not start the work until they say yes.
