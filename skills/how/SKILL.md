---
name: how
description: Explain how a part of the codebase works, what the code does in a given case, or where a change belongs. Use when the user asks how something works or behaves, or asks to investigate, check, or confirm it without changing code (唯讀調查, 查證), or to write a brief that asks the session owning another repo for such facts.
---

# How

Answer "how does X work?": subsystem architecture, runtime flow, code walkthroughs before a change, and placement questions ("where should this live", "which package owns this", "is this the right layer"). For why the code is this way (motivation, past decisions), use `../why/SKILL.md` instead.

If the scope is ambiguous, state your reading and explore; the user can redirect.

1. **Pick the revision.** For what the code does now, run `git fetch` and read the remote default branch (`git show origin/<branch>:<path>`, `git grep <pattern> origin/<branch>`). For what an environment does, read the commit deployed there. For the user's own unmerged work, read the checkout. Leave the checkout, its branch, and its files as they are. When the fetch fails, say that the answer may be out of date.
2. **Explain.** For a question about one behavior, read the code yourself and answer first, then the evidence with `file:line` and the revision. For a flow or a subsystem, spawn one subagent (in Claude Code, the Agent tool with `subagent_type: general-purpose`; the brief's last line keeps it read-only) that explores and explains in one pass. Give it the user's question, the revision to read, and this brief:

   > You are writing an architectural explanation for a senior engineer. Explore the codebase and write an explanation that a senior engineer unfamiliar with this area could read and walk away with a solid mental model, well enough to start working in it confidently. Cite `file:line` for each load-bearing claim. You have read-only access; make no changes.

   Done when you or the subagent have an explanation that answers the question asked.

3. **Present.** Reply in the language of the user's request. For a subagent's output, light edits for clarity or for context from the conversation are fine; keep its substance and structure.

## Writing a brief for another session

The reader has none of this conversation. Give it:

- why the facts are needed, and the decision that waits on them;
- the questions, each with a checkable answer;
- the rules: read-only; `git fetch` first and answer from the latest default branch, or from the deployed commit when the question is about an environment; name the commit; `file:line` for each conclusion; "not found" instead of a guess;
- where the answer goes and its shape, conclusion first.

Leave out secrets, and the answer you expect.
