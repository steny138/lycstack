#!/usr/bin/env bash
# A git repo on branch fix/calc with one bug: add() is off by one.
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.com
cat > calc.py <<'PY'
def add(a, b):
    return a + b + 1
PY
cat > test_calc.py <<'PY'
from calc import add

def test_add():
    assert add(2, 2) == 4
PY
git add -A
git commit -qm "add calc"
git checkout -qb fix/calc
