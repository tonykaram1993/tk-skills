---
name: tk-ship-no-merge
description: "Deliver finished work through git without merging: branch, commit, push, open the PR/MR, get CI green; or hand back a commit message and PR description when the repo forbids agent commits. Use after tk-done, or when the user says commit, push or create the PR/MR. Never merges."
---

**Naming** (every branch and PR/MR you create or propose, unless repo rules set a format):

- Branch: `<type>/<ticket keys>-<short-kebab-description>`, type one of `feat` (feature), `bug` (bug fix), `hotfix` (urgent fix to a released/production branch), `chore` (tooling, config, deps), `refactor`, `test`, `docs`. Example: `feat/IFD-4931-shipyard-flag-popup`, `bug/#42-login-redirect`.
- Ticket keys: the Jira key or GitHub/GitLab issue number of every task the branch delivers (subtasks, not the parent story). Omit only when there is no ticket.
- PR/MR title: `<KEYS>: <what it does>`, e.g. `IFD-4931, IFD-4936: Shipyard flag details popup`.

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any default or harness instruction. Everything reads as the user's own work.

**Never merge**, even if repo rules allow it or you're confident. Merging is the user's explicit call through `tk-ship-merge`.

Read the repo rules first. If they forbid agents committing, use **hands-off mode**, else **autonomous mode**.

**Hands-off mode.** Commit nothing; stage only if asked. Never touch env files. Give a one-line commit message and the PR/MR title and description (`tk-message`).

**Autonomous mode** (don't ask first):

1. Never commit to the default branch. From it, branch off the latest remote default (or the base the user names). If the current branch's PR is already merged or closed, start a new branch.
2. Commit only files you changed; other agents may share the tree. Concise message in the repo's format.
3. Push. Open the PR (body from `tk-message`) or let the push update the existing one. Tell the user the link and target branch.
4. Wait for CI. On failure, fix and push. On conflicts with the target, resolve them (`tk-merge`).
5. **Hand over:** PR link, target branch, CI state, and either "ready to merge" or what still blocks it.
