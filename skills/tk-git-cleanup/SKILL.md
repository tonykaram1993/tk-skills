---
name: tk-git-cleanup
description: "Find local git branches and worktrees that are no longer needed (merged, or left behind by a closed thread) and delete them on approval. Use for 'which branches are merged', 'clean up branches/worktrees', 'leftover worktrees'."
disable-model-invocation: true
---

Repo rules win.

**Scope:** the current repo. When the user says "everywhere", every T3 project that is a git repo (once per repo, following that repo's rules), in one report with a table per repo.

An *item* is a local branch with its worktree if it has one (all of them, if several share it), or a worktree on no branch, judged by the commit it's on. *Long-lived* branches are the default and release branches, `develop` and the like, and any branch another PR/MR targets or targeted.

1. **Collect.** `git fetch --all --prune`, then the repo's PRs/MRs in every state (`gh`/`glab`, all pages), `git worktree list --porcelain` and the local branches. If the fetch or the PR/MR list fails, say so and only report, deleting nothing. A repo with no remote has no PRs/MRs. For each item, find:
   - **Merge state**, against the remote's version of the long-lived branches (the local one if there's no remote):
     - **New:** no merged PR/MR of its own (same source branch and repo) whose head is or contains its tip, and its tip is on the first-parent line (`git rev-list --first-parent`) of any long-lived branch (a fresh thread branch, or a fast-forward that can't be told apart). Not merged.
     - **Merged:** it has a *merged* PR/MR of its own whose head commit is the local tip or contains it, or it isn't new and its tip is an ancestor of the default or a release branch (it came in through a merge commit). A closed-unmerged PR, a gone upstream or `git cherry` are clues, not proof.
     - **Unmerged:** everything else.
   - **Local-only commits**, unless merged: commits on no branch of a remote just fetched and no long-lived local branch (`git rev-list <tip> --not --remotes=<remote> <long-lived>…`, one `--remotes` per remote).
   - **Files that would be lost** with the worktree (none if its folder is already gone). Git deletes the last two kinds without warning:
     - uncommitted and untracked files (`git status --porcelain --untracked-files=all --ignored=matching`)
     - ignored files, except dependencies, build output, caches, and files identical to the main checkout's copy. Git shows an ignored folder as one line (`!! private/`): unless it's one of those exceptions, list what's inside (`git ls-files --others --ignored --exclude-standard -- <folder>`)
     - edits hidden by `skip-worktree` or `assume-unchanged`: files flagged in `git ls-files -v` that exist on disk and differ from the index
   - **Last activity:** the newest of the tip's commit date, the branch's last reflog entry and the worktree's last `HEAD` reflog entry.
   - **Thread** (step 2).
2. **Match threads.** In T3, `t3_thread_read` gives a thread's `worktreePath` and current `branch` (use `limit: 1`, `runLimit: 1` and a small `maxCharsPerItem`). A thread matches an item by either one, or by T3's original ID: T3 starts a thread on branch `t3/<id>` in folder `t3-<id>-…`, so a branch whose reflog (`git log -g --format=%gs <branch> --`) says it was renamed from `t3/<id>` belongs to the thread with that folder, even after the thread moved to another branch.
   - **Open:** any matching thread is unsettled (and not archived), snoozed, pinned or *active* (status `preparing`, `queued`, `starting`, `running` or `waiting`). Find these first and read each: `t3_thread_list` with `allProjects` and `includeSubagents`, once with `settled: false`, once with `snoozed: true`, once with the active `statuses`; then page through the settled threads of each project in scope, without subagents, for rows with `pinned: true`. A page holds at most 100 rows, whatever the `limit`: follow `nextCursor`.
   - **Closed:** no matching thread is open, and at least one is settled or archived. Look for it only for unmerged or new items with activity in the last 14 days, local-only commits or files that would be lost; it changes nothing for the rest. `t3_thread_search` with the repo's `projectId` and the branch name (for a worktree on no branch, the last one in its `HEAD` reflog), then read the hits to confirm the match; a similar title isn't one.
   - **None:** no match found. T3's tools don't list archived threads, so their items usually land here. Also use this when threads can't be read, and say so.
3. **Group** each item by the first rule that fits:
   1. **Keep:** long-lived branches, whatever the main checkout or this thread's worktree has checked out, a locked worktree, an open PR/MR (for a worktree on no branch, one whose head is its commit), an active thread.
   2. **Keep:** an open thread, unless the item is merged and no files would be lost.
   3. **Safe:** nothing to lose (no local-only commits and no files that would be lost), and one of: merged; thread closed; no thread and no activity for 14 days.
   4. **Your call:** its thread is closed, or it's merged, but commits or files would be lost.
   5. **Keep:** everything else.
4. **Report** and stop for approval, even when the user asked for cleanup. Number the **safe** and **your call** rows across groups and repos: item (branch, worktree folder) | why, in plain words | last activity. Say when a safe item's thread is still open. For each **your call** row, also list its local-only commits and every file that would be lost, with what changed in it (never the values in env or credential files), and warn that its commits may not be restorable for long (step 6). For **keep**, list the items per reason, or just the count when a reason has more than 10, but always name those with local-only commits or files that would be lost.
5. **Delete** what the user approves. A general "ok" or "go ahead" covers the safe group only; a **your call** item goes only when the user names it (its number counts) after seeing what it loses. Never delete a **keep** item; if the user names one, say why it's kept. Fetch and list the PRs/MRs again once, then from the main checkout, one item at a time:
   1. Recheck everything that decided its group, its thread included. Skip it if anything changed since the report, such as a new commit or a file modified since.
   2. Note the tip, then `git worktree remove`; `--force` only for a **your call** item the user named, whose files they saw. If git still refuses, skip it and say why.
   3. `git branch -d`; when it refuses because the branch isn't merged, `-D`, as the recheck already covers it.

   Delete remote branches only if asked, and only merged ones still at the merged head (`git push --force-with-lease=<branch>:<sha> <remote> --delete <branch>`).
6. **Finish** with what was deleted, what was skipped and why, and the command to restore each one (`git branch <name> <sha>`; for a worktree on no branch, its commit). Commits on no other branch, local or remote, are restorable only until git's next automatic clean-up, which can be any time once they're over two weeks old; deleted files don't come back.
