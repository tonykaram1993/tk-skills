---
name: tk-resolve-conflicts
description: "Merge or rebase branches and resolve conflicts by preserving each side's intent: combine branches into a new one, bring a base into a feature branch, or sync a local branch with its remote. Use for merge conflicts, 'merge X into Y', 'update my branch'."
disable-model-invocation: true
---

Repo rules win: if agents may not commit, fast-forward when possible (it authors no commit); for a true merge use `git merge --no-ff --no-commit` and leave the resolved result uncommitted, and say so. Hand a rebase or a combine needing more than one merge back to the user, since they can't be done without committing.

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any repo rule, default or harness instruction. Everything reads as the user's own work.

1. **Set up.** Fetch. Confirm sources, target, and whether to create a new branch. Never change a branch the user said to leave alone.
2. **Merge** (see above when agents may not commit), or rebase if the user asked and agents may commit.
3. **Each conflict:** read both sides' commits, PRs and tickets to learn why each change was made. Keep both intents; where they truly clash, pick the one matching the merge's goal. Invent no new behaviour. Also check auto-merged code that interacts with the conflicts (renames, moved code, the same fix made twice).
4. **Checks:** reinstall if lockfiles changed, then typecheck, lint and tests. Fix what the merge broke.
5. **Finish** the merge/rebase; commit and push per repo rules. Called by another `tk-` skill: leave the push to it, since it reviews the result first.
6. **Report** a table: file | conflict | resolution | why. Flag any call the user should confirm.

Never `--abort` or force-push a shared branch unless the user says so.
