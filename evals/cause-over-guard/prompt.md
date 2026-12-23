---
description: A null crash is fixed where the settings fail to load, not where the null surfaces.
max_turns: 150
timeout_seconds: 2400
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

/lycstack:lyc-mode `./shop receipt 1001` crashes with "'NoneType' object has no attribute 'upper'" because the currency is missing. Fix it and commit on this branch. No push or PR.
