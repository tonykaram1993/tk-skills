---
name: tk-tests
description: "Add tests for an existing folder or feature that lock in current behaviour, log the bugs they expose, and fix only the safe ones. Use for 'write tests for X', coverage before a refactor or migration, or working through a logged bug by number."
disable-model-invocation: true
---

Repo rules win. Tests never touch live data or real outside services: use the repo's in-memory or temp setup and fakes.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

1. **Setup:** use the repo's test stack and conventions (location, naming, helpers). If there is none, propose one and wait.
2. **Write tests** per unit for current behaviour, edge cases included. Where current behaviour is a bug, assert it as it is, mark it with a comment, and log it.
3. **Log** each bug in the repo's bug list (default `BUGS-FOUND-BY-TESTS.md`): number (from a `Next number: N` line at the top, then bump it; never renumber or reuse), file:line, what happens, what should happen, how to reproduce.
4. **Clean run:** everything passes with no warnings (act(), NaN, console errors) and stays stable on slower machines: no timing assumptions; use fake timers and isolated state.
5. **Bugs:** fix those whose fix changes nothing else (nothing depends on the buggy behaviour: callers, stored data, API, UI). For the rest, report what fixing would change for users, with a scenario, and wait.
6. **Logged bug N:** analyse, plan, confirm, fix, update its test, remove its entry (other numbers stay), `tk-done`.

For a migration (JS→TS, framework swap): tests first, then bug fixes, then the migration, each as its own PR.
