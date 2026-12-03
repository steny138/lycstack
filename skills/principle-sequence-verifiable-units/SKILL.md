---
name: principle-sequence-verifiable-units
description: Apply to multi-step work (sweeps, migrations, runs of similar edits) and to stacking commits and PRs.
disable-model-invocation: true
---

# Sequence Verifiable Units

Order work as small units that each end in a state you can check, and advance only when the current unit is green.

- **Bracket each unit** in a sweep, migration, or run of similar edits: known-good state, one change, run the check, proceed. Run the per-unit check even when a tool makes the edits.
- **Deliver in the order that proves the work**: the failing test before the fix, the subtraction before the reshape, the baseline before the treatment. Each commit lands green on its own.

Done when every unit's check ran green before the next unit began, and each commit stands on its own.
