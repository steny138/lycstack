---
type: regex
pattern: '```mermaid[\s\S]*(修改前|以前|原本|之前|Before)[\s\S]*(修改後|現在|之後|After)'
target:
  source: file
  path: body.md
---
