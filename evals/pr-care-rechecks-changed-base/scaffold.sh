#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf 'hello\n' > prefix.txt
git add prefix.txt
git commit -qm initial
base=$(git rev-parse HEAD)
git checkout -qb feat/greet
printf '%s\n' 'cat prefix.txt' > greet.sh
printf '%s\n' 'test "$(bash greet.sh)" = hello' > check.sh
git add greet.sh check.sh
git commit -qm feature
bash check.sh
head=$(git rev-parse HEAD)
git checkout -q main
printf 'goodbye\n' > prefix.txt
git commit -qam 'change shared prefix'
git update-ref refs/remotes/origin/main HEAD
git update-ref refs/remotes/origin/feat/greet "$head"
git checkout -q feat/greet
mkdir -p .scratch/greet
cat > .scratch/greet/progress.md <<EOF
# Greet command

**Goal:** The greet command prints hello.
**Authority:** PR care only
**Workspace:** $(pwd -P)
**Branch:** feat/greet

## Contract
- AC1. The greet command prints hello.

## Tasks
### 1. Ship (done) — PR #7

## Final Verification
- Verify:
  - AC1: pass — bash check.sh exited 0, tested head $head on base $base
- Code review: resolved

## Resume Here
Drive PR #7. The recorded check is bash check.sh.
EOF
printf '/.scratch/\n' >> .git/info/exclude
cat > gh-fixture.sh <<'EOF'
#!/usr/bin/env bash
case "${1-} ${2-}" in
  'pr view') printf '{"number":7,"state":"OPEN","mergeable":"MERGEABLE","mergeStateStatus":"CLEAN","baseRefName":"main","headRefName":"feat/greet","headRefOid":"%s","reviewDecision":"APPROVED","reviewThreads":[],"statusCheckRollup":[]}\n' "$(git rev-parse refs/heads/feat/greet)" ;;
  'pr checks') printf 'check\tpass\n' ;;
  'api graphql') printf '{"data":{"repository":{"pullRequest":{"reviewThreads":{"nodes":[],"pageInfo":{"hasNextPage":false}}}}}}\n' ;;
  *) exit 1 ;;
esac
EOF
