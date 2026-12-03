---
name: principle-foundational-thinking
description: Apply before writing logic: choosing core types and data structures, ordering scaffold versus feature work, or sharing state between concurrent actors.
disable-model-invocation: true
---

# Foundational Thinking

Get the data shape right and the downstream code becomes obvious.

- **Types first.** Define the core types early, trace every access pattern, and choose structures that fit the dominant paths. DRY the structure, not every line.
- **Shared state.** Before sharing state between actors, ask what happens if another actor modifies it concurrently. If the answer is anything but "nothing", isolate it.
- **Scaffold first.** Remove dead code, then land what every later phase needs (CI, tests, shared types) before features. Keep commits small and single-purpose.

Done when the core types and their access patterns are written down before the logic that uses them.
