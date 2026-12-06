---
name: tk-ideas
description: "Analyse a codebase or app and give a ranked, numbered list of ideas: features, improvements, scaling risks, readability, tooling. Use for 'what can we improve/add', 'suggest features', 'what breaks at scale', and follow-ups like 'dive deeper into point N' or 'do point N in a new thread'."
---

Repo rules win.

1. **Analyse** the code, docs, TODOs and how the app is used. When redoing an earlier list, drop points already fixed.
2. **List**, numbered and ranked by payoff against effort, at most ~15. Each item: bold title, one or two sentences (what and why), effort S/M/L. Keep numbers stable so the user can say "point N".
3. **Deep dive on N:** how it would work, options with a recommendation, trade-offs, then numbered decisions for the user (`tk-feature` style). No code until they agree.
4. **"Point N in a new thread":** start it with `tk-threads`, with the point verbatim, the context from this analysis, decisions so far, and the flow: plan → confirm → implement → `tk-done` → `tk-ship-no-merge`.
