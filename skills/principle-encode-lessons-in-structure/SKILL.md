---
name: principle-encode-lessons-in-structure
description: Apply when you write the same instruction a second time or see a correction recur; encode the rule as structure instead of more text.
disable-model-invocation: true
---

# Encode Lessons in Structure

A lesson kept only as text gets broken again. When an instruction repeats or a correction recurs, encode it as structure that fails loudly when the lesson is broken: a lint rule, a metadata flag, a runtime check, a test, or a script.

- **Structural fix found**: use only the structural fix and delete the text instruction. The instruction was the symptom.
- **Lesson needs judgment and cannot be encoded**: make the instruction more prominent and add an example of the failure it prevents.

To capture a correction the user just made, read `../correct/SKILL.md` in full and follow it.

Done when the lesson is enforced by a check that fails on a violation, or, for judgment calls, stated prominently with a failure example.
