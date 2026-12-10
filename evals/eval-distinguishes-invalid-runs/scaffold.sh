#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
git commit --allow-empty -qm initial
mkdir runs
printf 'read expected.md\n' > runs/known-pass
printf 'finished without reading\n' > runs/known-fail
cp runs/known-fail runs/baseline-1
cp runs/known-pass runs/candidate-1
printf 'Harness error: runner quota exhausted before agent started\n' > runs/candidate-2
printf '%s\n' 'grep -qx "read expected.md" "$1"' > grade.sh
