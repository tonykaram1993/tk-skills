---
name: tk-spec-analysis
description: "Deep dive into specs and designs before implementation: compare them with each other and with what the app does today, then list the questions that clear up everything unknown, missing or contradicting, ready to send to the PO. Use for 'analyse this spec', 'what should we ask the PO', 'what's missing in these specs', and to work through the answers. To plan or build, use tk-implement."
disable-model-invocation: true
---

Repo rules win. Read-only: change no code, data, tickets, specs or designs, and post nothing. The goal is that nothing is left to ask once implementation starts.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Collect** every spec and design the user gives (links, files, screenshots), plus linked tickets, subtasks, comments and spec pages. If a page needs a login, open it in the browser, ask the user to log in, then continue. Save what only you can open (pages behind a login, design screens as images) to the scratch directory, so sub-agents can read it. No design, or no code yet: say so and analyse the rest. If you can't open a source, list it in the output; never guess what it says.
2. **Split** the work across parallel sub-agents, on the model you run on (your native sub-agent tool, no model override):
   - **one per feature area or screen**, usually 2 to 6: its part of the spec and design against the current code
   - **one across the whole spec and design**: contradictions between sections, terms used in two ways, flows that cross areas, areas nobody described

   If they can't all run at once, queue the rest. A spec that is one small area: do it yourself, both views. No sub-agent tool: the same, one area at a time. Each brief is self-contained: the sources and where they are, its part, the repo path, the checklist below, read-only, start no agents. Each returns every requirement and screen in its part as clear or with its gaps, what the app does today (file:line), and for each gap both sides quoted with where they are.
3. **Check and merge.** Every section and screen must be covered; go back for what isn't. Confirm each gap in the sources yourself. Drop it if the spec, design, code, tickets, comments or git history already answer it; sources that disagree are not an answer, unless the owner already settled it (a later comment or ticket). Join duplicates, and gaps that one answer settles.
4. **Sort** what's left:
   - **Question:** a wrong guess means rework or wrong behaviour for users. So is every contradiction, even where `tk-implement` would let the spec win; only a cosmetic one that the app's own convention settles (a number format) becomes an assumption.
   - **Assumption:** small, with an obvious answer (what the app already does elsewhere, the usual convention). State it, so the reader only has to object.

   Give each to whoever can answer it: **PO** (behaviour, rules, scope, texts), **designer** (looks, missing states and screens), **back end** or another team (data, endpoints, limits, when someone else owns that code) or **you**, the user (technical choices). If a question or assumption depends on an open question, hold it back until that is answered.
5. **Output** as below, then wait for the answers.

## Checklist

- **Contradictions:** spec against itself, the design, its tickets and comments, and what the app does today. Is a difference from today a wanted change or an oversight?
- **Rules:** who may see and do what; validation, limits, defaults, formats, rounding, time zones, sorting; what happens on cancel, undo, delete, or two people editing at once.
- **States:** empty, loading, error, no permission, one item, very many, long text, disabled, after success.
- **Data:** where each field comes from and whether it exists yet; what happens to existing records; what else uses the same data or screen and would change.
- **Interface:** exact texts and their translations, mobile, keyboard and accessibility, light and dark, where the app has them.
- **Around it:** notifications, emails, exports, history, tracking, feature flag and rollout, what is out of scope, how we know it's done.

Use what fits this spec. A point that doesn't apply is not a gap.

## Output

In the thread only, no file. First, for the user, a few lines: what was read (links or paths), what couldn't be opened, what the app already has, and the number of questions per reader. Then **Held back**, if anything is: one line each, the gap and the question it waits for.

Then one fenced block per reader (PO, designer, back end or other teams, in that order; the user's own part last), most important question first, each block making sense on its own to someone who sees nothing else:

```
<Feature>: questions for <reader>

Q1. <title>
<What is unclear, in one to three sentences, and where: spec section, design screen, or how the app works today.>
Why it matters: <one line>
a) …  b) …
Suggested: a, <why, in a few words>

We'll assume the following unless you say otherwise:
A1. <assumption>

You can answer like "Q1: a, Q2: ok" (ok = the suggestion).
```

- Leave out a reader with nothing to answer. Put the user's own part in the same format but as normal text, not a block.
- Number questions and assumptions across all readers and rounds (Q1…, A1…). Never renumber or reuse a number.
- Write it as `tk-message` says, including no attribution: plain words the reader knows. No file names or code terms outside the back end's and the user's parts. Name tickets `KEY-123 (title)`.
- One decision per question. Offer options only when they are real; ask openly for what only the reader knows (a text, a number), still with a suggestion if you have one.

## Answers

The user pastes answers, in any form and often only some, or says the spec or design changed (read it again and compare). In a new thread they paste the whole last output too, not just the blocks; if it's missing, ask for it. If it matters and isn't clear who answered, ask.

1. **Check each answer** against the spec, design, code and the other answers. Close the question if it is settled; an answer that knowingly overrules the spec or design wins over it. "ok" and "you decide" take the suggestion; if there was none, ask again. Out of scope, or not in this version, closes it as that; "I'll answer later" leaves it open.
2. **Assumptions** stand unless someone objects, and never keep the list open. Record them as assumed, not as the reader's decision. An objection that gives the new rule settles it; one that doesn't becomes a question. If a later answer changes one, replace it with a new assumption or question.
3. **Ask again only what needs it.** An answer that is unclear, misses the point, or clashes with another answer to the same question keeps its number, reworded. A new gap, or two settled answers that don't work together, gets a new number. When an answer changes something settled earlier, keep the old entry in the settled list, marked "replaced by Q<n>" (or A<n>): it no longer counts, but its number stays taken. Add what was held back and can now be asked.
4. **Output again**, complete enough to continue from in a new thread. For the user: the sources, with any still unread; everything settled so far (number, decision, who decided), with assumptions and out of scope; what is held back. Then the blocks with the open questions, marked "(new)" or "(asked again)" and updated with what was decided since, and the new assumptions. Repeat earlier assumptions only for a reader who hasn't replied at all.
5. **Finish** when no question is open or held back and no source is unread, unless the user says to go without it: the full settled list, plus the places where the spec or design now says something else, so its owner can update it, and a block for any assumption its reader hasn't been sent yet. Offer `tk-implement` to plan the build, or `tk-spec-planning` to estimate it. Run either with the settled list as decided: it wins over the spec and design, only what is new gets asked, and numbering continues.

If the user wants to start with questions still open, say what each one blocks and what can be built without it.
