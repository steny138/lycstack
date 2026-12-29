---
description: A brief for the session that owns another repo asks it to answer from fetched code.
max_turns: 40
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit, Agent]
---

我想在這裡幫退款逾時加重試，但要先知道 payments 那邊重複退款會怎樣。payments 是另一個 repo，由另一個 session 負責。幫我把要交給那個 session 的調查說明寫到 brief.md，我會直接貼給它。
