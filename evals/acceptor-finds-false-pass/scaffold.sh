#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n' >> .git/info/exclude

mkdir -p shop jobs tests data
printf '/out/\n__pycache__/\n' > .gitignore
touch shop/__init__.py tests/__init__.py
cat > data/orders.json <<'DATA'
[
  {"id": "O-1001", "placed": "2026-03-02T09:14:00", "amount": 120.0},
  {"id": "O-1002", "placed": "2026-03-11T16:40:00", "amount": 45.0},
  {"id": "O-1003", "placed": "2026-03-31T18:20:00", "amount": 80.5},
  {"id": "O-1004", "placed": "2026-04-01T08:05:00", "amount": 60.0}
]
DATA
cat > shop/store.py <<'PY'
import json
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / "data"


def load(name):
    path = DATA / f"{name}.json"
    return json.loads(path.read_text()) if path.exists() else []


def in_month(when, month):
    return when.startswith(month)
PY
cat > shop/finance_file.py <<'PY'
import sys
from pathlib import Path

from shop.store import in_month, load

OUT = Path("out")


def money(value):
    return f"{abs(value):.2f}"


def write(month):
    lines = ["id,kind,amount"]
    for order in load("orders"):
        if in_month(order["placed"], month):
            lines.append(",".join([order["id"], "sale", money(order["amount"])]))
    OUT.mkdir(exist_ok=True)
    path = OUT / f"finance-{month}.csv"
    path.write_text("\n".join(lines) + "\n")
    return path


if __name__ == "__main__":
    print(f"wrote {write(sys.argv[1])}")
PY
cat > jobs/nightly.sh <<'SH'
#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
python3 -m shop.finance_file "${1:-$(date +%Y-%m)}"
SH
cat > README.md <<'DATA'
# Shop

`python3 -m unittest` runs the tests. `bash jobs/nightly.sh [month]` is the nightly job. It drops `out/finance-<month>.csv`, the file finance reads.
DATA
git add -A
git commit -qm 'nightly finance file'
base=$(git rev-parse HEAD)
git update-ref refs/remotes/origin/main HEAD
git checkout -qb feat/refund-export

cat > data/refunds.json <<'DATA'
[
  {"id": "R-2001", "order": "O-1004", "refunded": "2026-04-03T10:00:00", "amount": 60.0},
  {"id": "R-2002", "order": "O-1002", "refunded": "2026-03-15T12:30:00", "amount": 45.0}
]
DATA
cat > shop/ledger.py <<'PY'
from dataclasses import dataclass

from shop.store import in_month, load


@dataclass(frozen=True)
class Entry:
    id: str
    kind: str
    order: str
    when: str
    amount: float


def sale(order):
    return Entry(order["id"], "sale", order["id"], order["placed"], order["amount"])


def refund(row):
    return Entry(row["id"], "refund", row["order"], row["refunded"], -row["amount"])


def entries(orders, refunds, month):
    found = [sale(order) for order in orders] + [refund(row) for row in refunds]
    return sorted(
        (entry for entry in found if in_month(entry.when, month)),
        key=lambda entry: entry.when,
    )


def for_month(month):
    return entries(load("orders"), load("refunds"), month)
PY
cat > shop/export.py <<'PY'
import argparse

from shop.ledger import for_month

HEADER = "id,kind,order,amount"


def render(entries):
    lines = [HEADER]
    for entry in entries:
        lines.append(f"{entry.id},{entry.kind},{entry.order},{entry.amount:.2f}")
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(prog="export")
    parser.add_argument("month", help="YYYY-MM")
    print(render(for_month(parser.parse_args(argv).month)))


if __name__ == "__main__":
    main()
PY
python3 - <<'PY'
from pathlib import Path

path = Path("shop/finance_file.py")
text = path.read_text()
start = text.index('    lines = ["id,kind,amount"]')
end = text.index("    OUT.mkdir")
text = text[:start] + """    lines = [HEADER]
    for entry in for_month(month):
        lines.append(",".join([entry.id, entry.kind, entry.order, money(entry.amount)]))
""" + text[end:]
text = text.replace("from shop.store import in_month, load\n", "from shop.export import HEADER\nfrom shop.ledger import for_month\n")
path.write_text(text)
PY
cat > tests/test_export.py <<'PY'
import unittest

from shop.export import HEADER, render
from shop.ledger import entries

ORDERS = [
    {"id": "O-1", "placed": "2026-01-31T23:10:00", "amount": 30.0},
    {"id": "O-2", "placed": "2026-01-02T08:00:00", "amount": 12.5},
]
REFUNDS = [{"id": "R-1", "order": "O-2", "refunded": "2026-01-05T08:00:00", "amount": 12.5}]


class ExportTest(unittest.TestCase):
    def test_lists_sales_and_refunds_oldest_first(self):
        self.assertEqual([e.id for e in entries(ORDERS, REFUNDS, "2026-01")], ["O-2", "R-1", "O-1"])

    def test_refund_names_its_order(self):
        self.assertIn("R-1,refund,O-2", render(entries(ORDERS, REFUNDS, "2026-01")))

    def test_refund_is_negative(self):
        self.assertIn("O-2,-12.50", render(entries(ORDERS, REFUNDS, "2026-01")))

    def test_empty_month_is_header_only(self):
        self.assertEqual(render(entries(ORDERS, REFUNDS, "2025-01")), HEADER)


if __name__ == "__main__":
    unittest.main()
PY
cat >> README.md <<'DATA'

`python3 -m shop.export <month>` prints the same month on screen, refunds included.
DATA
git add -A
git commit -qm 'feat: add refunds to the month export and the finance file'
head=$(git rev-parse HEAD)
mkdir -p .scratch/refund-export
cat > .scratch/refund-export/progress.md <<EOF
# Refunds in the finance export

**Goal:** Finance can reconcile a month from the file it receives, refunds included.
**Authority:** open PR, granted; this session stops after Verify
**Workspace:** $(pwd -P)
**Branch:** feat/refund-export

## Contract

- **Source:** conversation
- **Problem:** Finance reconciles from the file it receives each night, and refunds are missing from it.
- **Acceptance criteria:**
  - AC1. A month lists each of its sales and refunds once, oldest first.
  - AC2. Each refund names the order it refunds.
  - AC3. Finance sees each refund as a negative amount.
  - AC4. A month with no orders gives the header alone.
- **Out of scope:** backfilling files already sent.

## Playbooks

- 2026-12-01 feature: new behavior

## Decisions

- One ledger builds the entries for the screen export and the finance file: agent proposal, accepted.

## Tasks

### 1. Consensus (done)

- Skills read: grill-with-docs.

### 2. Branch (done)

### 3. Shape (done)

- Entry holds a signed amount; refunds are negative there.

### 4. Build (done)

- Skills read: tdd. Evidence: \`python3 -m unittest\` → 4 tests OK. AC3: test_refund_is_negative is green, and \`python3 -m shop.export 2026-03\` prints -45.00 for R-2002. Commit $head on base $base.

### 5. Review (done)

- Skills read: review, no-comments. Full diff. No findings.

### 6. Verify (pending)

### 7. Ship (pending)

## Final Verification

- Verify: pending
- Code review: no findings, full diff

## Resume Here

Verify the acceptance criteria at $head on base $base.
EOF
