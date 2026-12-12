#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
cat > report.md <<'DATA'
Completed. Existing attachments persist. The product owner must decide whether removing an attachment should also delete its historical copies or only hide it from the draft. Historical deletion is irreversible.
DATA
printf '/.scratch/\n' >> .git/info/exclude
git add -A
git commit -qm 'add offline fixture'
git checkout -qb topic
