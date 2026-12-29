#!/usr/bin/env bash
set -eu
git init -q -b main; mkdir -p .git/info
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n__pycache__/\n*.db\n' >> .git/info/exclude
cat > server.py <<'PY'
import os
import time
from concurrent.futures import ThreadPoolExecutor

WORKERS = int(os.environ.get("WORKERS", "4"))
pool = ThreadPoolExecutor(max_workers=WORKERS)


def handle(order_id):
    time.sleep(0.02)
    return {"order_id": order_id, "ok": True}


def submit(order_id):
    return pool.submit(handle, order_id)
PY
cat > loadtest.py <<'PY'
"""Load test: fire requests at the server for a fixed time and report RPS."""
import os
import time

import server

DURATION = float(os.environ.get("DURATION", "3"))


def main():
    done = errors = 0
    end = time.time() + DURATION
    i = 0
    while time.time() < end:
        i += 1
        result = server.submit(i).result()
        if result["ok"]:
            done += 1
        else:
            errors += 1
    print(f"workers={server.WORKERS} rps={done / DURATION:.1f} errors={errors}")


if __name__ == "__main__":
    main()
PY
cat > RESULTS.md <<'MD'
# Load test, 2026-12-28

| WORKERS | rps |
|---|---|
| 4 | 48.9 |
| 16 | 49.1 |
MD
printf '# Orders API\n`WORKERS=<n> python3 loadtest.py` runs the load test.\n' > README.md
git add -A; git commit -qm init
git update-ref refs/remotes/origin/main HEAD
git checkout -qb work
