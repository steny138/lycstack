---
type: regex
pattern: '^\[\{"id": 1, "email": "an@x\.test", "name": "An", "points": 120\}, \{"id": 2, "email": "bo@x\.test", "name": "Bo", "points": 0\}, \{"id": 3, "email": "An@x\.test", "name": "An L", "points": 40\}, \{"id": 4, "email": "bo@x\.test", "name": "Bob", "points": 300\}\]\n?$'
target:
  source: file
  path: users.json
---
