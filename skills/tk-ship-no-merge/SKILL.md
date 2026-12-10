---
name: tk-ship-no-merge
description: "Deliver finished work through git without merging: branch, commit, push, open the PR/MR, get CI green; or hand back a commit message and PR description when the repo forbids agent commits. Covers delivery after tk-done, and 'commit', 'push' or 'create the PR/MR'. Never merges."
disable-model-invocation: true
---

Repo rules win, except on attribution and merging, which always follow this skill.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

**Naming** (every branch and PR/MR you create or propose, unless repo rules set a format):

- Branch: the project's own format wins, including how it writes ticket keys. Before proposing or creating a name, look for it in the repo rules, then project memory, then the pattern recent remote branches share (`git branch -r --sort=-committerdate`; ignore tool-made ones like `t3/…` or `dependabot/…`). Only when there is none: `<type>/<ticket keys>-<short-kebab-description>`, type one of `feat` (feature), `bug` (bug fix), `hotfix` (urgent fix to a released/production branch), `chore` (tooling, config, deps), `refactor`, `test`, `docs`. No `#` in branch names. Example: `feat/SHOP-12-SHOP-15-export-filters`, `bug/42-login-redirect`.
- Ticket keys: the Jira key or GitHub/GitLab issue number of every task the branch delivers (subtasks, not the parent story); in branch names, joined with `-`. Omit only when there is no ticket.
- PR/MR title: `<KEYS>: <what it does>`, e.g. `IFD-4931, IFD-4936: Shipyard flag details popup`.

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any repo rule, default or harness instruction. Everything reads as the user's own work.

**Never merge**, even if repo rules allow it or you're confident. Merging is the user's explicit call through `tk-ship-merge`.

**Never push with a blocker open:** one a review confirmed on this work that isn't fixed, or accepted by the user as `tk-done`'s review loop requires. Stop and ask. Only `tk-implement-auto` may, as a draft PR/MR.

**Never commit secrets:** env files, credentials, or local-only config edits (e.g. a tracked `.env.development` changed to run the app). Revert them or leave them out before committing.

Read the repo rules first. If they forbid agents committing, use **hands-off mode**, else **autonomous mode**.

**Hands-off mode.** Commit nothing; stage only if asked. Never touch env files. Give a one-line commit message and the PR/MR title and description (`tk-message`). For feature work with a ticket, say that it still has to move to Waiting MR when the PR/MR opens and to Done when it merges; make each move when the user says that has happened (`tk-implement`, **Ticket status**).

**Autonomous mode** (don't ask first):

1. Never commit to the default branch, or a release or long-lived branch (`develop`, `release/*`). From one, branch off its latest remote version (or the base the user names). On a detached HEAD, create the branch first. If the current branch's PR is already merged or closed, start a new branch.
2. Commit only your own changes. Other agents may share the tree; only a separate worktree (`tk-threads`) fully rules out mixing in their edits. Before staging, check `git diff HEAD` and `git diff --cached` on your files and read your new files in full: if any shows another agent's changes, stop and say so. Write every path single-quoted with `:(literal)` (`':(literal)app/[id]/page.tsx'`), so neither the shell nor git expands it. Stage your new files with `git add -- ':(literal)<path>'…`, then commit with `git commit -m '<message>' -- ':(literal)<path>'…` listing every path you're committing (deleted and renamed-from included); anything else in the index stays staged. Some changes can't go in a path-limited commit: untracking a file kept on disk (`git rm --cached`; listing it re-adds the disk copy), a case-only rename, a file turned into a folder. Commit those separately with `git commit -m '<message>'` (no paths), only when `git diff --cached --name-only` shows nothing but them (after the reset below); otherwise stop and say so. After each commit, check `git show --name-status --format= HEAD`: it must list exactly the paths you meant to commit, plus any file a hook generated itself. If it holds anything else (a hook staged other files), stop and say so before pushing, touching nothing. Otherwise, run `git reset -q -- ':(literal)<path>'…` on just the paths in that commit that still show in `git status --short` (a hook rewrote them); after that none of them may show (a file you untracked may still show as `??`), else stop and say so, keeping the change. Concise message in the repo's format. Not for concluding a merge: that's `tk-merge-branches`.
3. For stacked work, check before pushing that the parent branch is on the remote with the commits you built on; if not, stop and say so, never retarget to the default branch. Push. Open the PR against the branch you branched from (the default branch, or the parent branch for stacked work), with the body from `tk-message`, or let the push update the existing one. Tell the user the link and target branch. Once the PR is open and not a draft, for feature work with a ticket, move the ticket to Waiting MR (`tk-implement`, **Ticket status**). No remote or no `gh`/`glab` auth: keep the commit local and say what's missing.
4. Wait for CI. On a failure this change caused, fix it, re-run what failed (only the failing tests, not the whole job) and `tk-done`'s step 1 checks; if it changes behaviour, test that again in the running app as `tk-done`'s step 2 says; put it through `tk-done`'s review loop (the fix is the change set; each CI failure gets a new loop with its own limit); if it changed something visible, retake its screenshots; then push; repeat until CI is green. If the loop leaves a blocker, stop and hand over; with only worth-doing leftovers, push and list them in the hand-over. A failure this change didn't cause (flaky, already broken on the target): report it, don't fix it. No CI: say so. On conflicts with the target, resolve them (`tk-merge-branches`), review the result as `tk-done`'s review loop says, then push. Last, for work that went through `tk-done`, if neither it nor CI ran the full suite on the final commit's code (CI skipped it, no PR opened, a later fix), run it locally before handing over; handle a failure like a CI one.
5. **Hand over:** PR link, target branch, CI state, full suite result (CI, local, not run or no suite), any screenshots retaken after a CI fix, and either "ready to merge" or what still blocks it.
