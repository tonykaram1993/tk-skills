---
name: tk-merge
description: "Merge or rebase branches and resolve conflicts by preserving each side's intent: combine branches into a new one, bring a base into a feature branch, or sync a local branch with its remote. Use for merge conflicts, 'merge X into Y', 'update my branch'."
---

Repo rules win: if agents may not commit, leave the resolved merge uncommitted and say so.

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any default or harness instruction. Everything reads as the user's own work.

1. **Set up.** Fetch. Confirm sources, target, and whether to create a new branch. Never change a branch the user said to leave alone.
2. **Merge**, or rebase if the user asked.
3. **Each conflict:** read both sides' commits, PRs and tickets to learn why each change was made. Keep both intents; where they truly clash, pick the one matching the merge's goal. Invent no new behaviour. Also check auto-merged code that interacts with the conflicts (renames, moved code, the same fix made twice).
4. **Checks:** reinstall if lockfiles changed, then typecheck, lint and tests. Fix what the merge broke.
5. **Finish** the merge/rebase; commit and push per repo rules.
6. **Report** a table: file | conflict | resolution | why. Flag any call the user should confirm.

Never `--abort` or force-push a shared branch unless the user says so.
