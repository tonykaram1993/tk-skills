---
name: tk-git-cleanup
description: "Find local git branches that are no longer needed (merged, or left behind by a closed thread) and delete them on approval. Use for 'which branches are merged', 'clean up branches', 'leftover branches'."
disable-model-invocation: true
---

Repo rules win.

**Scope:** the current repo. When the user says "everywhere", every T3 project that is a git repo (once per repo, following that repo's rules), in one report with a table per repo.

An *item* is a local branch. Worktrees are never removed here: T3 removes its own. *Long-lived* branches are the default and release branches, `develop` and the like, and any branch another PR/MR targets or targeted.

1. **Collect.** `git fetch --all --prune`, then the repo's PRs/MRs in every state (`gh`/`glab`, all pages), `git worktree list --porcelain` (which branches are checked out, and where) and the local branches. If the fetch or the PR/MR list fails, say so and only report, deleting nothing. A repo with no remote has no PRs/MRs. For each item, find:
   - **Merge state**, against the remote's version of the long-lived branches (the local one if there's no remote):
     - **New:** no merged PR/MR of its own (same source branch and repo) whose head is or contains its tip, and its tip is on the first-parent line (`git rev-list --first-parent`) of any long-lived branch (a fresh thread branch, or a fast-forward that can't be told apart). Not merged.
     - **Merged:** it has a *merged* PR/MR of its own whose head commit is the local tip or contains it, or it isn't new and its tip is an ancestor of the default or a release branch (it came in through a merge commit). A closed-unmerged PR, a gone upstream or `git cherry` are clues, not proof.
     - **Unmerged:** everything else.
   - **Local-only commits**, unless merged: commits on no branch of a remote just fetched and no long-lived local branch (`git rev-list <tip> --not --remotes=<remote> <long-lived>…`, one `--remotes` per remote).
   - **Last activity:** the newer of the tip's commit date and the branch's last reflog entry.
   - **Thread** (step 2).
2. **Match threads.** In T3, `t3_thread_read` gives a thread's `worktreePath` and current `branch` (use `limit: 1`, `runLimit: 1` and a small `maxCharsPerItem`). A thread matches an item by either one, or by T3's original ID: T3 starts a thread on branch `t3/<id>` in folder `t3-<id>-…`, so a branch whose reflog (`git log -g --format=%gs <branch> --`) says it was renamed from `t3/<id>` belongs to the thread with that folder, even after the thread moved to another branch.
   - **Open:** any matching thread is unsettled (and not archived), snoozed, pinned or *active* (status `preparing`, `queued`, `starting`, `running` or `waiting`). Find these first and read each: `t3_thread_list` with `allProjects` and `includeSubagents`, once with `settled: false`, once with `snoozed: true`, once with the active `statuses`; then page through the settled threads of each project in scope, without subagents, for rows with `pinned: true`. A page holds at most 100 rows, whatever the `limit`: follow `nextCursor`.
   - **Closed:** no matching thread is open, and at least one is settled or archived. Look for it only for unmerged or new items with activity in the last 14 days or local-only commits; it changes nothing for the rest. `t3_thread_search` with the repo's `projectId` and the branch name, then read the hits to confirm the match; a similar title isn't one.
   - **None:** no match found. T3's tools don't list archived threads, so their items usually land here. Also use this when threads can't be read, and say so.
3. **Group** each item by the first rule that fits:
   1. **Keep:** long-lived branches, a branch checked out in any worktree (the main checkout included), an open PR/MR, an active thread.
   2. **Keep:** an open thread, unless the item is merged.
   3. **Safe:** no local-only commits, and one of: merged; thread closed; no thread and no activity for 14 days.
   4. **Your call:** its thread is closed, but commits would be lost.
   5. **Keep:** everything else.
4. **Report** and stop for approval, even when the user asked for cleanup. Number the **safe** and **your call** rows across groups and repos: branch | why, in plain words | last activity. Say when a safe item's thread is still open. For each **your call** row, also list its local-only commits, and warn that they may not be restorable for long (step 6). For **keep**, list the items per reason, or just the count when a reason has more than 10, but always name those with local-only commits, and those kept only because a worktree has them checked out, with its folder and what frees the branch for a later run: in T3's worktrees folder (`~/.t3/worktrees/`), T3 removes a finished thread's worktree by its own settings; elsewhere, the user can run `git worktree remove <folder>`, or `git worktree prune` if the folder is already gone.
5. **Delete** what the user approves. A general "ok" or "go ahead" covers the safe group only; a **your call** item goes only when the user names it (its number counts) after seeing what it loses. Never delete a **keep** item; if the user names one, say why it's kept. Fetch and list the PRs/MRs again once, then from the main checkout, one item at a time:
   1. Recheck everything that decided its group, its thread included. Skip it if anything changed since the report, such as a new commit or a worktree that now has it checked out.
   2. Note the tip.
   3. `git branch -d`; when it refuses because the branch isn't merged, `-D`, as the recheck already covers it.

   Delete remote branches only if asked, and only merged ones still at the merged head (`git push --force-with-lease=<branch>:<sha> <remote> --delete <branch>`).
6. **Finish** with what was deleted, what was skipped and why, and the command to restore each one (`git branch <name> <sha>`). Commits on no other branch, local or remote, are restorable only until git's next automatic clean-up, which can be any time once they're over two weeks old.

## Clean up after a thread

`tk-ship-merge` and `tk-drop` run this in the thread that is ending, for that thread's own items only, without step 4's report and approval. An item is the thread's only when T3 made it for this thread or the thread's own record (the commands it ran) shows it made it:

- **its branches:** its starter branch (the `t3/<id>` of its own worktree's folder, or renamed from it, step 2), only when that worktree is its own as defined below or its record shows the rename, branches its record shows it created (`git switch -c`, `git branch`, `git worktree add -b`), and the branch of the PR/MR the caller just merged. A branch it only checked out (`git switch <existing>`, `gh pr checkout`) isn't one;
- **its remote branches:** those its record shows it pushed, whose tip its own local branch still has;
- **its temporary worktrees:** those its record shows it made, or inside its own session's scratch folder (`/private/tmp/claude-<uid>/<folder>/<this session>/scratchpad/`, which `git worktree list` may show under `/tmp/…`), that are no thread's `worktreePath`. Any other temporary worktree, under `/tmp` or elsewhere, counts only when its record shows it made it. The worktree only: its branch goes only if it is one of the thread's branches;
- **servers it started:** stop them first.

**Its own worktree** is its `worktreePath`, when T3 made it (a folder in T3's worktrees folder, `~/.t3/worktrees/<project>/`) and no other thread has that `worktreePath`; never the main checkout. Here and in step 2 below, its own sub-agents and side chats, which share its worktree and branch, never count as other threads. Never remove it: T3 does, by its own settings, once the thread is done.

Never anything else, however left behind it looks; when the record is gone (the context was cut), keep what it can't show, and name it in the caller's report.

1. Collect, for these items only:
   - as step 1 does, the branches' merge state and local-only commits, and any open PR/MR from this repo whose head is one of these branches. Here, the thread's own remote branches don't count as a copy of a commit, as the caller may delete them. A branch whose tip the merged PR/MR's head contains counts as merged, like that PR/MR's own branch;
   - **unsaved files**, in its own and its temporary worktrees: uncommitted and untracked files (`git status --porcelain --untracked-files=all`), except links to dependency, build or cache folders (a `node_modules` link into another checkout shows as `?? node_modules`), and edits hidden by `skip-worktree` or `assume-unchanged` (files flagged in `git ls-files -v` that exist on disk and differ from the index). T3 keeps a worktree with any of these, hidden edits included;
   - **ignored files**, in its temporary worktrees and in its `worktreePath` whenever that is in T3's worktrees folder, its own or shared (`git status --porcelain --ignored=matching`), except dependencies, build output, caches, and files identical to the main checkout's copy. Git shows an ignored folder as one line (`!! private/`): unless it's one of those exceptions, list what's inside (`git ls-files --others --ignored --exclude-standard -- <folder>`). Git and T3 delete these with the worktree, without warning.

   If threads can't be read, treat its own worktree as shared: leave it and the branch it has checked out as they are, and say so.
2. Keep, and say why, an item that is long-lived, locked, matched by another open thread (step 2 above), or checked out in a worktree that is neither its own nor one of these items. A thread's branch checked out in the main checkout: switch the main checkout to the default branch first, only when `git status --porcelain` there is empty; otherwise keep the branch and list the changes, touching none.
3. Remove what has nothing to lose, from the main checkout, rechecking each first as step 5.1 does:
   1. a temporary worktree with no unsaved or ignored files and, when it's on no branch, no local-only commits: `git worktree remove`. `--force` only when git refused because the worktree "contains modified or untracked files" and `git status --porcelain --untracked-files=all` run just before shows nothing but the links step 1 doesn't count (check each with `test -L`), or when the user named it after seeing the files it loses. Never `--force` past any other refusal, such as a worktree with submodules: skip it and say why;
   2. a branch with no local-only commits and no open PR/MR, as step 5.3 does. Git won't delete a branch a worktree has checked out, so when its own worktree has it, first put that worktree on the latest default branch without a branch: `git -C <worktree> switch --no-overwrite-ignore --detach <remote>/<default>` (the local default branch if there's no remote; without the flag git overwrites an ignored file the default branch tracks), only when it has no unsaved files. If git refuses, keep the branch and say why. Detach there, never at the branch's own tip: T3 keeps a worktree whose commit is on no branch.
4. Anything else is left to the caller, which says what happens: commits, unsaved or ignored files that would be lost, an open PR/MR, remote branches.
5. Only when the caller settles the thread, as the last thing before it: in its own worktree, remove the untracked links step 1 doesn't count (check each with `test -L`, then `rm <link>`, no trailing slash), as T3 keeps a worktree that has them.
6. In the caller's report: what was removed, what was kept and why, and the restore commands (step 6 above). Say that T3 removes the thread's own worktree by its settings, or, when it still has unsaved files, that T3 keeps it.
