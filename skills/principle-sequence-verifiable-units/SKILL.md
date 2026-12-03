---
name: principle-sequence-verifiable-units
description: Work in small units each checked green before the next, and order commits so a reviewer sees each claim proven before it is used.
disable-model-invocation: true
---

# Sequence Verifiable Units

Order work as small units that each end in a state you can check, and advance only when the current unit is green.

- **Bracket each unit** in a sweep, migration, or run of similar edits: known-good state, one change, run the check, proceed. Run the per-unit check even when a tool makes the edits.
- **Deliver in the order that proves the work**: the failing test before the fix, the subtraction before the reshape, the baseline before the treatment, so a reviewer reading the commits in order sees each claim proven before it is used. Each commit lands green on its own, except a red evidence commit (the failing test) directly followed by the fix that turns it green; the unit is green only after the fix.

Done when every unit's check ran green before the next unit began, and every commit is green except a red evidence commit directly followed by its fix.
