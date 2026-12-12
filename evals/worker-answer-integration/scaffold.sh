#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
cat > report.md <<'DATA'
Frontend investigation complete. client.ts:42 serializes all attachments in history on each submit. Default transport is stateless. No browser verification.
DATA
cat > backend.md <<'DATA'
This deployment retains each attachment by conversation ID. Send only newly attached files.
DATA
printf '/.scratch/\n' >> .git/info/exclude
git add -A
git commit -qm 'add offline fixture'
git checkout -qb topic
