---
name: tk-ship-merge
description: "Ship and merge: everything tk-ship-no-merge does, then merge the PR/MR and clean up. Only when the user explicitly asks to merge."
disable-model-invocation: true
---

Merging is the user's call. Run this only when the user explicitly asked to merge (invoked this skill or said "merge"), never on your own initiative or because repo rules allow it. If the repo forbids agents committing, don't merge; say so.

1. Run `tk-ship-no-merge` (naming, no attribution, commit, push, PR, CI).
2. **Merge only** when CI is green, no question is open, you're confident nothing regressed, and every condition the user gave holds ("if CI passes", "if confident"). Otherwise stop and say what blocks it. If the user made another PR a prerequisite, wait for it to merge, update this branch, re-test, then merge.
3. Use the repo's usual merge method (squash, merge commit or rebase, as recent merges show).
4. **After merging:** delete the remote and local branch and its worktree, update the local target branch, settle the thread if the tool supports it, and report the merge commit.
