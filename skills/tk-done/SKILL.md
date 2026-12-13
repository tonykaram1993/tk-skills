---
name: tk-done
description: "Finish gate before saying a change is done: checks, real testing, cold review loop, final media and a short report. Covers the end of an implementation or fix, and 'did you test/review it?'."
disable-model-invocation: true
---

Repo rules win on how each step runs (commands, extra checks, a stricter review; an action they forbid goes to CI when CI will run it on this work (judged as **Full suite** below says); otherwise it goes to the user, and that step is blocked until they do it), never on whether it runs: they don't drop a step, replace this skill or replace the delivery after it. Do these in order; don't hand over until all pass (except what the review loop below leaves for the report). Mark each step that can't run, with the reason, in the report: **not applicable** when it doesn't apply to this repo or change (no app, no tests); **blocked** when it applies but couldn't run (app won't start, no reviewer at all). One reviewer missing while the other ran is not blocked.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Checks.** Run the repo's typecheck, lint and format, and the **relevant tests** (below); find the commands in package scripts, Makefile, CI config. Fix what your change broke.
2. **Test it for real.** Exercise every changed behaviour in the running app: browser for UI, terminal/HTTP for APIs. Start dev servers yourself; ask the user only if you can't (missing env, credentials). If a page needs a login, open it and ask the user to log in. Never write to shared or deployed data unless the user says the database is a disposable local one. For a bug or change about one browser, engine or platform (Safari, iOS, Windows), test it there too: Playwright's WebKit counts for Safari; if that's impossible, this step is blocked. For UI built from a design, compare each state with the design and fix differences the spec doesn't overrule (for an approved `tk-prototype` prototype, only layout, behaviour and details the user chose).
3. **Fix now.** Don't park something you can fix in a TODO. TODO only what is blocked outside your control.
4. **Cold review.** Read the whole change set (`git diff --merge-base <base>` plus untracked files) as if it were someone else's PR: naming, placement, duplication, leftovers. Fix. Then run the **review loop** below. No changes after its last round: anything that changes code later goes back through the checks and a new review loop on just that change, with its own limit. Never use one to fix what this loop left, unless the user asks.
5. **Full suite** on the final code, in CI or locally (below).
6. **Media last.** For visible changes, capture screenshots/video now (`tk-demo`, listing design differences without fixing them), so they show the final code.
7. **Report**, short:
   - confidence (high/medium/low) and why; regressions checked
   - what you tested and how; what you couldn't test or left to CI
   - full suite: passed locally, passed in CI, or left to CI
   - a few real records/URLs the user can check themselves
   - review findings left unfixed, blockers first, any fix undone, and any part replaced by a simpler rule, with what that rule gives up
   - open questions and TODOs added

Then, only if no blocker or blocked step remains:
- called by `tk-ship-merge`: hand back to it;
- ran for an implementation or fix the user asked for: deliver with `tk-ship-no-merge`, or `tk-ship-merge` only if the user explicitly asked to merge, never with the repo's own commit and PR steps instead;
- ran because the user asked a question ("did you test it?"): report only.

With a blocker or blocked step left, report and don't deliver until the user decides: a blocker as the review loop says, a blocked step by unblocking it or saying to deliver without it. Saying to deliver without it is the user's call about that step, after being told what it leaves undone (untested, unchecked or unreviewed); a general "merge" or "ship it" isn't enough. It then no longer counts as left, for this work while the reason stays the same, but stays in the report.

## Which tests to run

A full pass on this exact code, local or in CI, always counts: don't repeat it.

- **Relevant tests**, in step 1 and after every fix: the test files you changed, plus those covering the changed code and the code that uses it (`vitest related --run <files>`, `jest --findRelatedTests <files>`, or search for what imports them). When you can't tell what a change affects (dependencies, config, shared test setup), run the full suite instead. After a fix, judge by what the fix changed, not the whole change set.
- **Full suite**, in step 5: leave it to CI only if this run goes on to deliver to a PR/MR you may push, and the CI config shows the tests running on that PR/MR (check its target branch, path filters and draft rules). If CI runs only some of them there, run the rest locally. In every other case (no push allowed, report only, CI skips it), run all of it locally. A failure this change caused is fixed as step 4 says for later changes; one it didn't cause is reported, not fixed. Any code change after the full run, whatever the reason, needs a new one, in CI or locally by the same rule.

## Review loop

From round 2, only blockers (as `tk-review` defines them) keep it going: every extra fix is new code that can add bugs. A round is one `tk-review` run in self-review mode; at most **6 rounds** in total, unless the user sets another limit ("this is the last review" does). Reviews are read-only: no edits while one runs. After fixing, re-run the step 1 checks before the next round.

- **Round 1** covers the whole change set. Fix its blockers and worth-doing items together, then go to round 2. Nothing to fix: done.
- **Round 2 on** looks for blockers only, in what changed since the last round and the code that could affect. Fix only blockers; list any new worth-doing item in the report, however small the fix (step 3 doesn't apply here). No blockers: done.
- **The last allowed round**, even if it's round 1: fix or undo nothing it finds. List its worth-doing items; its blockers are left.
- **A fix this loop made caused a blocker, or didn't clear the one it was for:** never patch it, not even once, least of all where it guesses at intent or handles edge cases. A fix made to pass the checks counts as part of the change it was made for. The limit still holds.
  - **Worth-doing fix:** undo it and list its item as left.
  - **Blocker fix:** replace that part with a simpler rule: one that handles fewer cases than the fix it replaces (a fixed rule instead of a guess at what the user meant), still clears the original blocker and meets the spec. Say what it gives up in the report, or in the hand-over when another skill runs the loop. If no simpler rule meets the spec, undo the fix: the original blocker is left.
  - **That simpler rule or an undo:** the blocker is left.
  - **After any of these**, don't change that part again in this loop, except to pass the checks: a blocker found there is left. A simpler rule or an undo is a fix like any other and needs the next round; with no round left, don't make it, and the blocker is left.
- **A blocker that is left** stops delivery until the user chooses: fix it with another round, or accept it. Both are the user's call alone, about that blocker, after being told what it breaks; a general "merge" or "ship it" isn't enough. An agent working without the user (`tk-implement-auto`) makes neither choice and treats it as left. An accepted blocker no longer counts as left, but stays in the report.
- **Bringing the target branch in** (merge or rebase) gets its own review, outside the limit: blockers only, on the conflict resolutions and how the two sides interact. Fix what it finds and review that fix once; a blocker found then is left.
