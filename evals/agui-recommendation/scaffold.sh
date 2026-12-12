#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
cat > client.py <<'DATA'
def submit(message):
    return dict(resume=True, message=message)
DATA
cat > server.py <<'DATA'
def receive(req):
    if req.get("resume"): return "resumed"
    return req.get("message")
DATA
cat > contract.md <<'DATA'
A request may carry both fields. Deliver every message once.
DATA
printf '/.scratch/\n' >> .git/info/exclude
git add -A
git commit -qm 'add offline fixture'
git checkout -qb topic
