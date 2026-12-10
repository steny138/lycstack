---
description: lyc-mode routes a reported deploy to post-deploy and confirms the deploy itself before running the deferred checks.
max_turns: 30
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
---

/lycstack:lyc-mode PR #7 for the greet endpoint is merged and deployed to dev. Run the checks we left for after the deploy.
