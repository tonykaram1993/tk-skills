---
name: tk-bug
description: "Diagnose a bug from a ticket, screenshot, log or description: reproduce it, prove the root cause, explain it plainly, fix only on approval. Use for 'why is this happening' when something looks broken, bug tickets, validating bug claims, and failing, flaky or CI-only tests. For how/why questions about behaviour nobody reports as broken, use tk-question."
disable-model-invocation: true
---

Repo rules win. Live, shared and deployed data are read-only unless the user says the database is disposable.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Understand the claim.** Read the ticket, comments, screenshots and logs. Check the claim against the spec first: it may be expected behaviour.
2. **Reproduce it** in the running app, a failing test, a script or the CI output. For flaky or CI-only failures, compare environments: OS, speed, timezone, parallelism, test order.
3. **Prove the root cause.** Trace every layer involved: front end, back end, database, config. Read the other side's code when it's available locally. Confirm by changing one thing and watching the result. A plausible story isn't enough: validate twice.
4. **Report**, short and plain:
   - cause in one paragraph, with file:line
   - fix options and a recommendation; whether another team must act
   - what changes for users once fixed, and a scenario the user can test themselves

   Stop here unless the user already asked for the fix.
5. **Fix** on go: the smallest change that removes the cause, plus a regression test. Re-run the reproduction, show before/after when visible, then `tk-done`.

If another team must act, offer a handoff (`tk-message`).
