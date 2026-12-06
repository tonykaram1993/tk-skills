---
name: tk-agents-md
description: "Maintain agent instruction files (AGENTS.md, CLAUDE.md): add rules learned from the current thread, add a rule, slim the file without losing rules, or make a portable version for another repo. Use for 'add this to agents.md', 'what learnings should we add', 'agents.md is bloated'."
disable-model-invocation: true
---

Repo rules win. Work on the files agents load in this repo. Edit only after the user approves the proposal, unless they asked for the edit directly.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

- **Learn.** Find the mistakes in this thread the user had to correct or repeat. Propose one rule for each: imperative, general (not tied to this task), one or two lines, and where it goes. If a rule already exists and was broken, propose strengthening it instead of adding one.
- **Add.** Put the rule where it belongs, merged with related rules. No duplicate sections.
- **Slim.** Shrink the file without changing any rule: merge overlaps, cut rationale agents don't need, turn prose into lists, move rarely-needed detail into a linked doc read on demand. Keep it model-neutral (Claude and OpenAI models alike). Report the size before and after, plus every rule moved or merged, so the user can check nothing was lost.
- **Port.** Make a generic version for other repos: drop project names, paths, domain and commands; keep the working agreement; mark what the new repo must fill in.

After a change, offer to land it on its own (its own commit, or its own PR when the current branch is unrelated work) and to send running threads the new rules (`tk-threads`).
