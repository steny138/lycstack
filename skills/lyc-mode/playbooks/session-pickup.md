# Session pickup

Resuming work another session started. Read the prior trail; do not redo it. A skill named in a step is read in full from `../../<name>/SKILL.md` (relative to this file) and followed.

1. **Locate the trail**: a session URL or ID the user supplies, the progress file `.scratch/<task>/progress.md`, the branch and its commits, and, when those are thin, `recall`'s mining steps over this project's transcripts (skip its Classify step, which would route back here). For a session, read its metadata and last messages first, then scan back for the decision points. Parse a long transcript in a subagent and keep the reduced timeline (`principle-guard-the-context-window`).
2. **Reconstruct state**: the branch and worktree, what already landed (`git log`, `git diff` against the base), open tasks, decisions made. The trail is authoritative input; resist re-deriving it.
3. **Diff done against pending** and name the resume point. Do not re-run the prior reproduction or redo completed work.
4. **Verify inherited claims** against the goal on the real artifact (`principle-prove-it-works`). A passing prior self-report is not the proof.
5. **Name the verdict**: continue the execution, ship a finished recommendation, ratify or override a prior conclusion, or postmortem a failed run. Route any remaining work to the matching playbook, appending it to the progress file per `SKILL.md` → Playbooks.
6. **Report** per `SKILL.md` → Reporting: where the prior session stopped, what you inherited and what you redid (ideally nothing), the resume point, and the verdict. This playbook ends here; the routed one owns the rest.
