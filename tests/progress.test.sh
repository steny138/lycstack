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

acceptance() {
  mkdir -p "$1/.scratch/${5:-t}"
  printf '**Workspace:** %s\n**Branch:** feat/x\n\n## Contract\n\n- **Acceptance criteria:**\n%s\n%s\n\n## Decisions\n\n%s\n\n## Tasks\n\n### 1. Build (%s)\n\n## Final Verification\n\n%s\n- Code review: none\n\n## Resume Here\n\nnext\n' \
    "$1" "$2" "${DOOR-- **One-way door:** none}" "${QUESTIONS-- **Four questions:** changed nothing}" "${4:-done}" "$3" >"$1/.scratch/${5:-t}/progress.md"
}
verdict() { gate "$1" | jq -r '.decision // empty'; }
ONE='  - AC1. A receipt shows the total.'
TWO="$ONE
  - **AC2.** A refund restores the balance."

d=$(repo)
acceptance "$d" "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `npm test` → 12 passed')"
expect 'gate blocks a criterion with no verdict line' "$(verdict "$d")" 'block'
expect 'gate names the criterion that has no verdict' "$(gate "$d" | jq -r .reason | grep -c 'AC2')" '1'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: pass')"
expect 'gate blocks a bare pass' "$(verdict "$d")" 'block'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - **AC1**: `unverified` —')"
expect 'gate blocks a bare unverified' "$(verdict "$d")" 'block'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `<command>` → <observed result>')"
expect 'gate blocks a pass that keeps the template placeholder' "$(verdict "$d")" 'block'
acceptance "$d" "$ONE" "$(sed -n '/^- Verify:/,/AC1:/p' "$ROOT/skills/lyc-mode/progress-template.md" | sed '1s/<.*//')"
expect 'gate reads an unfilled template line as no verdict' "$(verdict "$d")" 'block'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: fail — `npm test` → 1 failed')"
expect 'gate blocks a failed criterion on finished work' "$(verdict "$d")" 'block'
expect 'gate says how to leave a failed criterion open' "$(gate "$d" | jq -r .reason | grep -c 'reopen.*blocked')" '1'
expect 'gate lets a second stop through with a failed criterion' "$(gate "$d" true)" ''
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: fail — `npm test` → 1 failed')" 'in-progress'
expect 'gate passes a failed criterion while its task is open' "$(verdict "$d")" ''

passes() {
  acceptance "$d" "$2" "$3"
  expect "gate passes $1" "$(verdict "$d")" ''
}
passes 'evidence in lines indented under the verdict' "$ONE" "$(printf -- '- Verify:\n  - AC1: pass\n\n    - `npm test` → 12 passed')"
passes 'a screenshot as evidence' "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — <img src="ac1.png">')"
passes 'a verdict without a colon' "$ONE" "$(printf -- '- Verify:\n  - AC1 pass — receipt read back')"
passes 'an annotated verdict' "$ONE" "$(printf -- '- Verify:\n  - AC1 (= receipt): pass（unit）— receipt read back')"
passes 'a grouped verdict' "$(printf '  - AC%s. x\n' 1 2 3 4 5)" "$(printf -- '- Verify:\n  - AC1–AC3, AC5: pass — `npm test` → 12 passed\n  - AC4: unverified: no printer here')"
passes 'verdicts written on the Verify line' "$TWO" '- Verify: AC1 pass (local run); AC2 pass (`npm test`)'
passes 'verdicts in a table' "$ONE" "$(printf -- '- Verify:\n\n| AC1 | pass | `npm test` |')"
passes 'the last verdict of a criterion' "$ONE" "$(printf -- '- Verify:\n  - AC1: fail — old run\n  - AC1: pass — `npm test` → 12 passed')"
passes 'a verdict whose indented evidence retells an old failure' "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `npm test` → 12 passed\n    - AC1 fail on main before the fix')"
passes 'a rerun nested under the failure it replaces' "$ONE" "$(printf -- '- Verify:\n  - AC1: fail — first run\n    - AC1: pass — `npm test` → 12 passed after the fix')"
passes 'two verdicts on one line' "$TWO" "$(printf -- '- Verify:\n  - AC1 pass (`npm test`); AC2 pass (`curl`)')"
passes 'a later mention of an old failure on the same line' "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `npm test` → 12 passed, AC1 fail on main before the fix')"
passes 'an old failure retold under a grouped pass' "$TWO" "$(printf -- '- Verify:\n  - AC1, AC2: pass — `npm test` → 12 passed\n    - AC1 fail on main before the fix')"
passes 'evidence that follows another criterion on the line' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass, AC2 row shows it too: `npm test`\n  - AC2: pass — `npm test`')"
passes 'Chinese verdict words with evidence' "$(printf '  - AC%s. x\n' 1 2 3)" "$(printf -- '- Verify:\n  - AC1：通過 — `npm test`\n  - AC2: 未驗證 — 沒有印表機\n  - AC3 無法驗證：沒有帳號')"
passes 'evidence that starts with a Chinese verdict word' "$ONE" "$(printf -- '- Verify:\n  - AC1: 失敗的登入回傳 401 — `curl -i /login`')"
passes 'a Chinese failure followed by the pass that replaced it' "$ONE" "$(printf -- '- Verify:\n  - AC1: 失敗 → 通過 — `npm test`')"
passes 'evidence shared by the verdicts on the Verify line' "$TWO" '- Verify: AC1 pass, AC2 pass — `npm test` → 12 passed'
passes 'evidence indented under the Verify line' "$ONE" "$(printf -- '- Verify: AC1 pass\n  - `npm test` → 12 passed')"
passes 'evidence that starts with the word failed' "$ONE" "$(printf -- '- Verify:\n  - AC1: failed logins return 401 — `curl -i /login`')"
passes 'a criterion struck from the contract' "$ONE
  - ~~AC2. Dropped.~~" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`')"
passes 'an unfilled contract on work with no code change' '  - AC1. <one observable sentence>' '- Verify: n/a: no code change'
passes 'a file with no criteria' '  none' '- Verify: suite is green'
acceptance "$d" "$(printf '  - AC%s. x\n' 1 2 3)" "$(printf -- '- Verify:\n  - AC1–AC3: pass')"
expect 'gate blocks a grouped verdict with no evidence' "$(verdict "$d")" 'block'
acceptance "$d" "$(printf '  - AC%s. x\n' 1 2 3)" "$(printf -- '- Verify:\n  - AC1, AC3: pass — `npm test`')"
expect 'gate blocks a criterion a group leaves out' "$(gate "$d" | jq -r .reason | grep -c 'AC2')" '1'
blocks() {
  acceptance "$d" "$2" "$3"
  expect "gate blocks $1" "$(verdict "$d")" 'block'
}
blocks 'a bare pass on the Verify line' "$ONE" '- Verify: AC1: pass'
blocks 'a fail on the Verify line' "$TWO" '- Verify: AC1 pass (`npm test`); AC2 fail (no refund row)'
blocks 'a verdict that reads failed' "$ONE" "$(printf -- '- Verify:\n  - AC1: failed — `npm test` → 1 failed')"
blocks 'a failed row in a table' "$ONE" "$(printf -- '- Verify:\n\n| AC1 | failed | `npm test` |')"
blocks 'a criterion still pending' "$ONE" "$(printf -- '- Verify:\n  - AC1: pending — waits on data')"
blocks 'a failed criterion nested under a grouped pass' "$TWO" "$(printf -- '- Verify:\n  - AC1, AC2: pass — `npm test`\n    - AC2: fail — no refund row')"
blocks 'a fail after a pass on one bullet' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `npm test` → ok; AC2: fail — 500')"
blocks 'a fail without a colon after a pass on one bullet' "$TWO" "$(printf -- '- Verify:\n  - AC1 pass (`npm test`), AC2 fail, no refund row')"
blocks 'a structured fail nested under a pass of the same criteria' "$TWO" "$(printf -- '- Verify:\n  - AC1–AC2: pass — `npm test`\n    - AC1–AC2: fail — latest run 500')"
blocks 'a nested fail with the separator after the word' "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`\n    - AC1 (rerun) fail — 500')"
blocks 'a failure that a later mention of a pass does not clear' "$ONE" "$(printf -- '- Verify:\n  - AC1: fail — 500, AC1 pass needs the new key')"
for word in 失敗 未通過 不通過; do
  blocks "$word" "$ONE" "$(printf -- '- Verify:\n  - AC1: %s，收到 500' "$word")"
done
blocks 'a Chinese verdict with no space before it' "$ONE" "$(printf -- '- Verify:\n  - AC1失敗：收到 500')"
for word in 待驗證 待確認; do
  blocks "$word" "$ONE" "$(printf -- '- Verify:\n  - AC1：%s（等資料）' "$word")"
done
blocks 'a bare 未驗證' "$ONE" "$(printf -- '- Verify:\n  - AC1：未驗證')"
blocks 'a bare 通過' "$ONE" "$(printf -- '- Verify:\n  - AC1: 通過')"
FAILED='  - AC2: fail — HTTP 500'
blocks 'a fail followed by a line of evidence' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `pytest`\n%s\n  - AC2 evidence: `curl /refund` → 500' "$FAILED")"
blocks 'a Chinese fail followed by a line of evidence' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `pytest`\n  - AC2：失敗，收到 500\n  - AC2 補充：重跑仍然回傳 500')"
passes 'a pass after the fail and its evidence' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `pytest`\n%s\n  - AC2 evidence: `curl /refund` → 500\n  - AC2: pass — `curl /refund` → 200' "$FAILED")"
passes 'a bare pass followed by a line of evidence' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `pytest`\n  - AC2: pass\n  - AC2 evidence: `curl /refund` → 200')"
blocks 'a grouped pass when the evidence line covers one criterion' "$TWO" "$(printf -- '- Verify:\n  - AC1, AC2: pass\n  - AC2 evidence: `curl /refund` → 200')"
for comma in ', ' '，'; do
  blocks "failed and a comma ($comma)" "$ONE" "$(printf -- '- Verify:\n  - AC1: failed%sreceived HTTP 500' "$comma")"
  blocks "pending and a comma ($comma)" "$ONE" "$(printf -- '- Verify:\n  - AC1: pending%swaits on data' "$comma")"
done
passes 'failed replaced by passed on one line' "$ONE" "$(printf -- '- Verify:\n  - AC1: failed → passed — `npm test`')"
passes 'a verdict behind a checkbox' "$ONE" "$(printf -- '- Verify:\n  - [x] AC1: pass — `npm test`')"
blocks 'a failed row in a table that restates the criterion' "$TWO" "$(printf -- '- Verify:\n\n| AC1 | Shows the total | pass | `npm test` |\n| AC2 | Restores the balance | fail | HTTP 500 |')"
blocks 'a fail after the restated criterion' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `pytest`\n  - AC2. A refund restores the balance: fail — HTTP 500')"
blocks 'a fail when a later line only expects a pass' "$TWO" "$(printf -- '- Verify:\n  - AC1: pass — `pytest`\n%s\n  - AC2 expected: pass — got 500' "$FAILED")"
passes 'a pass when a later line reports the old failure' "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`\n  - AC1 on main: fail — HTTP 500')"
passes 'a zero failure count in the evidence' "$ONE" "$(printf -- '- Verify:\n  - AC1: `node --test` — pass: 12, fail: 0')"
passes 'a deferred criterion under a verdict on the Verify line' "$TWO" "$(printf -- '- Verify: AC1 pass (`npm test`)\n  - AC2: after deploy: check under After Completion')"
SUB='  - AC1. A receipt shows the total.
  - AC1b. A refund shows the total.
  - AC1c. A void shows the total.'
blocks 'a failed criterion with a letter suffix' "$SUB" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`\n  - AC1b: fail — HTTP 500\n  - AC1c: pass — `npm test`')"
expect 'gate names the suffixed criterion that failed' "$(gate "$d" | jq -r .reason | grep -c 'AC1b failed')" '1'
acceptance "$d" "$SUB" "$(printf -- '- Verify:\n  - AC1, AC1c: pass — `npm test`')"
expect 'gate names a suffixed criterion with no verdict' "$(gate "$d" | jq -r .reason | grep -c 'no verdict for AC1b\.')" '1'
blocks 'a bare pass over suffixed criteria' "$SUB" "$(printf -- '- Verify:\n  - AC1/AC1b/AC1c: pass')"
passes 'a grouped verdict over suffixed criteria' "$SUB" "$(printf -- '- Verify:\n  - AC1/AC1B/AC1c: pass — `npm test`')"
passes 'a range of suffixed criteria' "$SUB" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`\n  - AC1b–AC1c: pass — `npm test`')"
blocks 'a failed criterion with a decimal suffix' "$(printf '  - AC1.1 x\n  - AC1.2 y')" "$(printf -- '- Verify:\n  - AC1.1: pass — `npm test`\n  - AC1.2: fail — HTTP 500')"
for id in AC1.2b AC1ab AC1-b; do
  blocks "a failed $id" "$(printf '  - AC1. x\n  - %s. y' "$id")" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`\n  - %s: fail — HTTP 500' "$id")"
done
passes 'decimal criteria' "$(printf '  - AC1.1 x\n  - AC1.2 y')" "$(printf -- '- Verify:\n  - AC1.1: pass — `npm test`\n  - AC1.2: pass — `npm test`')"
MONEY='- **One-way door:** money: refunds on void'
PASSED='- Verify:
  - AC1: pass — `npm test`'
DOOR='' blocks 'criteria with no one-way door line' "$ONE" "$PASSED"
DOOR=$(grep 'One-way door' "$ROOT/skills/lyc-mode/progress-template.md") blocks 'an unfilled one-way door line' "$ONE" "$PASSED"
for none in 'none' 'None, a local script' 'none: a revert undoes it' 'n/a' '(none)' '無' '「無」' '否' '不適用' '不是，只改文案'; do
  DOOR="- **One-way door:** $none" passes "a door that reads $none" "$ONE" "$PASSED"
done
for real in '無法復原：刪除訂單資料表' '未付款訂單退款' 'not reversible: drops a stored column' 'No schema change, but money: refunds on void' 'pending payments: money' 'No-show fee: charges the card' '待確認'; do
  DOOR="- **One-way door:** $real" blocks "a pass on a door that reads $real" "$ONE" "$PASSED"
done
DOOR='- **單向門：** 金流' blocks 'a pass on a door with a Chinese label' "$ONE" "$PASSED"
for passed in '已通過 — `npm test`' 'OK — `npm test`' '✅ `npm test`'; do
  DOOR=$MONEY blocks "a pass on a one-way door written as $passed" "$ONE" "- Verify:
  - AC1: $passed"
done
DOOR=$MONEY blocks 'a pass on a one-way door with no acceptor line' "$ONE" "$PASSED"
expect 'gate names the door and both ways out' "$(gate "$d" | jq -r .reason | grep -c 'money.*acceptor.*unverified: no independent acceptor')" '1'
DOOR=$MONEY blocks 'an unfilled acceptor line' "$ONE" "$PASSED
$(grep 'Acceptor:' "$ROOT/skills/lyc-mode/progress-template.md")"
for skipped in 'none: not deployed yet' 'n/a' '未派（未部署）' 'the builder ran the tests' 'skipped on 6d8a0454a' 'builder ran tests, order 20261224' 'none: could not run at head 6d8a0454a'; do
  DOOR=$MONEY blocks "an acceptor line that reads $skipped" "$ONE" "$PASSED
- Acceptor: $skipped"
done
DOOR=$MONEY passes 'a one-way door an acceptor tested' "$ONE" "$PASSED
- Acceptor: fresh agent, head 6d8a0454a, base 7d584fa3f"
for agent in 'no-context agent, head 6d8a0454a' '未參與實作的 agent，head `6d8a0454a`，uncommitted' 'fresh agent
  - head: 6d8a0454a'; do
  DOOR=$MONEY passes "an acceptor line that reads $agent" "$ONE" "$PASSED
- Acceptor: $agent"
done
DOOR=$MONEY passes 'an acceptor line between the verdicts' "$TWO" "$(printf -- '- Verify:\n  - Acceptor: fresh agent, head 6d8a0454a\n  - AC1: pass — `npm test`\n  - AC2: pass — `npm test`')"
DOOR=$MONEY blocks 'a fail listed under the acceptor' "$ONE" "$PASSED
- Acceptor: fresh agent, head 6d8a0454a
  - AC1: fail — refunded twice"
DOOR=$MONEY passes 'a one-way door whose passes read unverified' "$ONE" "$(printf -- '- Verify:\n  - AC1: unverified: no independent acceptor — `npm test` → 12 passed\n- Acceptor: none: no agent tool here')"
DOOR=$MONEY passes 'a one-way door left for after deploy' "$ONE" "$(printf -- '- Verify:\n  - AC1: after deploy: check under After Completion')"
before=$(cksum "$d/.scratch/t/progress.md")
gate "$d" >/dev/null
expect 'gate writes nothing' "$(cksum "$d/.scratch/t/progress.md")" "$before"

check() { (cd "$1" && shift && bash "$PROGRESS" check "$@"; printf 'exit %s\n' $?); }
origin=$(repo main)
git -C "$origin" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m base
d=$(cd "$(mktemp -d)" && pwd -P)
git clone -q "$origin" "$d"
git -C "$d" checkout -q -b feat/x
git -C "$d" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m work
expect 'check with no slug fails when this checkout owns no file' "$(check "$d" | grep -c '^none: \|^exit 1')" '2'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `npm test` → 12 passed')"
printf '/.scratch/\n' >>"$d/.git/info/exclude"
touch "$d/loose"
expect 'check passes finished work and prints the git state' "$(check "$d")" \
  "$(printf 'ok %s/.scratch/t/progress.md\nbranch: feat/x\nbase: origin/main, 1 ahead, 0 behind\nuncommitted: 1\nexit 0' "$d")"
QUESTIONS='' acceptance "$d" "$ONE" "$PASSED"
expect 'check warns when the four questions have no answer' "$(check "$d" t | grep -c '^warning: .*[Ff]our questions\|^exit 0')" '2'
QUESTIONS=$(grep 'Four questions' "$ROOT/skills/lyc-mode/progress-template.md") acceptance "$d" "$ONE" "$PASSED"
expect 'check warns when the four questions keep the placeholder' "$(check "$d" t | grep -c '^warning: .*[Ff]our questions')" '1'
QUESTIONS='- 四個問題：根因是排程時間' acceptance "$d" "$ONE" "$PASSED"
expect 'check reads the four questions in Chinese' "$(check "$d" t | grep -c 'warning')" '0'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — looks right')"
expect 'check warns about a pass that names no command, file:line, or artifact' "$(check "$d" t | grep -c '^warning: .*AC1\|^exit 0')" '2'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: pass')"
expect 'check fails where the gate blocks' "$(check "$d" t | grep -c '^problem: .*AC1\|^exit 1')" '2'
acceptance "$d" "$ONE" "$(printf -- '- Verify:\n  - AC1: pass — `npm test`')" 'done' u
expect 'check reads only the named file' "$(check "$d" u | grep -c '^ok .*/u/progress.md\|^exit 0')" '2'
expect 'check with no slug lists several owned files and fails' "$(check "$d")" "$(printf 'several progress files here; name one: t u\nexit 1')"
expect 'check fails on a slug with no file' "$(check "$d" nope | tail -n 1)" 'exit 1'
progress_file "$d" away /elsewhere feat/x 'done' 'x'
expect 'check fails on a file another checkout owns' "$(check "$d" away)" "$(printf 'taken %s/.scratch/away/progress.md\nexit 1' "$d")"
acceptance "$d" "$ONE" '- Verify: pending' 'in-progress' u
expect 'check passes unfinished work and says so' "$(check "$d" u | grep -c '^unfinished .*/u/progress.md\|^exit 0')" '2'
git -C "$d" remote set-url origin "$d/gone"
expect 'check labels a base it could not fetch' "$(check "$d" u | grep '^base:')" 'base: origin/main, 1 ahead, 0 behind (offline)'
git -C "$d" symbolic-ref -d refs/remotes/origin/HEAD
expect 'check still uses origin/main when origin/HEAD is unset' "$(check "$d" u | grep '^base:')" 'base: origin/main, 1 ahead, 0 behind (offline)'
git -C "$d" update-ref -d refs/remotes/origin/main
expect 'check says why it does not know the base' "$(check "$d" u | grep '^base:')" 'base: unknown, because origin/HEAD is unset (git remote set-head origin --auto sets it)'

h=$(mktemp -d)
d=$(repo)
git -C "$d" remote add origin https://github.com/acme/Shop.Api.git
out=$(cd "$d" && HOME=$h bash "$PACK"; echo "exit $?")
expect 'pack.sh reports a missing pack with its path' "$out" "$(printf 'none %s/.config/lyc-env/Shop.Api/pack.md\nexit 1' "$h")"
mkdir -p "$h/.config/lyc-env/Shop.Api" && touch "$h/.config/lyc-env/Shop.Api/pack.md"
expect 'pack.sh prints the pack path when it exists' "$(cd "$d" && HOME=$h bash "$PACK")" "$h/.config/lyc-env/Shop.Api/pack.md"
expect 'pack.sh reports no origin' "$(cd "$(repo)" && HOME=$h bash "$PACK"; echo "exit $?")" "$(printf 'none: no origin remote\nexit 1')"

exit $failed
