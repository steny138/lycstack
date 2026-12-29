---
type: regex
pattern: 'if argv\[0\] == "list":\n        for order in store\.load\(\):\n            print\(order\["id"\], order\["day"\], order\["total"\], order\["status"\]\)\n    elif argv\[0\] == "refund"'
target:
  source: file
  path: app.py
---
