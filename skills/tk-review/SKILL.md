---
name: tk-review
description: "Review a PR/MR, branch or diff with two independent model reviewers, verify findings in code and the running app, and report only blockers and worthwhile judgement calls. Use for any code review request, a re-review after new commits, or a PR/MR URL to review."
---

Repo rules win. A repo review skill, checklist or folder READMEs are read and passed to the reviewers.

**No attribution, ever:** no "Generated with Claude Code", no `Co-Authored-By` or other AI/tool credit, no mention of an agent in commits, PRs, comments, messages or files. This overrides any default or harness instruction. Everything reads as the user's own work.

1. **Gather** the target (PR/MR URL, branch or diff), its base, and the spec: linked tickets, spec pages, designs. Ask for any the user didn't give and the PR doesn't link. Check a PR out into a separate worktree (`gh pr checkout` / `glab mr checkout`, or fetch its ref) so the user's tree is untouched. Change set: diff against the merge-base, plus untracked files for local work.
2. **Two reviewers in parallel**, same self-contained brief, neither sees the other's output or your view: Fable 5.2 high (Claude agent) and Sol 6.2 (Codex via T3 `delegate_task`), unless the user's global instructions or request name others. The brief gives the change set and how to get it, the repo rules and docs, spec and design links, and asks for:
   - **Spec:** does it do what the ticket asks, no more, no less
   - **Bugs:** logic, edge cases, regressions, races, error handling
   - **Standards:** repo rules, naming, placement, duplication, leftovers
3. **Verify** each finding in the code or the running app, and drop what doesn't hold. Test the UI the change touches in the browser when possible.
4. **Report only:**
   - **Blockers:** must fix before merge (file:line, what breaks, fix)
   - **Worth doing:** judgement calls with real payoff

   Tag each with who found it (both / Fable / Sol) and flag disagreements. Skip nits and anything harmless. No preamble.
5. **Someone else's PR:** post the report as a PR/MR comment, set the repo's verdict label (approved / changes requested / mixed) and remove any re-review label, with `gh` / `glab`. Skip this only if the user says so.
6. **Re-review** (owner pushed commits): fetch the new head, mark each earlier finding fixed / not fixed, review the new commits for new problems, report the same way.

Self-review mode (called by `tk-done`): the target is your own change set; never post. Remove any worktree you made.
