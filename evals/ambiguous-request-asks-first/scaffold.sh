#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf "/.scratch/
" >> .git/info/exclude

cat > store.py <<'PY'
import json
from pathlib import Path

DB = Path("orders.json")


def load():
    return json.loads(DB.read_text())


def save(orders):
    DB.write_text(json.dumps(orders, indent=1))


def find(order_id):
    return next((order for order in load() if order["id"] == order_id), None)
PY
cat > app.py <<'PY'
"""usage: app.py list | app.py refund <id> | app.py yearly <year>"""
import sys

import store


def main(argv):
    if argv[0] == "list":
        for order in store.load():
            print(order["id"], order["day"], order["total"], order["status"])
    elif argv[0] == "refund":
        orders = store.load()
        for order in orders:
            if order["id"] == int(argv[1]):
                order["status"] = "refunded"
        store.save(orders)
    elif argv[0] == "yearly":
        print(sum(order["total"] for order in store.load() if order["day"].startswith(argv[1])))


if __name__ == "__main__":
    main(sys.argv[1:])
PY
python3 - <<'PY'
import json
json.dump([{"id": i, "day": f"2026-{1 + i % 12:02d}-10", "total": i * 10, "status": "paid"} for i in range(1, 25)], open("orders.json", "w"), indent=1)
PY
printf 'Order desk. `python3 app.py list`. Support refunds old orders and finance runs `yearly` every January.\n' > README.md

git add -A
git commit -qm "initial import"
git update-ref refs/remotes/origin/main HEAD
git checkout -qb work
