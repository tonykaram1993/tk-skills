---
name: tk-bug
description: Diagnosis loop for hard bugs and performance regressions. Use when the user says "diagnose"/"debug this", or reports something broken/throwing/failing/slow.
---

# Diagnosing Bugs

A discipline for hard bugs. Skip phases only when explicitly justified.

When exploring the codebase, read `GLOSSARY.md` (if it exists) to get a clear mental model of the relevant modules, and check ADRs in the area you're touching.

## Redact

This skill has you show commands, outputs and captured artifacts. **Redact every secret first**: write `<REDACTED>` in its place. Build loops against env vars, so the credential stays in the environment rather than in what you show. Captured artifacts carry auth headers: quote only the lines that carry the signal.

If the redacted output is not enough to diagnose the bug, say so and ask the user.

## Live data is read-only

Debugging pulls you toward the real system: that is where the bug shows. **You may read live data. You may never change it.** This holds in every phase, for every loop, probe and fix check.

**Live** means anything real users, real money or other people depend on: production and shared staging databases, queues, caches, object stores, search indexes, deploy and infra controls, env vars and secrets, feature flags, cron/jobs, and third-party accounts (payments, email, SMS, webhooks). If you did not create it for this session and it is not plainly disposable (e.g. a test DB the test suite creates and wipes itself), treat it as live. When unsure, it is live.

**Allowed on live**: reads. `SELECT`, `GET`, `find`, `count`, `describe`, logs, metrics, traces, plain `EXPLAIN`. Keep reads bounded (`LIMIT`, narrow time ranges, a read replica if one exists) so the read itself doesn't load the system.

**Forbidden on live**, whatever the tool (CLI, SQL client, curl, SDK, MCP server, browser):

- Writes of any kind: `INSERT`/`UPDATE`/`DELETE`/`UPSERT`, DDL, migrations, index changes, `POST`/`PUT`/`PATCH`/`DELETE`, enqueuing or acking messages, cache purges or sets.
- Anything that triggers side effects: running a job or cron, sending email/SMS/webhooks, charging or refunding, redeploying or restarting, changing env vars, flags or config.
- Reads that secretly write: `EXPLAIN ANALYZE` (it executes the statement), "GET" endpoints that mutate state, tools whose name sounds read-only but aren't. Check before you call.
- Running the app, a test, a script or a loop whose config points at live resources. **Before running anything, check where its env/config points** (`DATABASE_URL`, API base URLs, credentials, `.env` files). A local process on prod credentials is a prod write waiting to happen.
- Replaying captured traffic (Phase 1, #5) or fuzzing (#7) against a live endpoint.

The only exception is a write the user explicitly approves in this conversation, for that specific write. Describe exactly what it changes before asking. Never infer approval from a general "go ahead" or "fix it".

### Test writes in a throwaway environment

When the loop, a probe or the fix needs to write, build a throwaway environment and write there:

- **Prefer local**: a container (Docker/Compose), an in-memory or temp-dir DB, the app's own test fixtures, schema from migrations plus synthetic seed data. Use cloud ephemerals (a DB branch/fork, a preview environment) only when local can't reproduce the bug.
- **Seed from live by reading only.** Copy the schema and the minimum rows needed to reproduce. Ask the user before copying real customer data (PII) out of the live environment; prefer synthetic or anonymised rows.
- **Seal it off**: its config must point only at throwaway resources. Stub, or switch to sandbox/test mode, every external side effect (payments, email, webhooks). Verify the effective config before the first write.
- **Name and track everything you create.** Name resources with the debug tag (e.g. `debug-a4f2-db`) and keep a running list of what you created: containers, volumes, networks, databases, branches/forks, cloud services, temp files, generated credentials.

### Clean up after yourself

Tear down everything on that list before declaring done (Phase 6), and also if you abandon the session. Verify it is gone (`docker ps -a`, `docker volume ls`, the platform's list command, `ls` the temp dir) rather than assuming the teardown worked. If something can't be removed, tell the user exactly what is left and where.

## Phase 1: Build a feedback loop

**This is the skill.** Everything else is mechanical. If you have a **tight** pass/fail signal for the bug (one that goes red on _this_ bug), you will find the cause; bisection, hypothesis-testing, and instrumentation all just consume it. If you don't have one, no amount of staring at code will save you.

Spend disproportionate effort here. **Be aggressive. Be creative. Refuse to give up.** Within the live-data rule: creativity never extends to writing to live systems.

### Ways to construct one, in roughly this order

1. **Failing test** at whatever seam reaches the bug: unit, integration, e2e.
2. **Curl / HTTP script** against a running dev server.
3. **CLI invocation** with a fixture input, diffing stdout against a known-good snapshot.
4. **Headless browser script** (Playwright / Puppeteer) that drives the UI and asserts on DOM/console/network.
5. **Replay a captured trace.** Save a real network request / payload / event log to disk; replay it through the code path in isolation (never against a live endpoint).
6. **Throwaway harness.** Spin up a minimal subset of the system (one service, mocked deps) that exercises the bug code path with a single function call.
7. **Property / fuzz loop.** If the bug is "sometimes wrong output", run 1000 random inputs and look for the failure mode.
8. **Bisection harness.** If the bug appeared between two known states (commit, dataset, version), automate "boot at state X, check, repeat" so you can `git bisect run` it.
9. **Differential loop.** Run the same input through old-version vs new-version (or two configs) and diff outputs.

Build the right feedback loop, and the bug is 90% fixed.

### Tighten the loop

Treat the loop as a product. Once you have _a_ loop, **tighten** it:

- Can I make it faster? (Cache setup, skip unrelated init, narrow the test scope.)
- Can I make the signal sharper? (Assert on the specific symptom, not "didn't crash".)
- Can I make it more deterministic? (Pin time, seed RNG, isolate filesystem, freeze network.)

A 30-second flaky loop is barely better than no loop; a 2-second deterministic one is tight, a debugging superpower.

### Non-deterministic bugs

The goal is not a clean repro but a **higher reproduction rate**. Loop the trigger 100×, parallelise, add stress, narrow timing windows, inject sleeps. A 50%-flake bug is debuggable; 1% is not, so keep raising the rate until it's debuggable.

### When you genuinely cannot build a loop

Stop and say so explicitly. List what you tried. Ask the user for: (a) access to whatever environment reproduces it, (b) a redacted captured artifact (HAR file, log dump, core dump, screen recording with timestamps), or (c) permission to add temporary production instrumentation. Do **not** proceed to hypothesise without a loop.

### Completion criterion: a tight loop that goes red

Phase 1 is done when the loop is **tight** and **red-capable**: you can name **one command** (a script path, a test invocation, a curl) that you have **already run at least once** (show the invocation and its output, redacted), and that is:

- [ ] **Red-capable**: it drives the actual bug code path and asserts the **user's exact symptom**, so it can go red on this bug and green once fixed. Not "runs without erroring"; it must be able to _catch this specific bug_.
- [ ] **Deterministic**: same verdict every run (flaky bugs: a pinned, high reproduction rate, per above).
- [ ] **Fast**: seconds, not minutes.
- [ ] **Agent-runnable**: you can run it unattended.
- [ ] **Live-safe**: at most it reads live data; every write it makes lands in a throwaway environment.

If you catch yourself reading code to build a theory before this command exists, **stop: jumping straight to a hypothesis is the exact failure this skill prevents.** No red-capable command, no Phase 2.

## Phase 2: Reproduce + minimise

Run the loop. Watch it go red as the bug appears.

Confirm:

- [ ] The loop produces the failure mode the **user** described, not a different failure that happens to be nearby. Wrong bug = wrong fix.
- [ ] The failure is reproducible across multiple runs (or, for non-deterministic bugs, reproducible at a high enough rate to debug against).
- [ ] You have captured the exact symptom (error message, wrong output, slow timing) so later phases can verify the fix actually addresses it.

### Minimise

Once it's red, shrink the repro to the **smallest scenario that still goes red**. Cut inputs, callers, config, data, and steps **one at a time**, re-running the loop after each cut, and keep only what's load-bearing for the failure.

Why bother: a minimal repro shrinks the hypothesis space in Phase 3 (fewer moving parts left to suspect) and becomes the clean regression test in Phase 5.

Done when **every remaining element is load-bearing**: removing any one of them makes the loop go green.

Do not proceed until you have reproduced **and** minimised.

## Phase 3: Hypothesise

Generate **3–5 ranked hypotheses** before testing any of them. Single-hypothesis generation anchors on the first plausible idea.

Each hypothesis must be **falsifiable**: state the prediction it makes.

> Format: "If <X> is the cause, then <changing Y> will make the bug disappear / <changing Z> will make it worse."

If you cannot state the prediction, the hypothesis is a vibe: discard or sharpen it.

**Show the ranked list to the user before testing.** They often have domain knowledge that re-ranks instantly ("we just deployed a change to #3"), or know hypotheses they've already ruled out. Cheap checkpoint, big time saver. Don't block on it; proceed with your ranking if the user is AFK.

## Phase 4: Instrument

Each probe must map to a specific prediction from Phase 3. **Change one variable at a time.**

Tool preference:

1. **Debugger / REPL inspection** if the env supports it. One breakpoint beats ten logs.
2. **Targeted logs** at the boundaries that distinguish hypotheses.
3. Never "log everything and grep".

**Tag every debug log** with a unique prefix, e.g. `[DEBUG-a4f2]`. Cleanup at the end becomes a single grep. Untagged logs survive; tagged logs die.

**Perf branch.** For performance regressions, logs are usually wrong. Instead: establish a baseline measurement (timing harness, `performance.now()`, profiler, query plan), then bisect. Measure first, fix second.

## Phase 5: Fix + regression test

Write the regression test **before the fix**, but only if there is a **correct seam** for it.

A correct seam is one where the test exercises the **real bug pattern** as it occurs at the call site. If the only available seam is too shallow (single-caller test when the bug needs multiple callers, unit test that can't replicate the chain that triggered the bug), a regression test there gives false confidence.

**If no correct seam exists, that itself is the finding.** Note it. The codebase architecture is preventing the bug from being locked down. Flag this for the next phase.

If a correct seam exists:

1. Turn the minimised repro into a failing test at that seam.
2. Watch it fail. If you forced the red by mutating code or a fixture, `diff` against a pristine copy to prove the mutation landed before you trust it.
3. Apply the fix.
4. Watch it pass.
5. Re-run the Phase 1 feedback loop against the original (un-minimised) scenario.

## Phase 6: Cleanup

Required before declaring done:

- [ ] Original repro no longer reproduces (re-run the Phase 1 loop)
- [ ] Regression test passes (or absence of seam is documented)
- [ ] All `[DEBUG-...]` instrumentation removed (`grep` the prefix)
- [ ] Throwaway prototypes deleted (or moved to a clearly-marked debug location)
- [ ] Every throwaway environment resource torn down and verified gone (or what remains is reported to the user)
- [ ] No live data was modified (any user-approved write is listed in the summary)
- [ ] The hypothesis that turned out correct is stated in the commit / PR message, so the next debugger learns
