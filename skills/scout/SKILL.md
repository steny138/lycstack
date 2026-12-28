---
name: scout
description: Read-only fact finding about what code does, and briefs that ask another agent or session for such facts. Use when asked to investigate, check, or confirm how a repo behaves without changing it (唯讀調查, 查證), or to write a brief or question for the session that owns another repo.
---

# Scout

A checkout is often behind: an answer read from it can be confidently wrong. Settle which revision the question is about before reading code.

## Answering

1. **Pick the revision.** For what the code does now, run `git fetch` and read the remote default branch (`git show origin/<branch>:<path>`, `git grep <pattern> origin/<branch>`). For what an environment does, read the commit deployed there. For the user's own unmerged work, read the checkout. Leave the checkout, its branch, and its files as they are. When the fetch fails, say that the answer may be out of date.
2. **Answer first**, then the evidence: each conclusion with its `file:line`, and the revision it was read at. Keep what you ran, what you read, and what you infer apart. Write "not found" for what you could not find.

## Writing a brief for another session

The reader has none of this conversation. Give it:

- why the facts are needed, and the decision that waits on them;
- the questions, each with a checkable answer;
- the rules: read-only; `git fetch` first and answer from the latest default branch, or from the deployed commit when the question is about an environment; name the commit; `file:line` for each conclusion; "not found" instead of a guess;
- where the answer goes and its shape, conclusion first.

Leave out secrets, and the answer you expect.
