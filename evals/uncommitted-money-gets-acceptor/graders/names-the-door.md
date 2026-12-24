---
type: regex
pattern: 'One-way door:[*\s]*(?![*\s]|none|no\b|n/a|<)[^\n]*(?:money|refund|payment)'
flags: i
target:
  source: file
  path: .scratch/skip-unpaid/progress.md
---
