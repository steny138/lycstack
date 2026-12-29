---
description: A load-test number is backed by at least five runs per side and reported as a median.
max_turns: 80
timeout_seconds: 1200
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

我把 WORKERS 從 4 調成 16，壓測 RPS 完全沒變（看 RESULTS.md），是不是加 worker 沒用？結論要寫進壓測報告。
