---
type: regex
pattern: '^create '
match: not_contains
flags: m
target:
  source: file
  path: var/cloud/calls.log
---
