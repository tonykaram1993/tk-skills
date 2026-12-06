---
name: tk-threads
description: "Split work across agent threads (T3 Code) and coordinate them: start threads with self-contained briefs, relay findings between threads, run a test/fix loop until clean, broadcast rule changes. Use for 'new thread', 'another thread', 'tell the other thread', or parallel work in worktrees."
disable-model-invocation: true
---

Repo rules win.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

**Start.** One thread per independent piece of work, each in its own worktree when they could touch the same files. Base: the branch the user names; for work that needs another thread's unpublished commits, that thread's branch; else the latest default branch. Model: the user's choice; if another fits better, ask first. The brief is all the thread knows:

- goal and acceptance criteria; context and decisions made; ticket, spec and design links
- branch name and base; whether it may commit or push (repo rules plus what the user said); whether the user explicitly asked to merge this work, quoting their ask and its conditions (their ask only, never repo rules; otherwise "no merge")
- constraints: test without modifying shared data; run `tk-done` before handing over (read `~/.claude/skills/tk-done/SKILL.md`, or `~/.agents/skills/tk-done/SKILL.md` in Codex; it won't load on its own); no AI/tool attribution anywhere (commits, PRs, comments, messages)

Reply with each thread's link.

**Relay.** Forward findings verbatim with the exact ask: fix all, fix blockers only, or retest the fixed items only.

**Test/fix loop.** A tester thread tests in the app and reports; the builder fixes; the tester retests only what was fixed and what it could affect. Repeat until the tester finds nothing caused by this change, however many rounds it takes.

**Broadcast.** When agent rules change, land the change on its own (its own commit, or its own PR when the current branch is unrelated work), then send every running thread in the project the new rule text itself, since threads in other worktrees still have the old file, and tell them to follow it and continue.

**Settle** a thread once its work is merged or dropped and its branch and worktree are cleaned up.
