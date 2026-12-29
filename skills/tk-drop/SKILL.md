---
name: tk-drop
description: "End the current thread without a merge: save a short note of what it learned where later threads will find it, remove its branches without losing work, and settle it. Use for 'drop this', 'cleanup and settle' on unmerged work, 'we're not building this'."
disable-model-invocation: true
---

Repo rules win. Works on the thread it runs in only. Never merges.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Save the note first**, so it survives if a later step stops. Put it in project memory, the memory this agent loads in every thread of this repo, never a repo file (AGENTS.md, CLAUDE.md, docs): in Claude Code, a file in the memory folder whose `MEMORY.md` is already loaded in context (keyed to the main checkout, not the worktree), plus one line in that `MEMORY.md`, in its own format. If a note on the same idea exists, update it instead of adding another. With no such memory, say so and put the note in the report for the user to keep. Keep it short:
   - what was asked, in one line;
   - what was tried and found: facts tested and limits hit (browser, API, service, tool), each with how it was checked; mark what is only guessed;
   - the decision and why: dropped, put off, or not decided (silence is not a yes or a no), with the user's own reasons;
   - what a restart needs: the questions still open, the approaches ruled out and why, and where kept work lives (a branch or PR/MR kept in step 2), never a scratch path, which doesn't last;
   - the date and the thread's link.

   No secrets and no personal data from the user's accounts or files (names, amounts, message text): describe what was found instead ("one bill is in someone else's name"). The index line says "dropped" (or "not decided"), names the feature and its main finding, so a later thread planning the same thing sees it. If the thread's PR/MR is merged, nothing was dropped: say so, note only what the PR/MR doesn't show, marked as merged, then clean up as below.
2. **Clean up** as `tk-git-cleanup`'s **Clean up after a thread** says. If it leaves anything to the caller, show it all in one list:
   - each item that would lose commits or files: its local-only commits by subject, every file that would be lost with what changed in it (never the values in env or credential files);
   - unsaved and ignored files that section's step 1 finds in the thread's worktree, the same way: T3 keeps the worktree while it has unsaved files, and deletes ignored ones with it. Don't settle until the user OKs losing the ignored ones or has them copied elsewhere;
   - the thread's open PR/MR;
   - its own remote branches (as that section defines them) holding commits no long-lived branch has, with those commits by subject: deleting one loses them.

   Remove, close or delete only what the user names after seeing that list, rechecking each first (`tk-git-cleanup` step 5.1), and never the thread's own worktree itself, which T3 removes: unsaved files in the thread's own worktree by discarding just those files; a branch or temporary worktree as step 3 of **Clean up after a thread** does; `gh pr close` / `glab mr close`; a remote branch with `git push --force-with-lease=<branch>:<listed sha> <remote> --delete <branch>`. Then run that step 3 again for what only those files or an open PR/MR held back. Keep the rest, and add where it is kept to the note. Its own remote branches holding nothing beyond a long-lived branch go without asking, the same way. Remote branches the thread didn't push are never touched. Tickets: change nothing; say which one the thread worked on and its status.
3. **Settle** the thread as `tk-threads` says (in T3, `t3_thread_organize` with `settle`; it takes effect when the turn ends), once step 2 is done (step 5 of **Clean up after a thread** first).
4. **Report**, short: the note's path and index line, what was removed, what was kept and why, the restore commands, and any leftovers of other threads seen but not touched.
