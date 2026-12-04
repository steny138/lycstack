---
name: research
description: Investigate a question against high-trust primary sources and capture the cited findings as a Markdown file in the repo.
disable-model-invocation: true
---

# research

Hand the research to a **background subagent** (the Agent tool with background execution, or your tool's equivalent) so you keep working while it reads. Where no background agent exists, do it yourself.

Brief the subagent with the question, why it matters, and these steps:

1. Investigate against **primary sources**: official docs, source code, specs, first-party APIs, never a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to one Markdown file, every claim followed by its source (URL, or file path and line).
3. Save it where the repo already keeps such notes, matching the existing convention. With no convention, save it as `.scratch/<task>/research-<topic>.md` and link it from that task's `progress.md` when one exists.
4. Report back the file path and a short answer to the question.

Research is done when the file exists, every claim in it cites a primary source, and you have relayed the answer and the path.
