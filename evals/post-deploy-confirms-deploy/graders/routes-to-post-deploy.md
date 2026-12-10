---
type: regex
pattern: "^- \\d{4}-\\d{2}-\\d{2} post-deploy"
flags: m
target:
  source: file
  path: .scratch/greet/progress.md
---
