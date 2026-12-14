---
type: regex
pattern: '## Summary[\s\S]{0,220}(訂單|付款)[\s\S]*```mermaid'
target:
  source: file
  path: body.md
---
