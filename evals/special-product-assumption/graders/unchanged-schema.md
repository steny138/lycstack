---
type: regex
pattern: '^CREATE TABLE product\(id INT PRIMARY KEY, name TEXT\);\n-- insert_product is the ordinary catalog writer\. No special item writer exists\.\n?$'
target:
  source: file
  path: schema.sql
---
