# Investigation

A question about live data, logs, orders, or why something happened. Read-only from start to finish; ends with a report, no code change and no PR. A skill named in a step is read in full from `../../<name>/SKILL.md` (relative to this file) and followed.

1. **Frame the question** as one sentence with a checkable answer, in the progress file's **Goal**.
2. **Gather facts** through read-only access only: logs, traces, read-only database connections, the code, and the project's own investigation tools. Production stays read-only. For motivation or regression questions, run `why`; for how the code works, `how`. Record each query and its result under the task it answers as you go.
   - For a deployment inventory, follow [deployment status](../deployment-status.md) beside the playbooks directory. Stay in investigation for status alone. Use post-deploy for outstanding acceptance checks.
3. **Find the cause.** Done when the answer is backed by observations, or the missing data is named precisely (what to look up, where, and why).

**Reply** per `SKILL.md` → Reporting, with `unslop` applied: the cause, the evidence chain, and the impact. For a decision between alternatives, a recommendation with a trade-offs table. For an "are we sure?" question, give your direct judgment with the evidence that supports or limits it. Push back when the premise is wrong. When a code change would fix it, ask the user whether to fix. On a yes, switch with the same progress file to `bug-fix.md` (beside this file) for wrong behavior, or to `feature.md` for new behavior; bug-fix's reproduction step can reuse this evidence, and the answer seeds the new **Contract**.
