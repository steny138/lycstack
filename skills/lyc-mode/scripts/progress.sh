#!/usr/bin/env bash
set -u

TEMPLATE="$(cd "$(dirname "$0")/.." && pwd)/progress-template.md"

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

gate() {
  local input cwd file blocked=''
  input=$(cat)
  [ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false')" = true ] && return 0
  cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
  cd "${cwd:-.}" 2>/dev/null || return 0
  checkout || return 0
  while IFS= read -r file; do
    owned_by_checkout "$file" || continue
    [ "$(task_state "$file")" = finished ] && verification_pending "$file" && blocked="$blocked $file"
  done < <(progress_files)
  [ -n "$blocked" ] || return 0
  jq -n --arg files "${blocked# }" '{
    decision: "block",
    reason: ("Every task in " + $files + " is done or n/a, but Final Verification still says pending. Record each acceptance criterion'"'"'s verdict and the code review outcome there, or set the unfinished task back to in-progress or blocked.")
  }'
}

case ${1:-} in
  open) shift; open "$@" ;;
  gate) gate ;;
  *) printf 'usage: progress.sh open <slug> | gate\n' >&2; exit 2 ;;
esac
