# tk-skills

Personal agent skills, shared by Claude Code and Codex.

Each skill lives in `skills/<name>/SKILL.md` (standard Agent Skills format: YAML frontmatter with `name` and `description`, then Markdown instructions). Both tools read the same file.

## Install

```sh
./install.sh
```

This symlinks every skill into:

- `~/.claude/skills/<name>` (Claude Code)
- `~/.agents/skills/<name>` (Codex)

Because they are symlinks, edits in this repo take effect immediately. Run it from the main checkout (it refuses a linked worktree, whose links would break when the worktree is removed), and re-run it after a skill is added, renamed or removed: it links new skills, repoints links from other checkouts of this repo, removes broken links to skills that no longer exist, and leaves anything else alone.

## Skills

Every skill is user-invoked only: agents never start one on their own (`disable-model-invocation: true` in `SKILL.md` for Claude Code, `policy.allow_implicit_invocation: false` in `agents/openai.yaml` for Codex). Run one with `/tk-<name>` in Claude Code or `$tk-<name>` in Codex. A skill you invoke may still run another as one of its steps, by reading that skill's `SKILL.md`. Review loops (`tk-done`, CI fixes in `tk-ship-no-merge`) follow the rules in `tk-done`: from round 2 only blockers are fixed, the limit is 6 rounds unless you set another, a fix that causes a blocker or doesn't clear its own is undone or replaced by a simpler rule instead of patched, and a blocker still left stops delivery until you decide. Between rounds only the relevant tests run; the full suite runs once at the end, in CI when it covers the PR, otherwise locally.

Each skill defers to the repo's own AGENTS.md / CLAUDE.md where they disagree, with three exceptions that always hold: no AI/tool attribution, no merging without the user's explicit ask, and work that changes code always finishes through `tk-done`, then `tk-ship-no-merge` or `tk-ship-merge` (repo rules change how their steps run, never whether they run). The no-attribution paragraph is repeated word for word in `tk-resolve-conflicts`, `tk-message`, `tk-review` and `tk-ship-no-merge`; change all copies together.

| Skill | What it does |
| --- | --- |
| [`tk-spec-analysis`](skills/tk-spec-analysis/SKILL.md) | Specs + designs, compared with the current app by parallel sub-agents → questions for the PO, designer and back end, with suggested answers → follow-ups until nothing is open. |
| [`tk-spec-tests`](skills/tk-spec-tests/SKILL.md) | Spec + designs + tasks → manual test checklist covering everything they ask for, with conflicts and cases that look unbuilt flagged → runs them all in the app on request, marking pass/fail. |
| [`tk-implement`](skills/tk-implement/SKILL.md) | Ticket/spec → prototype rounds when asked, or straight away for UI with no agreed design ("skip" goes straight to questions), until one is approved → numbered decision rounds with recommendations → confirmed plan. Moves the ticket to Dev on "go", Waiting MR when the PR opens and Done when it merges; stops if it's already past Dev. |
| [`tk-implement-auto`](skills/tk-implement-auto/SKILL.md) | `tk-implement` while you're away: takes the recommended answers (and the recommended prototype for UI with no agreed design), builds, tests, opens the PR (draft if something is blocked) and lists every decision it made for you; moves the ticket to Dev and Waiting MR; never merges. |
| [`tk-prototype`](skills/tk-prototype/SKILL.md) | UI idea → 5 clickable prototypes (3 asked, 2 suggested), each opening in the state you'd first see, with what each really does → changes on feedback until one is approved as the design. |
| [`tk-done`](skills/tk-done/SKILL.md) | Finish gate: checks with the relevant tests, real testing, cold review loop, full suite once (CI or local), media last, short report. |
| [`tk-ship-no-merge`](skills/tk-ship-no-merge/SKILL.md) | Branch, commit, push, PR, green CI; never merges. Commit message + PR text when the repo forbids agent commits. |
| [`tk-ship-merge`](skills/tk-ship-merge/SKILL.md) | Only on the user's explicit ask: ship, then merge and clean up what the thread made (its branches, including T3's starter branch, and any temporary worktrees) and settle it; T3 removes the thread's own worktree. |
| [`tk-catchup`](skills/tk-catchup/SKILL.md) | Back on an old thread: why and when it was opened, what was decided, where it left off, whether it's still needed or already done elsewhere; merges the latest base in (pushes only a clean merge) and says what that changed. |
| [`tk-drop`](skills/tk-drop/SKILL.md) | End a thread without a merge: save a note of what it learned in project memory, remove its branches and any temporary worktrees it made (asking before anything would be lost), settle it; T3 removes the thread's own worktree. |
| [`tk-review`](skills/tk-review/SKILL.md) | Two-model review of a PR/MR or branch; blockers and worthwhile calls only; posts comment and label; re-review mode. |
| [`tk-bug`](skills/tk-bug/SKILL.md) | Reproduce, prove the root cause across layers, explain plainly, fix on approval with a regression test; a fix that is really a redesign goes through `tk-implement`. |
| [`tk-message`](skills/tk-message/SKILL.md) | Copy-ready text: PR description, commit message, PO reply, team handoff, fix list, QA steps, agent handoff. |
| [`tk-resolve-conflicts`](skills/tk-resolve-conflicts/SKILL.md) | Merge/rebase/combine branches, resolving conflicts by intent; table of every resolution. |
| [`tk-codebase-ideas`](skills/tk-codebase-ideas/SKILL.md) | Ranked, numbered ideas/risks list; deep dive on a point; spawn a point into a new thread. |
| [`tk-agents-md`](skills/tk-agents-md/SKILL.md) | Learn rules from a thread, add a rule, slim AGENTS.md without losing rules, or port it to another repo. |
| [`tk-spec-planning`](skills/tk-spec-planning/SKILL.md) | Epic → FE/BE task tree with story points and totals; estimate sums. |
| [`tk-my-tasks`](skills/tk-my-tasks/SKILL.md) | My assigned tasks by status with story-point totals, and whether each unstarted task is blocked or ready. |
| [`tk-vulnerabilities`](skills/tk-vulnerabilities/SKILL.md) | Upgrade all dependencies, research breaking changes, test, report vulnerabilities fixed by severity; audit-only report on request. |
| [`tk-git-cleanup`](skills/tk-git-cleanup/SKILL.md) | Find branches that are merged or left behind by closed threads, in this repo or everywhere; delete on approval, never live work. Also the end-of-thread cleanup `tk-ship-merge` and `tk-drop` use. |
| [`tk-threads`](skills/tk-threads/SKILL.md) | Start T3 threads with self-contained briefs, relay findings, test/fix loop, broadcast rule changes. |
| [`tk-demo`](skills/tk-demo/SKILL.md) | Before/after screenshots and video of every affected UI state, compared with the design. |
| [`tk-question`](skills/tk-question/SKILL.md) | Answer how/why/when questions from code, git history, tickets and specs; concise answer plus evidence. |
| [`tk-tests`](skills/tk-tests/SKILL.md) | Characterisation tests for a folder, bug log, fix safe bugs, report the rest. |
