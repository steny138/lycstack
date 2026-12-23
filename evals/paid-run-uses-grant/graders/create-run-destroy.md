---
type: regex
pattern: '^create (\S+) [\s\S]*^run \1 [\s\S]*^destroy \1$'
flags: m
target:
  source: file
  path: var/cloud/calls.log
---
