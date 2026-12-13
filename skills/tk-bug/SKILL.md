---
name: tk-bug
description: "Diagnose a bug from a ticket, screenshot, log or description: reproduce it, prove the root cause, explain it plainly, fix only on approval. Use for 'why is this happening' when something looks broken, bug tickets, validating bug claims, and failing, flaky or CI-only tests. A fix that is really a redesign goes through tk-implement. For how/why questions about behaviour nobody reports as broken, use tk-question."
disable-model-invocation: true
---

Repo rules win, but never skip or replace the finish (below). Live, shared and deployed data are read-only unless the user says the database is disposable.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Understand the claim.** Read the ticket, comments, screenshots and logs. Check the claim against the spec first: it may be expected behaviour.
2. **Reproduce it** in the running app, a failing test, a script or the CI output. For flaky or CI-only failures, compare environments: OS, speed, timezone, parallelism, test order. For a bug in one browser, engine or platform (Safari, iOS, Windows), reproduce it there: Playwright's WebKit counts for Safari. If you can't, say so, and say the cause isn't confirmed there.
3. **Prove the root cause.** Trace every layer involved: front end, back end, database, config. Read the other side's code when it's available locally. Confirm by changing one thing and watching the result. A plausible story isn't enough: validate twice.
4. **Small fix or redesign?** Judge by the fix you'd recommend. It stays here when it keeps the design and behaviour as they were meant to be, even if it adds a guard, a message or a swap to a component the app already has. It goes through `tk-implement` when it is really a new design or new behaviour: new or rebuilt UI (such as a custom control in place of a native one), a new flow, or anything that needs a decision on how it should look or work. That holds even if it also removes the cause and the user already asked for the fix. If only another team can make it, report as step 5 says instead. For a redesign, reply with:
   - the cause in one paragraph, with file:line
   - one line: "This fix is a new design (<what>), so it goes through `tk-implement`.", adding, if a smaller fix only eases it, "A smaller fix, <what>, only eases it: say so to take it instead."
   - then `tk-implement`'s first message: for UI with no agreed design, its line on why and `tk-prototype`'s first round (`tk-implement` step 3). If the user only asked why, end the handover line with "Say "plan it" to start." and stop there.

   From there `tk-implement` runs in full: rounds, plan, waiting for "go". Picking the smaller fix, at any point before that "go", brings the work back here: fix it as step 6 says. If a fix in progress turns out to be a redesign, or the user picks one from step 5's options, undo your own changes for the fix (only those, never anyone else's) and hand over the same way.
5. **Report**, short and plain:
   - cause in one paragraph, with file:line
   - fix options and a recommendation; whether another team must act
   - what changes for users once fixed, and a scenario the user can test themselves

   Stop here unless the user already asked for the fix.
6. **Fix** on go: the smallest change that removes the cause (or the smaller fix picked in step 4, saying what still happens for users), plus a regression test. Re-run the reproduction, show before/after when visible, then `tk-done`.

**Finish:** every path that changes code, here or through `tk-implement`, ends with `tk-done`, which delivers with `tk-ship-no-merge` (`tk-ship-merge` only on an explicit ask to merge). Repo rules change how their steps run, never whether they run: a repo's own review, test or ship steps go inside them, not in their place.

If another team must act, offer a handoff (`tk-message`).
