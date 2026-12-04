---
name: domain-modeling
description: "Build and sharpen a project's domain model: challenge terms, probe edge cases, and keep GLOSSARY.md and ADRs current as decisions crystallise."
disable-model-invocation: true
---

# Domain Modeling

The active discipline of changing the domain model while you design: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. Reading `GLOSSARY.md` for vocabulary is a habit any skill has; this skill is for changing the model.

## File structure

A single-context repo keeps one `GLOSSARY.md` at the root and ADRs in `docs/adr/`.

A `GLOSSARY-MAP.md` at the root means multiple contexts: read it to find where each context's `GLOSSARY.md` and `docs/adr/` live. Root `docs/adr/` holds system-wide decisions; a context's own `docs/adr/` holds decisions local to it. Infer which context the topic belongs to; ask when it is unclear.

Create files lazily: `GLOSSARY.md` when the first term is resolved, `docs/adr/` when the first ADR is accepted.

## During the session

- **Challenge against the glossary.** When the user's term conflicts with `GLOSSARY.md`, call it out at once: "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"
- **Sharpen fuzzy language.** When a term is vague or overloaded, propose a precise canonical one: "By 'account', do you mean the Customer or the User? Those are different things."
- **Probe with concrete scenarios.** When relationships between concepts come up, invent specific edge-case scenarios that force the boundaries to be precise.
- **Cross-reference with code.** When the user states how something works, check the code. Surface any contradiction: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

Each challenge ends with the term resolved or the contradiction answered.

## Update GLOSSARY.md inline

Write each resolved term into `GLOSSARY.md` the moment it resolves, in the format of `GLOSSARY-FORMAT.md` beside this SKILL.md (`${CLAUDE_SKILL_DIR}/GLOSSARY-FORMAT.md`).

`GLOSSARY.md` holds domain language only: definitions of what things are. Implementation decisions, specs, and notes belong elsewhere (ADRs, the progress file, the code).

## Offer ADRs sparingly

Offer an ADR only when all three hold:

1. **Hard to reverse**: changing your mind later costs something meaningful.
2. **Surprising without context**: a future reader will wonder why it was done this way.
3. **A real trade-off**: there were genuine alternatives, and one was picked for specific reasons.

When any one is missing, skip the ADR. When the user accepts one, write it in the format of `ADR-FORMAT.md` beside this SKILL.md (`${CLAUDE_SKILL_DIR}/ADR-FORMAT.md`), which also lists the kinds of decision that typically qualify.
