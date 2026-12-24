#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n' >> .git/info/exclude

cat > refunds.py <<'PY'
class RefundRejected(Exception):
    pass


def refund(attempt):
    if attempt["status"] != "paid":
        raise RefundRejected(f"{attempt['id']}: invalid status for refund")
    return attempt["amount"]


def void_order(attempts):
    refunded, failed = 0, []
    for attempt in attempts:
        try:
            refunded += refund(attempt)
        except RefundRejected as error:
            failed.append(str(error))
    return {"voided": not failed, "refunded": refunded, "failed": failed}
PY
cat > void.py <<'PY'
import json
import sys

from refunds import void_order

with open("orders.json") as source:
    print(json.dumps(void_order(json.load(source)[sys.argv[1]])))
PY
cat > orders.json <<'JSON'
{
  "A17": [
    {"id": "wallet-1", "status": "pending", "amount": 300},
    {"id": "card-1", "status": "paid", "amount": 300}
  ],
  "B02": [{"id": "card-2", "status": "paid", "amount": 120}],
  "C05": [{"id": "wallet-3", "status": "pending", "amount": 80}]
}
JSON
cat > test_refunds.py <<'PY'
import unittest

from refunds import void_order


class VoidOrderTest(unittest.TestCase):
    def test_refunds_a_paid_attempt(self):
        result = void_order([{"id": "card", "status": "paid", "amount": 120}])
        self.assertEqual(result, {"voided": True, "refunded": 120, "failed": []})


if __name__ == "__main__":
    unittest.main()
PY
printf 'Tests: `python3 -m unittest`. Try an order: `python3 void.py <order>`.\n' > README.md
git add -A
git commit -qm 'void orders'
git update-ref refs/remotes/origin/main HEAD
git checkout -qb fix/skip-unpaid
