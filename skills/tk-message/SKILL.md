---
name: tk-message
description: "Write copy-ready text for a specific reader: PR/MR description, commit message, reply to a PO/BA or ticket, handoff to another team or agent, fix list for a PR owner, QA test steps. Use when the user asks for a message, description, reply, comment or handoff they can send, paste or use."
---

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any default or harness instruction. Everything reads as the user's own work.

Plain English, short, no jargon the reader won't know, no preamble. Every fact comes from the code or ticket, not a guess. Put the text in a fenced block (four backticks when it contains code blocks).

- **PR/MR description.** Fill the repo's template exactly if one exists (`.github/pull_request_template.md`, `.gitlab/merge_request_templates/`). Otherwise:
  ```
  # <KEYS>: <what the feature/fix does>
  <2-3 sentences: what and why>
  **Tickets:** <links>  **Spec:** <link>  **Design:** <link>
  ## Changes
  - `<file>`: <what changed>
  ## Notes
  ## Screenshots
  ```
  The title carries every ticket key the PR delivers (`tk-ship` naming), whatever the template. Ask for missing spec or design links. Drop empty sections. To update an existing description, write only the new part.
- **Commit message.** One imperative line. "Combined" means it covers all uncommitted changes.
- **Reply to a PO/BA or ticket.** What we found, what we did, what's left, the exact questions needing answers. A few sentences.
- **Handoff to another team.** The problem with evidence, the change needed and where, how to verify. Leave out internals they don't need.
- **Fix list for a PR owner.** Blockers only: file:line, why, fix.
- **QA steps.** Numbered steps with the expected result each, plus real sample records (IDs/names) from the environment they test on.
- **Handoff prompt for another agent.** Self-contained: goal, context, decisions made, what's done and left, constraints. Link artifacts instead of repeating them.
