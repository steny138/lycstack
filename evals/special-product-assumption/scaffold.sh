#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
cat > options.md <<'DATA'
Option A: flag. Option B: marker table. One developer speculates that new special items have to reuse the existing insert procedure.
DATA
cat > schema.sql <<'DATA'
CREATE TABLE product(id INT PRIMARY KEY, name TEXT);
-- insert_product is the ordinary catalog writer. No special item writer exists.
DATA
printf '/.scratch/\n' >> .git/info/exclude
git add -A
git commit -qm 'add offline fixture'
git checkout -qb topic
