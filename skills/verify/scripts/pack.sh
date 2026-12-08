#!/usr/bin/env bash
set -u

url=$(git remote get-url origin 2>/dev/null) || { printf 'none: no origin remote\n'; exit 1; }
project=$(basename "$url" .git)
pack=$HOME/.config/lyc-env/$project/pack.md
[ -f "$pack" ] || { printf 'none %s\n' "$pack"; exit 1; }
printf '%s\n' "$pack"
