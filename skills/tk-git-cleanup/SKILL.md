---
name: tk-git-cleanup
description: "Audit local git branches and worktrees against the remote and clean up the ones that are merged. Use for 'which branches are merged', 'clean up branches/worktrees'."
disable-model-invocation: true
---

Repo rules win.

1. `git fetch --prune`. Classify each local branch against the default and release branches:
   - **New:** no merged PR/MR of its own (same source branch and repo) whose head is or contains its tip, and its tip is on the first-parent line (`git rev-list --first-parent`) of any default, release or long-lived branch (a fresh thread branch, or a fast-forward that can't be told apart). Not merged.
   - **Merged:** it has a *merged* PR/MR of its own (`gh`/`glab`; same source branch and repo) whose head commit is the local tip or contains it, or it isn't new and its tip is an ancestor of the default or a release branch (it came in through a merge commit). A closed-unmerged PR, a gone upstream or `git cherry` are clues, not proof.
   - **Unmerged:** everything else. Also note upstream gone, last commit date, open PR.
2. `git worktree list`: branch, its class, uncommitted or untracked changes, and whether a running agent thread uses it (in T3, check the worktree's thread).
3. **Report** a table: branch/worktree | status | safe to delete. Only merged is safe. Never safe: the current branch, default/release/long-lived branches, new branches, worktrees a running thread uses, and anything with unpushed commits or uncommitted/untracked changes.
4. **Delete** only rows marked safe, after the user approves the table (show it first even when they asked for cleanup). Right before each deletion, recheck the row (tip, worktree status, thread use) and skip it if anything changed. `git worktree remove` (never `--force`), then `git branch -d` (`-D` only for branches merged through a merged PR/MR as defined above). Delete remote branches only if asked.
