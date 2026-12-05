---
name: tk-threads
description: "Split work across agent threads (T3 Code) and coordinate them: start threads with self-contained briefs, relay findings between threads, run a test/fix loop until clean, broadcast rule changes. Use for 'new thread', 'another thread', 'tell the other thread', or parallel work in worktrees."
---

**Start.** One thread per independent piece of work, each in its own worktree when they could touch the same files. Base: the branch the user names, else the latest default branch. Model: the user's choice; if another fits better, ask first. The brief is all the thread knows:

- goal and acceptance criteria; context and decisions made; ticket, spec and design links
- branch name and base; whether it may commit, push or merge (repo rules plus what the user said)
- constraints: test without modifying shared data; run `tk-done` before handing over; no AI/tool attribution anywhere (commits, PRs, comments, messages)

Reply with each thread's link.

**Relay.** Forward findings verbatim with the exact ask: fix all, fix blockers only, or retest the fixed items only.

**Test/fix loop.** A tester thread tests in the app and reports; the builder fixes; the tester retests only what was fixed and what it could affect. Repeat until the tester finds nothing caused by this change.

**Broadcast.** When agent rules change, tell every running thread in the project to re-read them and continue.

**Settle** a thread once its work is merged or dropped and its branch and worktree are cleaned up.
