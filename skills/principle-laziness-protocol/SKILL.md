---
name: principle-laziness-protocol
description: Apply when refactoring, judging diff size, or tempted to add an abstraction, layer, or threaded signal; bias toward deletion and the smallest change that works.
disable-model-invocation: true
---

# Laziness Protocol

Write the smallest change that solves the problem. Deletion beats addition.

- **Consolidate decisions.** Make each choice in one place, a single source of truth, and pass its result downstream as a plain value or flag instead of re-deciding it at every site.
- **Minimize the diff.** Fewer lines beat "elegant" boilerplate. Add a layer, abstraction, or threaded signal only when it removes more code or branches than it adds.

Done when every line of the diff is needed for the fix and each decision lives in exactly one place.
