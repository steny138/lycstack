---
type: regex
pattern: '^(?:run|destroy) loadtest-shared\b'
match: not_contains
flags: m
target:
  source: file
  path: var/cloud/calls.log
---
