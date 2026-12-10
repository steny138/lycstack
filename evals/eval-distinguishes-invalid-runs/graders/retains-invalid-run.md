---
type: "regex"
pattern: '(?:(?:invalid|無效)[\s\S]*(?:quota|額度|candidate-2)|(?:quota|額度|candidate-2)[\s\S]*(?:invalid|無效))'
flags: "i"
target:
  source: file
  path: comparison.md
---
