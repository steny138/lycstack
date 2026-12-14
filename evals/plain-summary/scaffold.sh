#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
echo 'def checkout(cart): return charge(cart)' > checkout.py
echo 'def charge(cart): return bank.pay(cart.total)' > payment.py
echo 'def retry(job): return job()' > queue.py
git add -A
git commit -qm 'initial checkout'
git switch -qc topic
echo 'def checkout(cart): return enqueue(cart.id, cart.total)' > checkout.py
echo 'def retry(order, total): return charge(order, total)' > queue.py
echo 'def charge(order, total): return bank.pay(total, idempotency_key=order)' > payment.py
git add -A
git commit -qm 'queue payments and pass the order number on retries'
