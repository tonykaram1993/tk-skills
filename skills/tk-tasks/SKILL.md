---
name: tk-tasks
description: "Report the status of the user's assigned tasks in an epic, sprint, board or overall: done, in progress, not started, story-point totals, and whether each unstarted task is blocked or ready. Use for 'which of my tasks are done', 'sprint status', 'what can I start next'."
---

Read-only on the tracker: never change a ticket.

1. **Scope:** the epic, sprint or board the user links; if none, all their open tasks. Open pages in the browser and ask the user to log in if needed.
2. **Assignee:** the logged-in tracker user (`assignee = currentUser()` in Jira, `@me` on GitHub), or the person the user names.
3. **Status:** Not started = To Do / Backlog / Open; Done = Done / Closed / Resolved; In progress = everything else. Keep each task's real status visible.
4. **Readiness** of each not-started task, stating the source used:
   1. tracker links ("is blocked by", "depends on")
   2. for a front-end task, the back-end task in the same story that provides what it needs (endpoint, field, flag), checked against the swagger or back-end code; mark this as *inferred*
   3. a blocker that is done means ready

   Result: `Blocked by KEY-123 (title), <status>` or `Ready to develop`.
5. **Output:** one table per group (Done, In progress, Not started):

   | Task | Story | Status | SP | Blocked by / Ready |
   |---|---|---|---|---|

   Under each table: task count and story-point total. Then the grand total, tasks without an estimate (they skew the totals), and unassigned ready tasks in the scope the user could pick up next, kept short. Always name tickets as `KEY-123 (title)`.
