#!/usr/bin/env bash
set -u

ROOT=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
failed=0

fixture() {
  local dir
  dir=$(mktemp -d)
  (cd "$ROOT" && git ls-files -z --cached --others --exclude-standard | xargs -0 tar cf -) | tar xf - -C "$dir"
  git -C "$dir" init -q
  git -C "$dir" add -A
  git -C "$dir" -c user.name=t -c user.email=t@example.com commit -qm base
  printf '%s' "$dir"
}

bump() {
  local manifest=$1 tmp
  tmp=$(mktemp)
  jq '.version = "99.0.0"' "$manifest" >"$tmp" && mv "$tmp" "$manifest"
}

run_case() {
  local expect=$1 name=$2 mutation=$3 needle=${4:-}
  local dir out rc
  dir=$(fixture)
  (cd "$dir" && eval "$mutation")
  out=$(cd "$dir" && BASE_REF=HEAD bash scripts/check.sh 2>&1)
  rc=$?
  if [ "$expect" = green ] && [ $rc -ne 0 ]; then
    printf 'FAIL %s: expected green, got exit %s\n%s\n' "$name" "$rc" "$out"
    failed=1
  elif [ "$expect" = red ] && { [ $rc -eq 0 ] || ! printf '%s' "$out" | grep -qF -- "$needle"; }; then
    printf 'FAIL %s: expected red naming "%s", got exit %s\n%s\n' "$name" "$needle" "$rc" "$out"
    failed=1
  else
    printf 'ok   %s\n' "$name"
  fi
  rm -rf "$dir"
}

new_skill='mkdir -p skills/zz/agents && printf -- "---\nname: zz\ndescription: x\ndisable-model-invocation: true\n---\n" > skills/zz/SKILL.md && touch skills/zz/agents/openai.yaml && bump .claude-plugin/plugin.json'

run_case green 'the checkout as it is' ':'
run_case green 'a skill edit with a version bump' 'echo >> skills/bro/SKILL.md && bump .claude-plugin/plugin.json'
run_case red 'a skill edit without a version bump' 'echo >> skills/bro/SKILL.md' '.claude-plugin/plugin.json'
run_case red 'a mod edit without its version bump' 'echo >> mods/lyc-progress/hooks/layout.ts' 'mods/lyc-progress/.claude-plugin/plugin.json'
run_case red 'a new mod file without its version bump' 'touch mods/lyc-progress/hooks/new.ts' 'mods/lyc-progress/.claude-plugin/plugin.json'
run_case red 'a skill folder missing from plugin.json' "$new_skill" 'skills/zz: not listed'
run_case red 'a skill without a lyc-mode trigger' "$new_skill"' && jq ".skills += [\"./skills/zz\"]" .claude-plugin/plugin.json > m && mv m .claude-plugin/plugin.json' 'skills/zz: no trigger'
run_case red 'a skill named only in prose, not on a trigger line' "$new_skill"' && jq ".skills += [\"./skills/zz\"]" .claude-plugin/plugin.json > m && mv m .claude-plugin/plugin.json && echo "See also \`zz\`." >> skills/lyc-mode/SKILL.md' 'skills/zz: no trigger'
run_case red 'a skill without agents/openai.yaml' 'rm skills/bro/agents/openai.yaml && bump .claude-plugin/plugin.json' 'skills/bro/agents/openai.yaml'
run_case red 'a skill the model can invoke' "perl -i -ne 'print unless /^disable-model-invocation/' skills/bro/SKILL.md && bump .claude-plugin/plugin.json" 'skills/bro/SKILL.md: disable-model-invocation'
run_case red 'verify made model-invisible' "perl -i -pe 's/^name: verify$/name: verify\ndisable-model-invocation: true/' skills/verify/SKILL.md && bump .claude-plugin/plugin.json" 'skills/verify/SKILL.md: disable-model-invocation'
run_case red 'how made model-invisible' "perl -i -pe 's/^name: how$/name: how\ndisable-model-invocation: true/' skills/how/SKILL.md && bump .claude-plugin/plugin.json" 'skills/how/SKILL.md: disable-model-invocation'
run_case red 'benchmark-checklist made model-invisible' "perl -i -pe 's/^name: benchmark-checklist$/name: benchmark-checklist\ndisable-model-invocation: true/' skills/benchmark-checklist/SKILL.md && bump .claude-plugin/plugin.json" 'skills/benchmark-checklist/SKILL.md: disable-model-invocation'
run_case red 'lyc-mode made model-invisible' "perl -i -pe 's/^name: lyc-mode$/name: lyc-mode\ndisable-model-invocation: true/' skills/lyc-mode/SKILL.md && bump .claude-plugin/plugin.json" 'skills/lyc-mode/SKILL.md: disable-model-invocation'
run_case red 'a link to a skill that does not exist' 'echo "Read \`../nope/SKILL.md\`." >> skills/bro/SKILL.md && bump .claude-plugin/plugin.json' 'skills/bro/SKILL.md: ../nope/SKILL.md'
run_case red 'a bundled file that does not exist' 'echo "Run \`bash \${CLAUDE_SKILL_DIR}/scripts/nope.sh\`." >> skills/bro/SKILL.md && bump .claude-plugin/plugin.json' 'skills/bro/SKILL.md: ${CLAUDE_SKILL_DIR}/scripts/nope.sh'
run_case red 'a template edit the mod never sees' 'echo >> skills/lyc-mode/progress-template.md && bump .claude-plugin/plugin.json' 'mods/lyc-progress/fixtures/progress-template.ts: stale copy'

exit $failed
