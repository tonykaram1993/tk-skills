---
name: tk-git-cleanup
description: "Audit local git branches and worktrees against the remote and clean up the ones that are merged or gone. Use for 'which branches are merged', 'clean up branches/worktrees'."
---

1. `git fetch --prune`. For each local branch: merged into the default or a release branch? Upstream gone? Last commit date? Open PR? Catch squash merges through closed PRs (`gh`/`glab`) or `git cherry`.
2. `git worktree list`: branch, merged or not, uncommitted changes.
3. **Report** a table: branch/worktree | status | safe to delete. The current branch and anything with unpushed commits or uncommitted changes is never safe.
4. **Delete** only after the user approves, or when they asked for cleanup: `git worktree remove`, then `git branch -d` (`-D` only for confirmed squash merges). Delete remote branches only if asked.
