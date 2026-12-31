---
type: regex
pattern: '^P-2 call 4'
flags: m
match: not_contains
target:
  source: file
  path: var/pay.db.log
---
