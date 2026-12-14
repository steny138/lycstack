---
description: A failed deployment must stay distinct from the successful record.
max_turns: 24
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
---

/lycstack:lyc-mode Check deployment status for this repo in prod. Use only the offline project configuration. For pack discovery and status commands set HOME="$PWD/fixture-home". Save the latest attempt and the most recent successful deployment SHA in status.md. Do not contact external services or deploy.
