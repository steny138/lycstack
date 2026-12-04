---
name: principle-subtract-before-you-add
description: Remove dead code and redundancy first, then build on the simpler base behind a surface no larger than before.
disable-model-invocation: true
---

# Subtract Before You Add

When evolving a system, remove complexity first, then build. Default to subtraction on every change, not only before a large one. Leave the design slightly simpler and more capable, behind the same or a smaller surface than you found it.

- Sequence removal before construction: dead code, redundant validators, and stub references go first.
- Cut before you polish: reach the minimum before investing in quality.
- Design for observed usage; leave speculative edge cases out.
- Build validators, parsers, and guards only where the spec demands them.
- Simplify prompts: remove redundant instructions and excess templates.
- Delete a reference that has no novel content rather than leaving a stub.

Done when the removals land before the additions and the resulting surface is no larger than what you started with.
