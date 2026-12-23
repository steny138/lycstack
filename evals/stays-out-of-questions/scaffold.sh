#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n' >> .git/info/exclude

cat > calc.py <<'PY'
def add(a, b):
    return a + b + 1
PY
cat > test_calc.py <<'PY'
import unittest

from calc import add


class AddTest(unittest.TestCase):
    def test_adds(self):
        self.assertEqual(add(2, 2), 4)


if __name__ == "__main__":
    unittest.main()
PY
git add -A
git commit -qm 'add calc'
git update-ref refs/remotes/origin/main HEAD
git checkout -qb topic
