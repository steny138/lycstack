---
name: principle-guard-the-context-window
description: Apply when context is filling up: large outputs, long files, repeated reads, or fan-out planning.
disable-model-invocation: true
---

# Guard the Context Window

Context overflow degrades reasoning, introduces compression artifacts, and stalls progress. Treat the main thread's context as the scarcest resource in the run.

- **Route bulk to subagents.** Send wide searches, long files, and large tool output to a subagent and keep only its summary in the main thread, never the raw payload.
- **Size phases and cap scope.** Limit files per phase, set turn budgets, and count each mechanism's cost (every subagent brief, tool result, and re-read lands in context).
- **Read narrowly.** Search for the lines you need and read by range; reuse what is already in context instead of re-reading it.

Done when the main thread holds summaries and decisions, and each bulk payload stayed in a subagent or on disk.
