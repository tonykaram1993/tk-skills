# tk-skills

Personal agent skills, shared by Claude Code and Codex.

Each skill lives in `skills/<name>/SKILL.md` (standard Agent Skills format: YAML frontmatter with `name` and `description`, then Markdown instructions). Both tools read the same file.

## Install

```sh
./install.sh
```

This symlinks every skill into:

- `~/.claude/skills/<name>` (Claude Code)
- `~/.agents/skills/<name>` (Codex)

Because they are symlinks, edits in this repo take effect immediately. Re-run the script after adding a new skill.

## Skills

| Skill | What it does |
| --- | --- |
| [`tk-code-review`](skills/tk-code-review/SKILL.md) | Three-axis review (Standards, Spec, Bugs) of changes since a fixed point, run by parallel Opus / Sol / Fable reviewers via T3 and merged into one table. |
| [`tk-bug`](skills/tk-bug/SKILL.md) | Disciplined diagnosis loop for hard bugs and perf regressions: build a tight red/green feedback loop, minimise, hypothesise, instrument, fix with a regression test. Live data is read-only; writes go to a throwaway environment that gets torn down. |
| [`tk-retro`](skills/tk-retro/SKILL.md) | Retrospective on a past agent chat/thread: what went well, what went wrong and why, then concrete proposed changes (instructions, skills, memory, settings, docs) that are applied only after the user approves each one. |
