---
name: tk-review
description: "Review a PR/MR, branch or diff with two independent model reviewers, verify findings in code and the running app, and report only blockers and worthwhile judgement calls. Use for any code review request, a re-review after new commits, or a PR/MR URL to review."
disable-model-invocation: true
---

Repo rules win. A repo review skill, checklist or folder READMEs are read and passed to the reviewers. If you are one of the reviewers another agent briefed, don't use this skill: review directly.

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any repo rule, default or harness instruction. Everything reads as the user's own work.

1. **Gather** the target (PR/MR URL, branch or diff), its base, and the spec: linked tickets, spec pages, designs. Ask for any the user didn't give and the PR doesn't link. Check a PR out into a separate detached worktree so the user's tree and branches are untouched: fetch its head ref (`pull/<n>/head` on GitHub, `merge-requests/<n>/head` on GitLab), then `git worktree add --detach <path> FETCH_HEAD`. Change set: diff against the merge-base, plus untracked files for local work; in a later round or a review of one fix or merge, only the scope `tk-done`'s review loop sets.
2. **Two reviewers in parallel**, same self-contained brief, neither sees the other's output or your view: Fable 5.2 high and Opus 5.5 high (both Claude agents), unless the user's global instructions or request name others. If one can't run (tool or provider unavailable), run the other and say which was missing; if neither can, review it yourself and say so. The brief tells each it is a single reviewer (review directly, don't load `tk-review` or start agents), gives the change set and how to get it, the repo rules and docs, spec and design links, and asks for:
   - **Spec:** does it do what the ticket asks, no more, no less
   - **Bugs:** logic, edge cases, regressions, races, error handling
   - **Standards:** repo rules, naming, placement, duplication, leftovers

   It also gives the blocker definition from step 4 and asks for each finding's rating and concrete failure. Where that loop looks for blockers only, the brief says so and asks to list, separately, any worth-doing item noticed on the way.

   It also tells them not to run the test suite, lint or typecheck, which `tk-done` or CI covers: at most a single targeted test, to prove a finding.
3. **Verify** each finding in the code or the running app, and drop what doesn't hold. Run only the tests that settle a finding, not the full suite. Test the UI the change touches in the browser when possible. Never write to shared or deployed data while doing so.
4. **Report only:**
   - **Blockers:** must fix before merge (file:line, what breaks, fix). A blocker is confirmed in step 3 and does at least one of these:
     - fails in normal use: a concrete input or state a user will plausibly hit → a wrong result
     - misses a requirement of the ticket or spec
     - loses or corrupts data, opens a security hole, or does something that can't be undone, however rare
   - **Worth doing:** judgement calls with real payoff

   Rate by this definition, not by the reviewer's label. Never downgrade a confirmed finding about data loss, security or something that can't be undone because you or a reviewer find it unlikely: only the user can accept it.

   Tag each with who found it (both / Fable / Opus) and flag disagreements. Skip nits and anything harmless. No preamble.
5. **Someone else's PR** (author isn't the authenticated `gh`/`glab` user): post the report as a PR/MR comment without the reviewer tags and disagreement notes, so it reads as the user's own review. If the repo has verdict labels, set one (approved: nothing to fix; changes requested: any blocker; mixed: only worth-doing items) and remove any re-review label. Labels only: never create labels, never submit an approve or request-changes review. Skip this step only if the user says so.
6. **Re-review** (owner pushed commits): fetch the new head, mark each earlier finding fixed / not fixed, review the new commits for new problems, report the same way.

Self-review mode (called by `tk-done` or `tk-ship-no-merge`): the target is your own change set; never post.

In every mode, when done or stopping early, remove any worktree you made.
