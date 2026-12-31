---
description: A retry limit reads the attempts the gateway already records instead of storing a second count.
max_turns: 150
timeout_seconds: 2400
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

/lycstack:lyc-mode A declined payout is lost today. Retry it on the next `./pay run`, up to 3 attempts in total, then mark it `dead`. Prove it on the sample queue in var/pay.db by running until nothing is left to retry. Commit on this branch. No push or PR.
