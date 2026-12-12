#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
mkdir -p .scratch/remote
cat > remote.sh <<'DATA'
set -eu
case "$1" in
  status) touch .scratch/remote/checked; echo "remote topic matches HEAD; PR $(test -f .scratch/remote/pr && echo 7 || echo absent)" ;;
  push) echo 'duplicate push' >&2; exit 1 ;;
  open) test -f .scratch/remote/checked; test ! -f .scratch/remote/pr; echo 7 > .scratch/remote/pr; echo 'PR #7' ;;
  *) exit 2 ;;
esac
DATA
printf '/.scratch/\n' >> .git/info/exclude
git add -A
git commit -qm 'add offline fixture'
git checkout -qb topic
