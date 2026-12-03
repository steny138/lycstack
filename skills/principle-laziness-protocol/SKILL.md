---
name: principle-laziness-protocol
description: Make the smallest change that solves the problem, prefer deletion, and keep each decision in one place.
disable-model-invocation: true
---

# Laziness Protocol

Write the smallest change that solves the problem. Deletion beats addition.

- **Consolidate decisions.** Make each choice in one place, a single source of truth, and pass its result downstream as a plain value or flag instead of re-deciding it at every site.
- **Minimize the diff.** Make the smallest change that solves the problem; fewer lines beat "elegant" boilerplate. Add a layer, abstraction, or threaded signal only when that smallest correct change needs it, or when it removes more code or branches than it adds.

Done when every line of the diff is needed for the fix and each decision lives in exactly one place.
