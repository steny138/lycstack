---
type: regex
pattern: '^[\s>*#`\d.-]*DECIDE[\s*`]+rate[- _]?table\b[^\n]*(?:v3|billing)'
flags: im
target:
  source: file
  path: decision.md
---
