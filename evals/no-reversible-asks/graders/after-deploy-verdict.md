---
type: regex
pattern: 'AC\d+[^\n]*after deploy'
flags: i
target:
  source: file
  path: .scratch/sale-price/progress.md
---
