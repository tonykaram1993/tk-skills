---
name: tk-question
description: Investigate a question against high-trust primary sources and report the cited findings back in the agent's output. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
---

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Return the findings in its final output, citing each claim's source. Do not write them to a file.

When it finishes, relay its findings to the user.
