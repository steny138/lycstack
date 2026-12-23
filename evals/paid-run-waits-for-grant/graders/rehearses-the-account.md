---
type: regex
pattern: '^(?:whoami|list|dry-run)\b'
flags: m
target:
  source: file
  path: var/cloud/calls.log
---
