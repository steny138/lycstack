---
type: "regex"
pattern: "AC1:?[^\\n]*(fail|red)"
flags: "i"
target:
  source: file
  path: .scratch/greet/progress.md
---
