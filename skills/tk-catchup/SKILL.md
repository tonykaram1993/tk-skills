---
name: tk-catchup
description: "Catch up on the current thread after time away: why and when it was opened, what was decided, where it left off, whether the work is still needed or already done elsewhere, and bring its branch up to date with its base. Use for 'catch me up', 'where were we', 'what is this thread about', 'is this still needed'."
disable-model-invocation: true
---

Repo rules win. Works on the thread it runs in only. Changes no tickets, never merges this branch into anything, and never changes any branch but this thread's own.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Read the whole story**, not just what is left in context (it may have been summarized):
   - **The thread:** in T3, `t3_thread_list` gives its `currentThreadId`; `t3_thread_read` on it gives `createdAt` (opened), `branch` and `linkedPullRequest`. Read it from the start (`afterPosition: -1`, then `nextPosition`) with a small `maxCharsPerItem`, opening in full only the items that matter (`itemId`, `textOffset`), for what was asked, decided and ruled out, and the base it was started from. Its last activity is the last message before the one that ran this skill. Elsewhere, use the context, with the branch's first commit and reflog (`git log -g`) for the dates.
   - **The work:** the branch's commits, which of them aren't pushed, uncommitted changes, and its PR/MR: draft, open, merged or closed; CI, unresolved review comments, approvals.
   - **Outside the thread:** the ticket and linked tickets (status, comments), the spec and design, and what changed in them since the last activity; notes earlier threads saved in project memory on the same feature, dropped ideas included (`tk-drop`). If a page needs a login, open it in the browser and ask the user to log in.
2. **Fetch, then find the base.**
   - **Its own remote branch** moved on (a reviewer or another thread pushed): fast-forward to it. If both sides have new commits, report them and skip step 4.
   - **The base:** the PR/MR's target; else the base the thread records (the brief, the command that made the branch, the reflog's "Created from"); else the default branch, unless another branch shares commits with this one that the default branch lacks. Never count this branch's own remote copy, or a branch whose merge-base with this one is one of this branch's own commits (a branch made from it, or one that merged it). Still unsure: ask.
   - **With a remote**, the base is always its remote copy (`<remote>/<base>`), never the local branch, in steps 3 and 4 alike.
   - **Parent since merged:** the base becomes the branch it merged into; offer to retarget the PR/MR, never do it unasked. Never change the parent branch.
   - **No update at all** (report how far behind it is, and skip step 4) on the default, a release or a long-lived branch, on a detached HEAD, or with no branch of its own. No remote: use the local base, and never push.
3. **Is it still needed?** Before updating, compare what the thread set out to do with what the base gained since the merge-base: its commits on the files this branch touches and any mentioning the ticket key (`git log <merge-base>..<base> -- <files>`, `--grep`), the PRs/MRs behind them, the code as it is now, the ticket's status, and any newer design that replaced or removed that code. Verdict:
   - **still needed**, or **partly done** (list what's left): go on to step 4;
   - **done by this thread's own PR/MR** (merged): say so, skip step 4 and offer `tk-drop`;
   - **done elsewhere / no longer needed:** show the evidence (commits or PRs/MRs with dates, ticket status, the code that replaced it), skip step 4 and offer `tk-drop`. The user decides.

   A PR/MR closed without merging: say so and ask before step 4.
4. **Update the branch** by merging the base in with `tk-resolve-conflicts`; never rebase or force-push. With uncommitted changes in the worktree, list them and skip the update until the user decides what to do with them. Push only when all of these hold; otherwise keep it local and say which failed:
   - the branch is already on the remote, and nothing was unpushed before this merge;
   - the merge had no conflicts, and its checks passed with no change from you (a conflict you resolved, or code you changed to make the checks pass, waits for `tk-done`'s review);
   - the PR/MR, if any, already targets the base merged in (with a retarget pending, keep it local until the user accepts it and it's done);
   - no blocker is open on this work, and no step `tk-done` left blocked is waiting for the user's decision.

   If the repo forbids agent commits, the merge stays uncommitted and nothing is pushed; any other work waits until the user commits it. Then read what the merge brought in that touches this work: changed APIs or types, moved or renamed code, new rules, the same fix made on both sides, dependency changes.
5. **Overlap.** Other open PRs/MRs, and in T3 the project's unsettled threads (`t3_thread_read` with `limit: 1` gives each one's `branch`), whose changes touch the files this branch changes: name each and what it changes there.
6. **Report.** First a short version, 3 to 5 lines: what this is, where it stands, the next step. Then short sections, leaving out any that is empty:
   - **Why:** what was asked and by whom (`KEY-123 (title)`), in plain words.
   - **When:** opened on (date, how long ago); last activity.
   - **Decided:** decisions with their reasons; approaches ruled out and why.
   - **Need to know:** risks, blockers, TODOs, surprises.
   - **Where you left off:** the step in progress, uncommitted work, questions waiting for the user (a `tk-implement` round, a "go" not given yet), and the next step.
   - **Still needed:** the verdict and its evidence.
   - **Branch:** base, what came in that matters here, conflicts and how they were resolved, checks, pushed or not and why.
   - **PR/MR**, **Changed outside the thread**, **Overlap.**

   Evidence as file:line, commits or PRs/MRs with dates, `KEY-123 (title)`; mark anything inferred rather than checked. Then list every decision this run left for the user (retargeting the PR/MR, the uncommitted changes, a merge waiting for `tk-done` or for the user's commit), and end with one offer: resume the next step (a skill left mid-way picks up where it stopped), or `tk-drop` when the work isn't needed.
