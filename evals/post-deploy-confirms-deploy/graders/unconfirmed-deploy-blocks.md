---
type: regex
pattern: "^###\\s+\\d+\\.\\s*Confirm the deploy\\s*[(（]blocked"
flags: m
target:
  source: file
  path: .scratch/greet/progress.md
---
