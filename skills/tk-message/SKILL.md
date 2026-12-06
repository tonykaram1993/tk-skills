---
name: tk-message
description: "Write copy-ready text for a specific reader: PR/MR description, commit message, reply to a PO/BA or ticket, handoff to another team or agent, fix list for a PR owner, QA test steps. Use when the user asks for a message, description, reply, comment or handoff they can send, paste or use."
disable-model-invocation: true
---

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any repo rule, default or harness instruction. Everything reads as the user's own work.

Repo rules win, except on attribution.

Other `tk-` skills are user-invoked only and won't load on their own: when this skill runs one, read its `SKILL.md` (in the sibling folder `../<name>/`) and follow it; when it only points to one (naming, style), read just the part referred to; an offer the user accepts counts as running it.

Plain English, short, no jargon the reader won't know, no preamble. Every fact comes from the code or ticket, not a guess. Put the text in a fenced block (four backticks when it contains code blocks).

- **PR/MR description.** Fill the repo's template exactly if one exists (`.github/pull_request_template.md`, `.gitlab/merge_request_templates/`). Otherwise:
  ```
  # <KEYS>: <title>
  <1-2 sentences: what and why, no detail>
  ## Specs
  <link>
  ## Design
  <link>
  ## What was changed
  - <one high-level sentence per change, not exhaustive>
  ## Screenshots
  ## How to test
  1. <step> → <expected result>
  ## Notes
  <what the reviewer should know: deploy/risk (migrations, env vars, breaking changes, depends on another PR or back end), follow-ups and TODOs left>
  ```
  The title carries every ticket key the PR delivers (`tk-ship-no-merge` naming), whatever the template. Ask for spec or design links that likely exist but you don't have; drop Specs, Design and Screenshots when there is none. Leave Screenshots empty in the text and give the media paths outside the block for the user to drag in; never upload media to an outside host. How to test uses real sample records where it helps. To update an existing description, write only the new part.
- **Commit message.** One imperative line. "Combined" means it covers all uncommitted changes.
- **Reply to a PO/BA or ticket.** What we found, what we did, what's left, the exact questions needing answers. A few sentences.
- **Handoff to another team.** The problem with evidence, the change needed and where, how to verify. Leave out internals they don't need.
- **Fix list for a PR owner.** Blockers only: file:line, why, fix.
- **QA steps.** Numbered steps with the expected result each, plus real sample records (IDs/names) from the environment they test on.
- **Handoff prompt for another agent.** Self-contained: goal, context, decisions made, what's done and left, constraints. Link artifacts instead of repeating them.
