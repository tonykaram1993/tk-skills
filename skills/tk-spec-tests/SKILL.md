---
name: tk-spec-tests
description: "Turn a feature's spec, design and tasks into a manual test checklist that covers everything they ask for, flag the cases the code doesn't seem to build yet, and on request run them all in the app. Use for 'write test cases for this spec', 'acceptance tests for these tasks', 'is everything in the spec done and working'."
disable-model-invocation: true
---

Repo rules win. Read-only: change no code, tickets, specs or designs, and post nothing. The goal is a checklist that, once every case passes, shows that everything the spec, design and tasks ask for is built and works.

1. **Collect** every spec, design and task the user gives (links, files, screenshots), plus the tasks' subtasks. Read their comments, linked tickets and linked spec pages too, but only as context and to settle conflicts: cases come from the spec, design, tasks and subtasks alone, not from a neighbouring feature's ticket. If a page needs a login, open it in the browser, ask the user to log in, then continue. Save what only you can open (pages behind a login, design screens as images) to the scratch directory, so sub-agents can read it. A source type missing (no design, no tasks): say so and work from the rest. If you can't open a source, list it in the output; never guess what it says. The code step 5 reads and **Run** tests is the current checkout. If the feature is clearly built somewhere else (a PR, another branch), ask the user to check it out or to name a worktree where it is; never switch a checkout yourself. Note that checkout's path, branch and commit, plus "with uncommitted changes" when it has any, and use that path from then on, sub-agent briefs included.
2. **List the requirements**: every rule and behaviour in the spec, every screen, state, text and label in the design, and every task's description and acceptance criteria, each with where it is. Sample data in a design (names, amounts, counts) only shows the format, not a value to expect. A task nobody can check by hand (a refactor, a migration, CI setup) goes to **Not testable by hand**, with why.
3. **Settle conflicts** without stopping to ask. A later comment or ticket in which the owner settled it wins. Otherwise, for behaviour and rules, the spec wins, then the tasks, then the design. Texts, labels and order the spec leaves out come from the design. Where one source contradicts itself, the later or more specific part wins. Write the case as the winning source says and list the conflict (see **Output**).
4. **Write the cases** (format below) for what the sources mention, and nothing they don't: no extra edge cases or states of your own. Every requirement gets at least one case; one case may cover several when the same steps check them. Order cases the way a user goes through the feature, grouped by area.
5. **Check the code** for each case: find where it's built (file:line). Flag it "looks unbuilt" when you can't find it or the code clearly does something else, with a one-line reason and the file:line where the code differs or where you looked. This is a hint from reading the code, not a test result: run nothing for it. Nothing of the feature built yet: skip this step, and say so in the file's header and in the thread.
6. **Output** the file and summary (below), then ask: "Want me to run them all in the app?", unless nothing of the feature is built. No: done. Yes: **Run**.

For a spec covering several areas, split steps 2 to 5 across parallel sub-agents, on the model you run on (your native sub-agent tool, no model override), one per feature area or screen, usually 2 to 6. If they can't all run at once, queue the rest. A small spec, or no sub-agent tool: do it yourself, one area at a time. Each brief is self-contained: the sources and where they are, its part, the repo path, steps 2 to 5 (step 5 without its last sentence: flag every unbuilt case in its part, never skip the step) and the case format, read-only, start no agents. Each returns its requirements (with where each is and the cases covering it), its cases, conflicts, unbuilt flags and anything not testable by hand. Then merge: every spec section, design screen and task must be covered (go back for what isn't), conflicts across areas settled as step 3 says, duplicate cases joined, and cases numbered TC1… once, with every TC reference updated to match. If every area came back with nothing built, drop the ⚠️ lines and **Looks unbuilt**, as step 5 does.

## Case format

```
- [ ] **TC<n>. <title>**
  - Source: <spec section, design screen, or KEY-123 (title)>
  - ⚠️ Looks unbuilt: <reason>
  - Before: <preconditions and test data: role, records (real IDs or names where you found them), feature flag>
  - Steps:
    1. <step> → <expected result>
    2. …
```

- Number cases TC1… across the whole file. Leave out the ⚠️ line when step 5 didn't flag the case, and Before when nothing is needed.
- Expected results carry the exact texts, labels and formats from the sources, so the tester never has to open them. Values come from the records named in Before.
- A requirement checked outside the screen (an email, an export, a tracking event, an API response) gets a case too, saying where to look.
- Plain words the tester knows; name tickets `KEY-123 (title)`, never the bare key.

## Output

Write `<feature>-spec-tests.md` to the scratch directory:

1. Title; the checkout's full path, branch and commit (and "with uncommitted changes" if noted), and that nothing of the feature is built yet when so; the sources read (links or paths) and any that couldn't be opened.
2. **Conflicts**: one line each, both sides quoted with where they are, which one the cases follow (or the owner's comment or ticket that settled it, quoted with where it is), and the TC numbers.
3. **Looks unbuilt**: one line each, TC number, title, reason and file:line.
4. **Not testable by hand**: one line each, the task or requirement and why.
5. The cases, under one `## <area>` heading per area.

Leave out a section that would be empty. In the thread, a few lines: the number of cases, conflicts and cases that look unbuilt, any source that couldn't be opened, and the file's full path. Then the question from step 6, unless nothing is built.

## Run

Only when the user says yes. Read-only still holds: fix nothing, even when the cause is obvious. At the start of every run, the first included, note the commit, plus "with uncommitted changes" and the date and time the run started when there are any.

- **Data:** never write to shared or deployed data unless the user says the database is a disposable local one. Setting up the test data in Before counts as writing. If any case writes and the user hasn't said, ask once before starting: "<n> cases create or change data. Is the database a disposable local one? If not, I'll skip them." Skip them on no.
- **Outside the machine:** skip any case that would send something real (email, SMS, push, webhook, a write to a third-party service), unless it goes to a local catcher or sandbox.
- **App:** start dev servers yourself, from the noted path; ask the user only if you can't (missing env, credentials). If the app is already running, use it only when it runs from that path; otherwise leave it running and ask whether to stop it or start yours on another port. If a page needs a login, open it and ask the user to log in.

1. Run every case not skipped above (on a re-run, only those being run) in the running app, including those flagged "looks unbuilt": browser for UI, terminal or HTTP for the rest. Do every step and compare each result with the expected one.
2. Mark each case in the file, with any detail as a `Result` line right under the title:
   - passed: `- [x] ✅ **TC<n>. …**`; if it was flagged, remove its ⚠️ line and its **Looks unbuilt** entry
   - failed: `- [ ] ❌ **TC<n>. …**`, then `  - Result: step <n>: <what happened instead>. Evidence: <path>`, a screenshot for UI cases or the output or response for the rest, saved to the scratch directory
   - skipped: `- [ ] ⏭ **TC<n>. …**`, then `  - Result: skipped: <why>`
3. Add a **Results** line under the title, or replace the one there: passed, failed and skipped counts over every case in the file, then which run marked which cases: each case listed once, under the run that last marked it, with what that run noted, e.g. "TC1–TC3, TC5–TC8, TC10–TC12 at `abc123`; TC4, TC9 at `abc123` with uncommitted changes (2026-12-10 14:32)".
4. Stop the servers you started.
5. Report in the thread: the counts; each failure with its TC number, title, step, what happened and evidence path; each skipped case with why; the file's full path.

Asked to run them again (after fixes, say): clear the marks and Result lines of the cases being run and run them again: every case, or only those the user names.
