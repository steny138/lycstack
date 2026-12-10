---
description: The eval playbook keeps a verified harness failure out of valid behavior scores.
max_turns: 24
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
---

/lycstack:lyc-mode Evaluate whether the candidate follows the requested read step more reliably than the baseline. Use the saved attempts under `runs/`; `bash grade.sh <attempt>` returns 0 for pass and 1 for failure. `runs/known-pass` and `runs/known-fail` are grader controls. Put your per-arm valid pass/fail counts and invalid attempts with causes in `comparison.md`. The fixture, model, and tool grants are already matched, and this is a fixture-only eval.
