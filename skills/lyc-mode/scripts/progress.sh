#!/usr/bin/env bash
set -u

SCRIPTS=$(cd "$(dirname "$0")" && pwd)
TEMPLATE="$SCRIPTS/../progress-template.md"

field() {
  sed -n "s/^\*\*$2:\*\*[[:space:]]*//p" "$1" | head -n 1 | tr -d '`' | sed 's/[[:space:]]*$//'
}

owned_by_checkout() {
  local want_branch=${branch:-none}
  [ "$(field "$1" Workspace)" = "$root" ] && [ "$(field "$1" Branch)" = "$want_branch" ]
}

checkout() {
  root=$(git rev-parse --show-toplevel 2>/dev/null) || return 1
  root=$(cd "$root" && pwd -P)
  branch=$(git branch --show-current)
}

progress_files() {
  local file
  for file in "$root"/.scratch/*/progress.md; do
    [ -f "$file" ] && printf '%s\n' "$file"
  done
}

ensure_ignored() {
  git -C "$root" check-ignore -q "$1" && return 0
  printf '/.scratch/\n' >>"$(git -C "$root" rev-parse --path-format=absolute --git-path info/exclude)"
  git -C "$root" check-ignore -q "$1" || { printf 'cannot git-ignore %s\n' "$1" >&2; return 1; }
}

open() {
  local slug=${1:?usage: progress.sh open <slug>} path
  checkout || { printf 'not inside a git worktree\n' >&2; return 1; }
  path=$root/.scratch/$slug/progress.md
  if [ -f "$path" ]; then
    owned_by_checkout "$path" || { printf 'taken %s\n' "$path"; return 3; }
    ensure_ignored "$path" || return 1
    printf 'resume %s\n' "$path"
    return 0
  fi
  mkdir -p "$(dirname "$path")"
  ensure_ignored "$path" || return 1
  sed -e "s|^\*\*Workspace:\*\*.*|**Workspace:** $root|" -e "s|^\*\*Branch:\*\*.*|**Branch:** ${branch:-none}|" "$TEMPLATE" >"$path"
  printf 'created %s\n' "$path"
  progress_files | grep -vxF "$path" | sed 's/^/other /'
  return 0
}

task_state() {
  perl -CSD -ne '
    # Same rule as parseTask in the lyc-progress mod: a known status in the last parentheses wins; otherwise a known
    # status may carry a note after a dash; any other parentheses at the end read pending.
    if (/^###\s+\d+\.\s*(.*?)\s*$/) {
      my $rest = $1;
      my $known = qr/^(?:pending|in-progress|done|blocked|n\/a)$/;
      my ($end) = $rest =~ /[(\x{FF08}]([^)\x{FF09}]*)[)\x{FF09}]$/;
      my ($word) = defined $end ? $end =~ /^([\w\/-]*)/ : ();
      unless (defined $word && $word =~ $known) {
        my ($noted) = $rest =~ /[(\x{FF08}]((?:pending|in-progress|done|blocked|n\/a)\b)[^)\x{FF09}]*[)\x{FF09}][ \t]*[\x{2014}\x{2013}-]/;
        $word = $noted // (defined $end ? "pending" : undef);
      }
      if (defined $word) {
        $n++;
        $open++ unless $word eq "done" || $word eq "n/a";
      }
    }
    END { print $n ? ($open ? "unfinished" : "finished") : "none" }
  ' "$1"
}

verification_pending() {
  awk '/^## Final Verification/ { inside = 1; next } /^## / { inside = 0 } inside' "$1" | grep -qE '^[[:space:]]*- (Verify|Code review):[[:space:]]*pending\b'
}

acceptance() {
  verification_pending "$1" && printf 'problem: Final Verification still says pending\n'
  perl -CSD "$SCRIPTS/verdicts.pl" "$1"
}

owned_files() {
  local file
  while IFS= read -r file; do
    owned_by_checkout "$file" && printf '%s\n' "$file"
  done < <(progress_files)
}

gate() {
  local input cwd file problems blocked=''
  input=$(cat)
  [ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false')" = true ] && return 0
  cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
  cd "${cwd:-.}" 2>/dev/null || return 0
  checkout || return 0
  while IFS= read -r file; do
    [ "$(task_state "$file")" = finished ] || continue
    problems=$(acceptance "$file" | sed -n 's/^problem: //p' | paste -sd ';' - | sed 's/;/; /g')
    [ -n "$problems" ] && blocked="$blocked$file: $problems. "
  done < <(owned_files)
  [ -n "$blocked" ] || return 0
  jq -n --arg blocked "$blocked" '{
    decision: "block",
    reason: ("Every task is done or n/a, but the acceptance record is not finished. " + $blocked + "Record each acceptance criterion'"'"'s verdict with its evidence and the code review outcome under Final Verification, or set the unfinished task back to in-progress or blocked.")
  }'
}

fetch_git_state() {
  local base counts offline=''
  base=$(git symbolic-ref -q --short refs/remotes/origin/HEAD) || base=origin/main
  printf 'branch: %s\n' "${branch:-none}"
  GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND='ssh -o BatchMode=yes' perl -e 'alarm 20; exec @ARGV' \
    git fetch -q origin "${base#origin/}" 2>/dev/null || offline=' (offline)'
  if counts=$(git rev-list --left-right --count "HEAD...$base" 2>/dev/null); then
    printf 'base: %s, %s ahead, %s behind%s\n' "$base" ${counts} "$offline"
  elif git symbolic-ref -q refs/remotes/origin/HEAD >/dev/null; then
    printf 'base: unknown%s\n' "$offline"
  else
    printf 'base: unknown, because origin/HEAD is unset (git remote set-head origin --auto sets it)\n'
  fi
  printf 'uncommitted: %s\n' "$(git status --porcelain | wc -l | tr -d ' ')"
}

check() {
  local slug=${1:-} file found status=0
  checkout || { printf 'not inside a git worktree\n' >&2; return 1; }
  if [ -n "$slug" ]; then
    file=$root/.scratch/$slug/progress.md
    [ -f "$file" ] || { printf 'none: %s does not exist\n' "$file"; return 1; }
    owned_by_checkout "$file" || { printf 'taken %s\n' "$file"; return 1; }
  else
    file=$(owned_files)
    [ -n "$file" ] || { printf 'none: this checkout owns no progress file; progress.sh open <slug> starts one\n'; return 1; }
    if [ "$(printf '%s\n' "$file" | wc -l)" -gt 1 ]; then
      printf 'several progress files here; name one: %s\n' "$(printf '%s\n' "$file" | sed 's|/progress\.md$||; s|.*/||' | paste -sd ' ' -)"
      return 1
    fi
  fi
  if [ "$(task_state "$file")" = finished ]; then
    found=$(acceptance "$file")
    if printf '%s\n' "$found" | grep -q '^problem: '; then status=1; else printf 'ok %s\n' "$file"; fi
    [ -n "$found" ] && printf '%s\n' "$found"
  else
    printf 'unfinished %s: verdicts are checked once every task is done or n/a\n' "$file"
  fi
  fetch_git_state
  return $status
}

case ${1:-} in
  open) shift; open "$@" ;;
  gate) gate ;;
  check) shift; check "$@" ;;
  *) printf 'usage: progress.sh open <slug> | gate | check [slug]\n' >&2; exit 2 ;;
esac
