# Investigation

A question about live data, logs, orders, or why something happened. Read-only from start to finish; ends with a report, no code change and no PR.

1. **Frame the question** as one sentence with a checkable answer, in the progress file's **Goal**.
2. **Gather facts** through read-only access only: logs, traces, read-only database connections, the code, and the project's own investigation tools. Production stays read-only. Record each query and its result under the task it answers as you go.
3. **Find the cause.** Done when the answer to the question is backed by observations, or when the missing data is named precisely (what to look up, where, and why).
4. **Report** per `SKILL.md` → Reporting: the cause, the evidence chain, and the impact.
5. **When a code change would fix it**, ask the user whether to fix. On a yes, switch to `playbooks/bug-fix.md` with the same progress file; its reproduction step can reuse this evidence.
