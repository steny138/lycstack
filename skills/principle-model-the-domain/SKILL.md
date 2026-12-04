---
name: principle-model-the-domain
description: Encode domain rules in data structures such as state machines, typed models, and registries instead of scattered conditionals.
disable-model-invocation: true
---

# Model the Domain

Encode the domain in a data structure instead of scattering it across conditionals. The right structure makes invalid states unrepresentable and deletes branches.

Reach for:

- a state machine over scattered booleans or phase checks;
- a typed model over loose parameters;
- a map, registry, or discriminated union over branching spread across files;
- a reducer over ad hoc mutations;
- an index, queue, or normalized collection where the access pattern calls for it.

Keep boring code when the shape is clear, local, and unlikely to grow. Distrust an abstraction that adds indirection without removing branches or invalid states.

**The tell that you skipped this**: a feature that grows an if/else chain by one more branch, or a second boolean that must stay in sync with the first.

When the domain's terms are fuzzy, or the model's shape is a decision worth recording, read `../domain-modeling/SKILL.md` in full and follow it.

Done when every rule that branches across sites or grows with features lives in one structure, and no two flags must be kept in sync by hand; local, stable rules may stay as plain code.
