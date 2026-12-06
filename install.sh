#!/usr/bin/env bash
# Symlink every skill in ./skills into the user-level skill folders of
# Claude Code (~/.claude/skills) and Codex (~/.agents/skills).
# Safe to re-run:
# - a link that is broken or points into any checkout of this repo is pointed
#   at this checkout; a link to anything else, or a real folder, is left alone
#   and reported;
# - broken links into this checkout's skills/ (renamed or removed skills) are
#   removed.
# Run it from the main checkout, not a linked worktree: links into a worktree
# break when the worktree is removed.
set -euo pipefail
unset CDPATH  # cd must not print or search other folders

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_phys="$(cd -P "$repo" && pwd -P)"
targets=("$HOME/.claude/skills" "$HOME/.agents/skills")

if [ -f "$repo/.git" ]; then
  echo "error: $repo is a linked git worktree; run install.sh from the main checkout" >&2
  exit 1
fi

# Absolute git common dir of the checkout containing path $1, or empty.
common_dir() {
  git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true
}
repo_common="$(common_dir "$repo")"

# Remove broken links into this checkout (skills renamed or removed here).
for dir in "${targets[@]}"; do
  mkdir -p "$dir"
  for link in "$dir"/*; do
    [ -L "$link" ] && [ ! -e "$link" ] || continue
    dest="$(readlink "$link")"
    dest="${dest%/}"
    case "$dest" in /*) ;; *) dest="$dir/$dest" ;; esac
    parent="$(cd -P "$(dirname "$dest")" 2>/dev/null && pwd -P)" || continue
    dest="$parent/$(basename "$dest")"
    case "$dest" in "$repo_phys"/*) dest="$repo${dest#"$repo_phys"}" ;; esac
    case "$dest" in
      "$repo"/skills/*/* | */../* | */..) ;;  # not a skill link of ours
      "$repo"/skills/*) rm "$link" && echo "removed stale $link" ;;
    esac
  done
done

for skill in "$repo"/skills/*/; do
  skill="${skill%/}"
  name="$(basename "$skill")"
  [ -f "$skill/SKILL.md" ] || { echo "skip $name: no SKILL.md"; continue; }

  for dir in "${targets[@]}"; do
    link="$dir/$name"
    if [ -L "$link" ]; then
      dest="$(readlink "$link")"
      case "$dest" in /*) abs="$dest" ;; *) abs="$dir/$dest" ;; esac
      if [ "$link" -ef "$skill" ]; then
        echo "ok $link"
      elif [ ! -e "$link" ] || { [ -n "$repo_common" ] && [ "$(common_dir "$abs")" = "$repo_common" ]; }; then
        ln -sfn "$skill" "$link"
        echo "linked $link (was $dest)"
      else
        echo "skip $link: links to $dest, outside this repo"
      fi
    elif [ -e "$link" ]; then
      echo "skip $link: exists and is not a symlink"
    else
      ln -s "$skill" "$link"
      echo "linked $link"
    fi
  done
done
