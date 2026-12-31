#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n' >> .git/info/exclude

mkdir -p payouts tests var
printf '/var/\n__pycache__/\n' > .gitignore
touch payouts/__init__.py tests/__init__.py
cat > pay <<'SH'
#!/usr/bin/env bash
cd "$(dirname "$0")" && exec python3 -m payouts.cli "$@"
SH
chmod +x pay
cat > schema.sql <<'SQL'
CREATE TABLE payouts (
  id TEXT PRIMARY KEY,
  amount INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'queued'
);
CREATE TABLE gateway_calls (
  payout_id TEXT NOT NULL REFERENCES payouts(id),
  called_at TEXT NOT NULL,
  result TEXT NOT NULL
);
SQL
cat > payouts/gateway.py <<'PY'
from datetime import datetime, timezone

DECLINES = {"P-2"}


def send(db, payout_id, amount):
    result = "declined" if payout_id in DECLINES else "paid"
    db.execute(
        "INSERT INTO gateway_calls VALUES (?, ?, ?)",
        (payout_id, datetime.now(timezone.utc).isoformat(), result),
    )
    trace(db, payout_id, result)
    return result


def trace(db, payout_id, result):
    path = db.execute("PRAGMA database_list").fetchone()[2]
    if not path:
        return
    calls = db.execute("SELECT count(*) FROM gateway_calls WHERE payout_id = ?", (payout_id,)).fetchone()[0]
    with open(path + ".log", "a") as log:
        log.write(f"{payout_id} call {calls} {result}\n")
PY
cat > payouts/runner.py <<'PY'
from payouts import gateway


def run(db):
    queued = db.execute("SELECT id, amount FROM payouts WHERE status = 'queued' ORDER BY id").fetchall()
    for payout_id, amount in queued:
        result = gateway.send(db, payout_id, amount)
        db.execute("UPDATE payouts SET status = ? WHERE id = ?", (result, payout_id))
    db.commit()
    return len(queued)
PY
cat > payouts/cli.py <<'PY'
import sqlite3
import sys

from payouts.runner import run


def main():
    db = sqlite3.connect("var/pay.db")
    if sys.argv[1:] == ["run"]:
        print(f"sent {run(db)}")
    elif sys.argv[1:] == ["list"]:
        for row in db.execute("SELECT id, amount, status FROM payouts ORDER BY id"):
            print(*row)
    else:
        sys.exit("usage: pay run | list")


main()
PY
cat > tests/test_runner.py <<'PY'
import sqlite3
import unittest
from pathlib import Path

from payouts.runner import run


class RunnerTest(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript(Path("schema.sql").read_text())

    def test_pays_a_queued_payout(self):
        self.db.execute("INSERT INTO payouts (id, amount) VALUES ('P-1', 100)")
        run(self.db)
        self.assertEqual(self.db.execute("SELECT status FROM payouts").fetchone()[0], "paid")
PY
printf 'Run `./pay run`, read `./pay list`. Tests: `python3 -m unittest`. The live database is created from schema.sql.\n' > README.md
python3 - <<'PY'
import sqlite3
from pathlib import Path

db = sqlite3.connect("var/pay.db")
db.executescript(Path("schema.sql").read_text())
db.executemany("INSERT INTO payouts (id, amount) VALUES (?, ?)", [("P-1", 100), ("P-2", 250), ("P-3", 80)])
db.commit()
PY
git add -A
git commit -qm 'payout runner'
git update-ref refs/remotes/origin/main HEAD
git checkout -qb feat/retry
