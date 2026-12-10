#!/usr/bin/env bash
set -u

ROOT=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
PROGRESS="$ROOT/skills/lyc-mode/scripts/progress.sh"
PACK="$ROOT/skills/verify/scripts/pack.sh"
failed=0

repo() {
  local dir
  dir=$(cd "$(mktemp -d)" && pwd -P)
  git -C "$dir" init -q -b "${1:-feat/x}"
  printf '%s' "$dir"
}

expect() {
  local name=$1 actual=$2 wanted=$3
  if [ "$actual" = "$wanted" ]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s\n  wanted: %s\n  actual: %s\n' "$name" "$wanted" "$actual"
    failed=1
  fi
}

progress_file() {
  mkdir -p "$1/.scratch/$2"
  {
    printf '# t\n\n**Workspace:** %s\n**Branch:** %s\n\n## Tasks\n\n' "$3" "$4"
    local i=1 status
    for status in $5; do printf '### %s. Step (%s)\n\n' $i "$status"; i=$((i + 1)); done
    printf '## Final Verification\n\n%s\n\n## Resume Here\n\nnext\n' "$6"
  } >"$1/.scratch/$2/progress.md"
}

gate() {
  printf '{"cwd":"%s","stop_hook_active":%s}' "$1" "${2:-false}" | bash "$PROGRESS" gate
}

d=$(repo)
out=$(cd "$d" && bash "$PROGRESS" open auth-fix)
expect 'open creates the file for this checkout' "$out" "created $d/.scratch/auth-fix/progress.md"
expect 'the new file names this worktree and branch' \
  "$(grep -E '^\*\*(Workspace|Branch):\*\*' "$d/.scratch/auth-fix/progress.md")" \
  "$(printf '**Workspace:** %s\n**Branch:** feat/x' "$d")"
expect 'the new file is git-ignored' "$(cd "$d" && git check-ignore .scratch/auth-fix/progress.md)" '.scratch/auth-fix/progress.md'
expect 'open again resumes it' "$(cd "$d" && bash "$PROGRESS" open auth-fix)" "resume $d/.scratch/auth-fix/progress.md"
expect 'open under another slug starts a new file and lists the existing one' \
  "$(cd "$d" && bash "$PROGRESS" open other-name)" \
  "$(printf 'created %s/.scratch/other-name/progress.md\nother %s/.scratch/auth-fix/progress.md' "$d" "$d")"

d=$(repo)
progress_file "$d" old /elsewhere feat/x 'done' 'x'
out=$(cd "$d" && bash "$PROGRESS" open old; echo "exit $?")
expect 'a slug bound to another checkout is taken' "$out" "$(printf 'taken %s/.scratch/old/progress.md\nexit 3' "$d")"
out=$(cd "$d" && bash "$PROGRESS" open new)
expect 'other progress files are listed after a create' "$out" \
  "$(printf 'created %s/.scratch/new/progress.md\nother %s/.scratch/old/progress.md' "$d" "$d")"

d=$(repo)
git -C "$d" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m x && git -C "$d" checkout -q --detach
expect 'a checkout with no branch writes none' "$(cd "$d" && bash "$PROGRESS" open x >/dev/null && grep '^\*\*Branch:\*\*' .scratch/x/progress.md)" '**Branch:** none'

d=$(repo)
progress_file "$d" t "$d" feat/x 'done n/a' '- Verify: pending'
expect 'gate blocks when every task is done but verification is pending' \
  "$(gate "$d" | jq -r .decision)" 'block'
expect 'gate names the file in its reason' \
  "$(gate "$d" | jq -r .reason | grep -c "$d/.scratch/t/progress.md")" '1'
expect 'gate lets a second stop through' "$(gate "$d" true)" ''

progress_file "$d" t "$d" feat/x 'done in-progress' '- Verify: pending'
expect 'gate passes work still in progress' "$(gate "$d")" ''
progress_file "$d" t "$d" feat/x 'done n/a' '- Verify: n/a: no code change'
expect 'gate passes finished work' "$(gate "$d")" ''
progress_file "$d" t "$d" feat/x 'done' "$(printf -- '- Verify:\n  - AC1: pass — no pending migrations left\n- Code review: none')"
expect 'gate reads the status, not the word pending in a filled line' "$(gate "$d")" ''
progress_file "$d" t "$d" feat/x 'done' "$(printf -- '- Verify:\n  - AC1: after deploy: check under After Completion\n- Code review: none')"
expect 'gate passes a criterion deferred to after deploy' "$(gate "$d")" ''
progress_file "$d" t /elsewhere feat/x 'done' '- Verify: pending'
expect 'gate ignores a file another checkout owns' "$(gate "$d")" ''
expect 'gate passes outside a git repo' "$(gate "$(mktemp -d)")" ''

mkdir -p "$d/.scratch/u"
printf '### 1. 收尾（done，已確認）\n\n## Final Verification\n\n- Verify: pending\n' >"$d/.scratch/u/progress.md"
printf '**Workspace:** `%s`\n**Branch:** feat/x\n' "$d" | cat - "$d/.scratch/u/progress.md" >"$d/.scratch/u/p" && mv "$d/.scratch/u/p" "$d/.scratch/u/progress.md"
expect 'gate reads full-width parentheses and a backticked workspace' "$(gate "$d" | jq -r .decision)" 'block'

note_file() {
  printf '**Workspace:** `%s`\n**Branch:** feat/x\n\n%s\n\n## Final Verification\n\n- Verify: pending\n' "$1" "$2" >"$1/.scratch/u/progress.md"
}
note_file "$d" "$(printf '### 1. Build (done)\n### 2. Ship (done) — https://x/pull/1\n### 3. Verify (pending) — waits on deploy')"
expect 'gate reads a pending task that carries a note' "$(gate "$d")" ''
note_file "$d" "$(printf '### 1. Shape (data model) — schema first (done)\n### 2. Ship (done) - see PR (#12)')"
expect 'gate reads done past a parenthesis in the title and in the note' "$(gate "$d" | jq -r .decision)" 'block'
note_file "$d" "$(printf '### 1. Expire (pending) — orders older than 7d (done)\n### 2. Ship (done)')"
expect 'gate reads the last parentheses when they hold a known status' "$(gate "$d" | jq -r .decision)" 'block'
note_file "$d" "$(printf '### 1. Build (done)\r\n### 2. Ship (done)\r')"
expect 'gate reads tasks in a file with CRLF line endings' "$(gate "$d" | jq -r .decision)" 'block'

h=$(mktemp -d)
d=$(repo)
git -C "$d" remote add origin https://github.com/acme/Shop.Api.git
out=$(cd "$d" && HOME=$h bash "$PACK"; echo "exit $?")
expect 'pack.sh reports a missing pack with its path' "$out" "$(printf 'none %s/.config/lyc-env/Shop.Api/pack.md\nexit 1' "$h")"
mkdir -p "$h/.config/lyc-env/Shop.Api" && touch "$h/.config/lyc-env/Shop.Api/pack.md"
expect 'pack.sh prints the pack path when it exists' "$(cd "$d" && HOME=$h bash "$PACK")" "$h/.config/lyc-env/Shop.Api/pack.md"
expect 'pack.sh reports no origin' "$(cd "$(repo)" && HOME=$h bash "$PACK"; echo "exit $?")" "$(printf 'none: no origin remote\nexit 1')"

exit $failed
