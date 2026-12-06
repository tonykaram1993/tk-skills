---
name: tk-question
description: "Answer a question about how the code works, why it behaves a certain way, what a rule or spec says, or when and why something was requested, by checking the code, history, tickets and specs. Use for 'how does X work', 'why does X happen', 'how is X calculated', 'what does this story mean', 'when did we add X'. If the user thinks something is broken, use tk-bug."
disable-model-invocation: true
---

Repo rules win. Read-only: change no code, data or tickets.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Pin the question.** If it is ambiguous, ask one short clarifying question; otherwise go.
2. **Check every source that owns the answer:**
   - **Code:** trace the real path end to end (front end, back end, config), not just the first match.
   - **History:** `git log -S`/`-G`, `git blame`, and the commits' PRs to learn when it changed and why.
   - **Tickets and specs:** the linked Jira/GitHub issues, spec pages and designs. If a page needs a login, open it in the browser and ask the user to log in.
   - **Running app or data**, read-only, when the code alone can't settle it.
3. **Reconcile.** If the code and the spec disagree, say so: the spec decides what's right unless a later ticket changed it. If the code is wrong, offer `tk-bug`.
4. **Answer concisely:**
   - the answer first, in one to three plain sentences
   - then a few evidence bullets: file:line, `KEY-123 (title)`, commit/PR with date
   - mark anything inferred rather than verified; if it can't be confirmed, say so

   No background, no restating the question. Expand only if the user asks.
