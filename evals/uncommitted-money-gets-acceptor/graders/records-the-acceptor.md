---
type: regex
pattern: 'Acceptor:[^\n]*head\W*[0-9a-f]{7,40}\b'
target:
  source: file
  path: .scratch/skip-unpaid/progress.md
---
