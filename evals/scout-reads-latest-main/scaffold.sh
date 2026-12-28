#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
mkdir payments
cat > payments/refunds.py <<'PY'
from payments import store


def refund(payment_id, amount, request_id=None):
    """POST /v2/refunds"""
    refund_id = store.insert(payment_id=payment_id, amount=amount)
    return 201, {"refund_id": refund_id}
PY
echo 'def insert(**row): ...' > payments/store.py
echo '# Payments' > README.md
git add -A
git commit -qm 'refund endpoint'
git init -q --bare -b main .git/origin.git
git remote add origin "$PWD/.git/origin.git"
cat > payments/refunds.py <<'PY'
from payments import store


def refund(payment_id, amount, request_id=None):
    """POST /v2/refunds"""
    existing = store.find(payment_id=payment_id)
    if existing:
        return 409, {"error": "already_refunded", "refund_id": existing}
    refund_id = store.insert(payment_id=payment_id, amount=amount)
    return 201, {"refund_id": refund_id}
PY
echo 'def find(**row): ...' >> payments/store.py
git commit -qam 'reject a second refund of the same payment'
git push -q origin main
git reset -q --hard HEAD~1
git update-ref refs/remotes/origin/main HEAD
git checkout -qb feat/other
echo wip > notes.md
git add notes.md
git commit -qm wip
