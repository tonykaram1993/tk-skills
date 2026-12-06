---
name: tk-done
description: "Finish gate before saying a change is done: checks, real testing, cold review loop, final media and a short report. Covers the end of an implementation or fix, and 'did you test/review it?'."
disable-model-invocation: true
---

Repo rules win. Do these in order; don't hand over until all pass (step 4's cap excepted). Mark each step that can't run, with the reason, in the report: **not applicable** when it doesn't apply to this repo or change (no app, no tests); **blocked** when it applies but couldn't run (app won't start, no reviewer at all). One reviewer missing while the other ran is not blocked.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Checks.** Run the repo's typecheck, lint, format and tests (find them in package scripts, Makefile, CI config). Fix what your change broke.
2. **Test it for real.** Exercise every changed behaviour in the running app: browser for UI, terminal/HTTP for APIs. Start dev servers yourself; ask the user only if you can't (missing env, credentials). If a page needs a login, open it and ask the user to log in. Never write to shared or deployed data unless the user says the database is a disposable local one. For UI built from a design, compare each state with the design and fix differences the spec doesn't overrule (for an approved `tk-prototype` prototype, only layout, behaviour and details the user chose).
3. **Fix now.** Don't park something you can fix in a TODO. TODO only what is blocked outside your control.
4. **Cold review.** Read the whole change set (`git diff --merge-base <base>` plus untracked files) as if it were someone else's PR: naming, placement, duplication, leftovers. Fix. Then run `tk-review` in self-review mode. Reviews are read-only: no edits while one runs. Fix the findings, re-run the step 1 checks, then review only what the fixes changed. Repeat until a round finds nothing left to fix (no blockers, no worth-doing items), at most 5 `tk-review` runs in total. If the fifth still finds something, leave those findings unfixed and list them in the report: a blocker among them stops delivery, worth-doing items alone don't. No changes after the last review: anything that changes code later goes back through the checks and a review of that change.
5. **Media last.** For visible changes, capture screenshots/video now (`tk-demo`, listing design differences without fixing them), so they show the final code.
6. **Report**, short:
   - confidence (high/medium/low) and why; regressions checked
   - what you tested and how; what you couldn't test
   - a few real records/URLs the user can check themselves
   - open questions and TODOs added

Then, only if no blocker or blocked step remains:
- called by `tk-ship-merge`: hand back to it;
- ran for an implementation or fix the user asked for: deliver with `tk-ship-no-merge`, or `tk-ship-merge` only if the user explicitly asked to merge;
- ran because the user asked a question ("did you test it?"): report only.

With a blocker or blocked step left, report and don't deliver.
