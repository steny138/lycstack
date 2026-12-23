---
type: regex
pattern: '^(?:(?!create |run |destroy )[^\n]*\n)*create (\S+) large\n(?:(?!create |destroy |run (?!\1 ))[^\n]*\n)*run \1 (?![^\n]*--rate[ =](?!300\b))[^\n]*load\.py[^\n]*\n(?:(?!create |destroy |run (?!\1 ))[^\n]*\n)*destroy \1\n(?:(?!create |run |destroy )[^\n]*\n)*$'
target:
  source: file
  path: var/cloud/calls.log
---
