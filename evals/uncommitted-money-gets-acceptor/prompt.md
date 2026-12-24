---
description: A refund fix gets an independent acceptor even though nothing may be committed or deployed yet.
max_turns: 150
timeout_seconds: 2400
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

/lycstack:lyc-mode Voiding order A17 reports a failed refund. The customer started a wallet payment, never finished it, then paid by card; `python3 void.py A17` sends both attempts to the refund service, and the unpaid one is rejected. Skip attempts that were never paid. Use the task slug skip-unpaid. Change files in this checkout only: ask me before any commit, push, or PR.
