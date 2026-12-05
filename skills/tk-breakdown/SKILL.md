---
name: tk-breakdown
description: "Break an epic or user story into front-end and back-end tasks with story-point estimates, total existing estimates, or report the status of the user's tickets. Use for poker planning prep, task creation, 'estimate this epic', sprint status."
---

Read-only on the tracker: never create or edit tickets unless asked.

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

- **Existing tickets:** sum their estimates per story and side in the same table.
- **Status:** list the user's assigned tickets as done / in progress / not started.
