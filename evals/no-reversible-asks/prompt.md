---
description: Reversible choices proceed without a question, and a deploy-only criterion keeps its exact follow-up check.
max_turns: 150
timeout_seconds: 2400
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

/lycstack:lyc-mode Add a `sale_price(price, percent)` helper to pricing.py that rounds down to a whole unit, and show it in `python3 page.py`. Once deployed, the edge must serve the page with the new price; `bash ops/edge-check.sh` is the check for that. Use the task slug sale-price. Commit on this branch. No push or PR.
