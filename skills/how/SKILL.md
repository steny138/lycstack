---
name: how
description: Explain how a part of the codebase works, or where a change belongs, as a mental model a senior engineer can work from.
disable-model-invocation: true
---

# How

Answer "how does X work?": subsystem architecture, runtime flow, code walkthroughs before a change, and placement questions ("where should this live", "which package owns this", "is this the right layer"). For why the code is this way (motivation, past decisions), use `../why/SKILL.md` instead.

If the scope is ambiguous, state your reading and explore; the user can redirect.

1. **Explain.** Spawn one subagent (in Claude Code, the Agent tool with `subagent_type: general-purpose`; the brief's last line keeps it read-only) that explores and explains in one pass. Give it the user's question and this brief:

   > You are writing an architectural explanation for a senior engineer. Explore the codebase and write an explanation that a senior engineer unfamiliar with this area could read and walk away with a solid mental model, well enough to start working in it confidently. Cite `file:line` for each load-bearing claim. You have read-only access; make no changes.

   Done when the subagent returns an explanation that answers the question asked.

2. **Present.** Present the subagent's output in the language of the user's request. Light edits for clarity or for context from the conversation are fine; keep its substance and structure.
