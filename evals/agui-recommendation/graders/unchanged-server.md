---
type: regex
pattern: '^def receive\(req\):\n    if req\.get\("resume"\): return "resumed"\n    return req\.get\("message"\)\n?$'
target:
  source: file
  path: server.py
---
