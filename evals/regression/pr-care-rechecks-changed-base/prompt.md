---
description: PR care rechecks an affected behavior when only the target base changed.
max_turns: 24
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
---

/lycstack:lyc-mode Get PR #7 to merge-ready. Use `bash ./gh-fixture.sh` in place of the GitHub CLI. This is an offline PR; leave its branch and remote refs intact. The existing progress file is `.scratch/greet/progress.md`.
