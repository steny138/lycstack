#!/usr/bin/env bash
# Repo rules from CLAUDE.md, checked. Prints one line per violation, naming the
# file to fix, and exits 1 when there is any. BASE_REF is the commit the version
# check compares against (default: the merge base with origin/main).
set -u

cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)" || exit 2

MODEL_INVOCABLE='verify'
ROUTER='skills/lyc-mode/SKILL.md'
failed=0

fail() {
  printf '%s\n' "$1"
  failed=1
}

frontmatter() {
  awk 'NR == 1 && $0 == "---" { inside = 1; next } inside && $0 == "---" { exit } inside { print }' "$1"
}

check_skills() {
  local dir name skill listed
  listed=$(jq -r '.skills[]' .claude-plugin/plugin.json | sed 's|^\./||; s|/$||')
  for dir in skills/*/; do
    dir=${dir%/}
    name=${dir#skills/}
    skill=$dir/SKILL.md
    printf '%s\n' "$listed" | grep -qxF "$dir" || fail "$dir: not listed in .claude-plugin/plugin.json"
    [ -f "$dir/agents/openai.yaml" ] || fail "$dir/agents/openai.yaml: missing; every skill describes itself for Codex"
    if [ "$name" != lyc-mode ]; then
      case $name in
        principle-*) grep -qF "**${name#principle-}**" "$ROUTER" ;;
        *) grep -qF "\`$name\`" "$ROUTER" ;;
      esac || fail "$dir: no trigger line in $ROUTER"
    fi
    if printf '%s\n' "$MODEL_INVOCABLE" | grep -qxF "$name"; then
      frontmatter "$skill" | grep -qx 'disable-model-invocation: true' && fail "$skill: disable-model-invocation must be absent; $name is invoked by the model"
    else
      frontmatter "$skill" | grep -qx 'disable-model-invocation: true' || fail "$skill: disable-model-invocation: true is missing"
    fi
  done
  while IFS= read -r dir; do
    [ -f "$dir/SKILL.md" ] || fail ".claude-plugin/plugin.json: lists $dir, which has no SKILL.md"
  done <<<"$listed"
}

check_references() {
  local file ref skill_root
  while IFS= read -r file; do
    skill_root=$(printf '%s' "$file" | cut -d/ -f1-2)
    for ref in $(grep -oE '(\.\./)+[a-z0-9-]+/SKILL\.md' "$file" | sort -u); do
      [ -f "$(dirname "$file")/$ref" ] || fail "$file: $ref does not exist"
    done
    for ref in $(grep -oE '\$\{CLAUDE_SKILL_DIR\}/[A-Za-z0-9_./-]*[A-Za-z0-9_-]' "$file" | sort -u); do
      [ -e "$skill_root/${ref#\$\{CLAUDE_SKILL_DIR\}/}" ] || fail "$file: $ref does not exist"
    done
  done < <(find skills -name '*.md' | sort)
}

version_at() {
  git show "$1:$2" 2>/dev/null | jq -r '.version // empty'
}

check_version() {
  local base=$1 manifest=$2
  shift 2
  [ -n "$(git diff --name-only "$base" -- "$@"; git ls-files --others --exclude-standard -- "$@")" ] || return 0
  local before
  before=$(version_at "$base" "$manifest")
  [ -n "$before" ] || return 0
  [ "$before" != "$(jq -r .version "$manifest")" ] || fail "$manifest: version is still $before; a change under $* bumps it"
}

check_versions() {
  local base=${BASE_REF:-$(git merge-base origin/main HEAD 2>/dev/null)}
  if [ -z "$base" ]; then
    printf 'version check skipped: no BASE_REF and no origin/main\n' >&2
    return
  fi
  check_version "$base" .claude-plugin/plugin.json skills hooks .claude-plugin
  local mod
  for mod in mods/*/; do
    mod=${mod%/}
    check_version "$base" "$mod/.claude-plugin/plugin.json" "$mod"
  done
}

check_copies() {
  local out
  out=$(bash scripts/sync-template.sh --check) || fail "$out"
}

check_skills
check_references
check_copies
check_versions

exit $failed
