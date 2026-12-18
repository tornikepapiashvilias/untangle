# Research behind Untangle

The first design for this plugin came from a research summary written with Gemini. This page checks its main claims against the published studies and explains how each one shaped the plugin. Short version: **the design ideas hold up, but several of the science claims were stated more strongly than the evidence allows.** The plugin only relies on the parts that are well supported.

## What the research supports

| Claim | Verdict | Evidence |
|---|---|---|
| Acute THC hurts working memory and verbal memory | **Well supported** | Consistent across controlled dosing studies and reviews (for example Ranganathan & D'Souza 2006, *Psychopharmacology*; Broyd et al. 2016, *Biological Psychiatry*). |
| Being high spreads word associations further ("hyper-priming") | **Supported, but by one small study** | Morgan et al. 2010 tested people while intoxicated in a naturalistic setting and found semantic hyper-priming. Not a lab-controlled dose, so treat it as suggestive. |
| Cannabis makes you rate your ideas as more creative than they are | **Supported** | Hu, Barnes et al. 2022, *Journal of Applied Psychology*: cannabis raised "joviality" and people's ratings of their own ideas, but independent judges did not rate the ideas as more creative. |
| Low doses boost creative, divergent thinking | **Overstated** | Kowal et al. 2015, *Psychopharmacology*: a high-potency dose *impaired* divergent thinking, and a low dose gave **no improvement** over placebo. Schafer et al. 2012 found a small fluency gain only in people who scored low on creativity sober. |
| THC disrupts the Default Mode Network, and the posterior cingulate "correlates strongly" with feeling high | **Partly supported, overstated** | Imaging studies do show changed connectivity in default-mode and salience regions, but results vary and "correlates strongly" is not an established finding. |
| THC causes striatal dopamine release and "aberrant salience" | **Mixed** | Some PET studies found a modest release, others found none. "Aberrant salience" is a theory from psychosis research, not a measured effect of a normal high. |
| Stoned typing shows "derailment" and "tangentiality" | **An analogy, not a finding** | These are clinical terms for thought disorder in psychiatric patients. They describe the feel of a brain dump well, but no study applies them to ordinary cannabis use. |
| NLP studies show higher word counts and "anchor loops" | **No source found** | We could not find a study behind this. Treat it as unsupported. |
| People underestimate their impairment while high | **Some support, mixed** | Driving studies show some people underrate impairment, but self-awareness varies a lot. |

**Plain summary:** being high makes ideas come faster and further apart, makes it harder to hold a long sentence together, and makes every idea feel great. It does not reliably make people more creative. That is exactly the gap the plugin fills: keep the wide associations, supply the structure and the honest filter.

## How the AI behaves, and why the plugin is built this way

- **Claude is already good at messy prompts.** In our side-by-side test, plain Claude understood the brain dump and gave a sensible answer. So the plugin's value is not "understanding". It is the extras a normal answer skips: a one-line check that it got the goal, a parked list so side ideas aren't lost, building on the best analogy, and catching contradictions.
- **AI models tend to flatter.** Language models are known to agree with users and praise their ideas (Sharma et al. 2023, "Towards Understanding Sycophancy in Language Models"). Combined with the joviality effect above, a high user plus a flattering AI is a bad loop. That is why the protocol says "honest beats flattering" and includes a **Heads up** line, and why `/untangle:riff` scores ideas instead of praising them.
- **Instructions work best when they arrive every turn.** A skill only runs when Claude decides to use it. A `UserPromptSubmit` hook adds the instructions to every message while the mode is on, so the behavior is consistent. The instructions are kept short, because long injected text gets diluted.
- **Creativity: separate going wide from choosing.** Research on creativity splits it into divergent thinking (many ideas) and convergent thinking (picking and building one). A high user is strong on the first and weak on the second. `/untangle:riff` forces the two phases apart: six deliberately different variations first, then an honest score, one pick, its biggest risk and a first step.
- **Safety.** Because judgment can be lower, the protocol asks Claude to state the plan and wait for a clear yes before anything large or hard to undo, such as deleting files or pushing code.

## What was tested

With the same brain-dump prompt (in the README), mode off gave a good but standard answer. Mode on added the one-line restatement, turned the restaurant-kitchen analogy into the main screen design, parked side ideas, and caught a real contradiction (rain only waters outdoor plants). `/untangle:riff` produced six distinct directions, scored them, flagged the original idea's flaw, and gave a concrete first step.

## Sources

- Morgan, C. J. A., et al. (2010). Hyper-priming in cannabis users: a naturalistic study of the effects of cannabis on semantic memory function. *Psychiatry Research*.
- Kowal, M. A., et al. (2015). Cannabis and creativity: highly potent cannabis impairs divergent thinking in regular cannabis users. *Psychopharmacology*. https://pmc.ncbi.nlm.nih.gov/articles/PMC4336648/
- Hu, Y., Barnes, C. M., et al. (2022). Cannabis use does not increase actual creativity but biases evaluations of creativity. *Journal of Applied Psychology*.
- Schafer, G., et al. (2012). Investigating the interaction between schizotypy, divergent thinking and cannabis use. *Consciousness and Cognition*.
- Sharma, M., et al. (2023). Towards understanding sycophancy in language models. arXiv:2310.13548.
