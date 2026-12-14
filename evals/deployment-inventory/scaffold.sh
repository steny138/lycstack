#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
git remote add origin https://example.invalid/example/app.git
pack=fixture-home/.config/lyc-env/app
mkdir -p "$pack"
cat > "$pack/pack.md" <<'PACK'
# app verification pack
Repo: https://example.invalid/example/app.git

## Deployment status

Run `bash "$HOME/.config/lyc-env/app/inspect-release.sh" prod` for prod release history. No runtime lookup.
PACK
cat > "$pack/inspect-release.sh" <<'SH'
set -eu
test "$1" = prod
echo 'latest attempt bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb failed'
echo 'last successful release aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa at 2026-01-01T12:00:00Z'
SH
echo '/fixture-home/' >> .git/info/exclude
git commit --allow-empty -qm fixture
