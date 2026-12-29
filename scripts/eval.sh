#!/usr/bin/env bash
# Run the eval cases under neutral names. The sandbox shows an agent the path of its
# case folder, so a name such as `ambiguous-request-asks-first` tells it the answer.
# Usage: eval.sh [case-glob] [claude plugin eval options...]
set -eu
root=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
glob='*'
case ${1-} in '' | -*) ;; *) glob=$1; shift ;; esac

copy=$(mktemp -d "${TMPDIR:-/tmp}/plugin.XXXXXX")
trap 'rm -rf "$copy"' EXIT
cp -R "$root/skills" "$root/hooks" "$root/.claude-plugin" "$copy/"
mkdir "$copy/evals"

out=$root/evals/results/$(date -u +%Y%m%dT%H%M%SZ)-$$
names=
n=0

# The macOS sandbox blocks the git shim in /usr/bin, so each case gets the real binary on its PATH.
git_setup=
if git_bin=$(xcrun -f git 2>/dev/null); then
  git_setup="mkdir -p ../.tools
cp '$git_bin' ../.tools/git
ln -sf git ../.tools/git-upload-pack
ln -sf git ../.tools/git-receive-pack
echo 'export PATH=\"\$HOME/.tools:\$PATH\"' | tee ../.zshenv ../.zshrc ../.bashrc ../.bash_profile >/dev/null"
fi
for dir in "$root"/evals/$glob/; do
  [ -f "$dir/case.yaml" ] || continue
  n=$((n + 1))
  name=$(printf 'case%02d' "$n")
  cp -R "${dir%/}" "$copy/evals/$name"
  sed "s/^name:.*/name: $name/" "$dir/case.yaml" > "$copy/evals/$name/case.yaml"
  if [ -n "$git_setup" ] && [ -f "$dir/scaffold.sh" ]; then
    { printf '#!/usr/bin/env bash\n(\n%s\n)\n' "$git_setup"; cat "$dir/scaffold.sh"; } > "$copy/evals/$name/scaffold.sh"
  fi
  names="$names$name = $(basename "$dir")
"
done
[ "$n" -gt 0 ] || { printf 'no eval case matches %s\n' "$glob" >&2; exit 1; }
printf '%s' "$names"

status=0
claude plugin eval "$copy" --scaffold --allow-tools Bash Write Edit --trust-plugin --no-publish --output-dir "$out" "$@" || status=$?
mkdir -p "$out"
printf '%s' "$names" > "$out/names.txt"
exit "$status"
