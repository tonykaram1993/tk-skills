---
name: tk-implement
description: "Turn a ticket, spec or feature request into a confirmed plan through numbered rounds of decisions. Use when the user says grill/grilling, or hands over a ticket link, spec or design for a feature or story to implement. Bug tickets go to tk-bug, which hands over here when the fix is a redesign; epic estimates to tk-spec-planning."
disable-model-invocation: true
---

Repo rules win, but never skip or replace `tk-done` and the delivery after it (step 6).

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Read everything first**, starting with the ticket's status, which may mean stopping (**Ticket status** below): the ticket, its linked tickets, subtasks and comments, the spec, the design (Figma), the code it touches, and any notes earlier threads saved in project memory on the same feature, dropped ideas included (`tk-drop`): start from what they found, and re-check only what the plan depends on and could have changed since the note's date. If a page needs a login, open it in the browser, ask the user to log in, then continue. Spec beats design; the design still supplies values the spec leaves out. Handed over by `tk-bug` (its step 4), the proven cause is part of the task, and its message comes first, unless `tk-bug` already sent it: the cause and the handover line, then this skill's first message. If the user picks the smaller fix it names, at any point before "go", this skill and any prototyping end and the work goes back to `tk-bug`.
2. **Facts are yours, decisions are the user's.** Look up anything the code, tickets or tools can answer. Ask only what needs a decision.
3. **Ask in rounds.** A round holds every question that doesn't depend on an unanswered one. Number questions across rounds (round 2 continues at the next number):

   **Q<n>. <title>**: <one or two sentences>. a) … b) …

   ➡️ <recommendation, one line>

   The recommendation is always its own paragraph, with a blank line before and after it, never inside the question or its options.

   **Only questions until all are answered.** A round's message holds its questions and nothing else: no findings, assumptions, scope, plan or recap of the answers so far. A fact the user needs to decide goes inside its question; the rest waits for the summary (step 6). Exceptions: an explanation the user asked for or needs (step 4), the `tk-bug` handover above the first message (step 1), anything that stops you from going on (a login, the ticket's status), and a one-line note the user's rules require (skills used), below the questions.

   Don't ask what has an obvious answer: keep it as an assumption for the summary. If getting it wrong would change what you ask, it's a question. Name tickets as `KEY-123 (title)`, never the bare key.

   **Prototypes come before questions.** Run `tk-prototype` right away, without asking first, when the user asks for prototypes or isn't sure how something should look, or when UI work (a `tk-bug` handover included) has no agreed design and a layout that shapes how the feature looks or works is open (no design, approved prototype, spec, user's description or existing pattern in the app settles it), whenever that comes up: before round 1, after an answer opens one, or after the summary. A small gap (an empty state, an error banner) is a question or an assumption instead, and layouts that open together share one run. Unless the user asks, work that isn't UI, and UI whose design is settled, gets none. When you start them without the user asking, the first prototype message for each layout question opens (below any `tk-bug` handover) with one line saying why ("No agreed design for <what>, so here are prototypes; say 'skip' to go straight to questions"). Run them once per layout question: after a skip or a drop, run them again only when a new, different one opens or the user asks. While prototyping, ask none of the rounds' questions: each message is only `tk-prototype`'s own (plus the `tk-bug` handover above the first one, that line and a note the user's rules require), for as many rounds as it takes, and picking one isn't a numbered question. Questions, explanations and anything else for the rounds wait. Once one is approved, or the user skips or drops prototyping (the design is then an open question, unless an earlier design, an approved prototype or the user's reply settles it), start or resume the rounds, asking again only the questions still open: one the approved prototype settles (layout, behaviour, a detail the user chose) counts as answered and goes in the summary as a decision, while what it leaves open and where it departs from the spec become questions. The approved prototype becomes the design for layout, behaviour and any detail the user chose; list those, with its label and file path, in the summary.
4. **Answers come terse** ("1. a 2. ok 3. b"). "ok"/"agree" accepts the recommendation. If an answer is unclear or asks to explain, re-explain only that point in plainer words with an example before moving on. While any question is unanswered, skipped ones included, the next round asks those again, plus any new ones the answers opened.
5. Only work blocked outside the user's control (back end not ready, flag missing) becomes a TODO entry, saying what and why. Everything else gets decided now.
6. **Finish**, only once no question is open, with a summary in this order: what you assumed, what you'll build (scope and decisions; after a `tk-bug` handover, also what changes for users once fixed and a scenario they can test), the plan (steps in order), TODOs, and branch name (per `tk-ship-no-merge` naming). The message's last line, on its own with nothing after it (notes, ticket status and skills used go above), is:

   **⏸️ Waiting for you: say "go" and I'll start.**

   Don't ask for "go" anywhere else in the message. Wait for it: until then, every reply (an answer, an updated plan) ends with the same line, except a round and prototype messages (step 3), which never carry it; a new question gets a round first. When prototyping ends, the next message is a round if anything is open (a skipped or dropped design is, unless step 3 counts it settled), otherwise the updated summary ending with the line. On "go", move the ticket to Dev and implement. After implementing, run `tk-done`, which delivers with `tk-ship-no-merge` (`tk-ship-merge` only on an explicit ask to merge); repo rules change how their steps run, never whether they run.

## Ticket status

Applies to every ticket that feature work delivers (subtasks, not the parent story). Bug tickets (`tk-bug`), including those it hands over here, are neither checked nor moved. Dev, Waiting MR and Done stand for the tracker's own names for in development, waiting for the PR/MR to be reviewed or merged, and finished.

| When | Status | Do |
| --- | --- | --- |
| Starting | Before Dev (Ready for dev, To do, Backlog…) | Plan, then move it to Dev on "go", before changing code |
| Starting | Dev | Carry on |
| Starting | Waiting MR, Done or anything else past Dev, or cancelled | Something is wrong: **stop**, change nothing, and tell the user the status and any PR/MR you find for it. Continue only if they say so |
| PR/MR open and not a draft, or a draft marked ready (`tk-ship-no-merge`) | Dev or before | Move it to Waiting MR. While the PR/MR is a draft, leave it in Dev |
| PR/MR merged (`tk-ship-merge`) | Anything before Done | Move it to Done, unless the PR/MR merged into another feature branch (stacked work) or the ticket has another one open: then leave it and say so |

- The starting check is for new work, not for later changes to a PR/MR this work already opened.
- Read the status again right before each move: if it's already there or further on (the tracker may move it itself), leave it. Never move a ticket backwards unless the user says so.
- If a move isn't possible (no access, no matching status, a required field you'd have to guess), tell the user which move is left and carry on.
- Report each move: `KEY-123 (title): Ready for dev → Dev`.
