---
name: tk-spec-planning
description: "Break an epic or user story into front-end and back-end tasks with story-point estimates, or total existing estimates. Use for poker planning prep, task creation, 'estimate this epic'. For the status of assigned tasks use tk-my-tasks."
disable-model-invocation: true
---

Repo rules win. Read-only on the tracker: never create or edit tickets unless asked. For the status of assigned tasks, use `tk-my-tasks` instead.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Read** the epic, every story, subtasks, comments and linked specs. Check the code for what already exists.
2. **Tasks:** per story, FE and BE tasks. Work on the same component or feature is one task. Don't over-split: a story usually has a few tasks per side. Each task gets a title and one line saying what it is.
3. **Estimate:** 1 point = 1 day for a developer using AI. Vary realistically; justify anything above 2 in a few words. Don't flatten everything to 1 either.
4. **Output** a tree, then a table (story | FE | BE | total, plus a grand total):
   ```
   KEY-1 Story title
     FE  Task title (1): what it is
     BE  Task title (2): what it is
   ```
   Questions that would change the scope go last, high-impact ones only.

**Existing tickets:** sum their estimates per story and side in the same table.

**Create tasks** (only when the user asks): show the tree first; on their go, create each task under its story with its title, one-line description and estimate, then list the new keys as `KEY-123 (title)`.
