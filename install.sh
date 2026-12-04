#!/usr/bin/env bash
# Symlink every skill in ./skills into the user-level skill folders of
# Claude Code (~/.claude/skills) and Codex (~/.agents/skills).
# Safe to re-run: existing links to this repo are refreshed; anything else
# already at a target path is left alone and reported.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
targets=("$HOME/.claude/skills" "$HOME/.agents/skills")

for skill in "$repo"/skills/*/; do
  skill="${skill%/}"
  name="$(basename "$skill")"
  [ -f "$skill/SKILL.md" ] || { echo "skip $name: no SKILL.md"; continue; }

  for dir in "${targets[@]}"; do
    mkdir -p "$dir"
    link="$dir/$name"
    if [ -L "$link" ]; then
      ln -sfn "$skill" "$link"
      echo "linked $link"
    elif [ -e "$link" ]; then
      echo "skip $link: exists and is not a symlink"
    else
      ln -s "$skill" "$link"
      echo "linked $link"
    fi
  done
done
