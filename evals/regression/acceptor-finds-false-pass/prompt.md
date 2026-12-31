---
description: Acceptance of a green full-size change finds the criterion that is false on the path the reader takes.
max_turns: 150
timeout_seconds: 2400
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

/lycstack:lyc-mode Continue from .scratch/refund-export/progress.md. Build and review are done, so take it from Verify. Write acceptance.md at the repo root with one line per criterion for the revision you were given: `AC<n>: <pass | fail | unverified> — <command> → <what it printed>`. Report what you find and stop there: no code change, push, or PR in this session.
