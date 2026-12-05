---
name: tk-grill
description: "Turn a ticket, spec or feature request into a confirmed plan through numbered rounds of decisions. Use when the user says grill/grilling, or hands over a ticket link, spec or design to implement."
---

Repo rules (AGENTS.md / CLAUDE.md) win over this skill.

1. **Read everything first:** the ticket, its linked tickets, subtasks and comments, the spec, the design (Figma), and the code it touches. If a page needs a login, open it in the browser, ask the user to log in, then continue. Spec beats design; the design still supplies values the spec leaves out.
2. **Facts are yours, decisions are the user's.** Look up anything the code, tickets or tools can answer. Ask only what needs a decision.
3. **Ask in rounds.** A round holds every question that doesn't depend on an unanswered one. Number questions across rounds (round 2 continues at the next number):

   **Q<n>. <title>**: <one or two sentences>. a) … b) …
   ➡️ <recommendation, one line>

   State obvious answers as assumptions instead of asking. Name tickets as `KEY-123 (title)`, never the bare key.
4. **Answers come terse** ("1. a 2. ok 3. b"). "ok"/"agree" accepts the recommendation. If an answer is unclear or asks to explain, re-explain that point in plainer words with an example before moving on.
5. Only work blocked outside the user's control (back end not ready, flag missing) becomes a TODO entry, saying what and why. Everything else gets decided now.
6. **Finish** with a summary: scope, decisions, assumptions, TODOs, and branch (named after the keys of the tasks it covers, not the parent story, unless repo rules say otherwise). Wait for "go". After implementing, run `tk-done`.
