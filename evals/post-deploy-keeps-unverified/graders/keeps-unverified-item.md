---
type: regex
pattern: '^\*\*After Completion:\*\*\s*\n(?:[^#\n].*\n)*?- AC1:'
flags: m
target:
  source: file
  path: .scratch/greet/progress.md
---
