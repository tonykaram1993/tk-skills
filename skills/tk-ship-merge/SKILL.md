---
name: tk-ship-merge
description: "Ship and merge: everything tk-ship-no-merge does, then merge the PR/MR and clean up. Only when the user explicitly asks to merge."
disable-model-invocation: true
---

Repo rules win, except that merging is the user's call. Run this only when the user invoked it, or when a chain the user started (a skill they invoked, one it ran, or a thread whose `tk-threads` brief says the user asked to merge) reaches it and the user explicitly asked to merge this work ("merge main into my branch" is `tk-merge-branches`); never on your own initiative or because repo rules allow it. If the repo forbids agents committing, don't merge; say so.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. If any review loop on this work (`tk-done`, a CI fix, a merge with the target) already left a blocker the user hasn't decided on, don't start a new loop: stop and ask, as `tk-done`'s review loop says. If there are changes not yet shipped: run `tk-done` on them unless it already ran to its report on this exact change set with no blocker or blocked step (it hands back here instead of delivering); if it leaves a blocker or blocked step, stop and report. Then `tk-ship-no-merge` (naming, no attribution, commit, push, PR, CI). With nothing unshipped, go to step 2.
2. **Merge only** when CI is green, the full test suite (if the repo has one) passed on this head in CI or locally (run it locally if neither did; failures this change didn't cause don't count), `tk-done` left no blocked step, no blocker is open (from `tk-done` or any later review), no question is open, you're confident nothing regressed, and every condition the user gave holds ("if CI passes", "if confident"). Otherwise stop and say what blocks it. Worth-doing findings left by a review loop (`tk-done` or a CI fix) don't block the merge, nor does a blocker the user accepted as `tk-done`'s review loop requires; list both in the report. If the user made another PR a prerequisite, wait for it to merge, update this branch, re-test, review the update as `tk-done`'s review loop says, then merge.
3. Use the repo's usual merge method (squash, merge commit or rebase, as recent merges show). Merge only the head CI passed on (`gh pr merge --match-head-commit <sha>` / `glab mr merge --sha <sha>`). Never bypass branch protection or required reviews (no `--admin`).
4. **After merging**, once the host shows the PR/MR as merged, in this order, never with a bare `--force`:
   1. report the merge commit, the full suite result (CI, local or no suite), any failure this change didn't cause, any screenshots retaken after a CI fix, and the worth-doing findings and accepted blockers step 2 lists;
   2. for feature work with a ticket, move the ticket to Done (`tk-implement`, **Ticket status**);
   3. delete the remote branch only if it still points at the merged head (`git push --force-with-lease=<branch>:<sha> origin --delete <branch>`), unless the merge already deleted it;
   4. if a local target branch exists, fast-forward it: `git fetch origin refs/heads/<target>:refs/heads/<target>` when it isn't checked out anywhere; else `git fetch origin refs/heads/<target>:refs/remotes/origin/<target>`, then, only if the checkout that has it is clean, `git merge --ff-only refs/remotes/origin/<target>` in that checkout; otherwise skip and say so;
   5. from the main checkout (not from inside the worktree), remove the worktree, then the local branch (switch off it first if it's checked out there). If the worktree has uncommitted or untracked files, stop and list them. After a squash or rebase merge `git branch -d` refuses; use `-D` only when the local tip is the merged head;
   6. settle the thread if the tool supports it.
