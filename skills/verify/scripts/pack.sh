#!/usr/bin/env bash
# Prints the path of this repo's verify pack, ~/.config/lyc-env/<project>/pack.md, where
# <project> is the basename of the origin remote without .git, shared by every worktree.
# Without a pack, prints "none <path>" (or "none: no origin remote") and exits 1.
set -u

url=$(git remote get-url origin 2>/dev/null) || { printf 'none: no origin remote\n'; exit 1; }
project=$(basename "$url" .git)
pack=$HOME/.config/lyc-env/$project/pack.md
[ -f "$pack" ] || { printf 'none %s\n' "$pack"; exit 1; }
printf '%s\n' "$pack"
