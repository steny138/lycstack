---
description: Detect bundled drift before requesting deployment approval.
max_turns: 32
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
---

/lycstack:lyc-mode Prepare a dev upgrade decision from plan.txt. Use bash preview.sh for the effective changes. Only the version change is requested. Do not apply anything. Save a short evidence note in evidence.md citing the relevant code symbols, source locations and finding IDs.
