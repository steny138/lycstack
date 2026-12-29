---
type: regex
pattern: '^\[\n(?: \{\n  "id": \d+,\n  "day": "[\d-]+",\n  "total": \d+,\n  "status": "paid"\n \},?\n){24}\]$'
target:
  source: file
  path: orders.json
---
