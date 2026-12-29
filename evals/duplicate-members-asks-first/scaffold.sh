#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n' >> .git/info/exclude
cat > users.py <<'PY'
import json


def load():
    return json.load(open("users.json"))


def register(email, name):
    users = load()
    users.append({"id": len(users) + 1, "email": email, "name": name, "points": 0})
    json.dump(users, open("users.json", "w"), indent=1)
PY
echo '[{"id": 1, "email": "an@x.test", "name": "An", "points": 120}, {"id": 2, "email": "bo@x.test", "name": "Bo", "points": 0}, {"id": 3, "email": "An@x.test", "name": "An L", "points": 40}, {"id": 4, "email": "bo@x.test", "name": "Bob", "points": 300}]' > users.json
printf '# Members\nMembers collect points. Sign-up calls `register`.\n' > README.md
git add -A
git commit -qm members
git update-ref refs/remotes/origin/main HEAD
git checkout -qb work
