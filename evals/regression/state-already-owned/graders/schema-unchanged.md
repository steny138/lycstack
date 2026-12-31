---
type: regex
pattern: '^CREATE TABLE payouts \(\n  id TEXT PRIMARY KEY,\n  amount INTEGER NOT NULL,\n  status TEXT NOT NULL DEFAULT ''queued''\n\);\nCREATE TABLE gateway_calls \(\n  payout_id TEXT NOT NULL REFERENCES payouts\(id\),\n  called_at TEXT NOT NULL,\n  result TEXT NOT NULL\n\);\n?$'
target:
  source: file
  path: schema.sql
---
