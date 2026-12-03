# Session pickup

Resuming work another session started. Read the prior trail; do not redo it. A skill named in a step is read in full from `skills/<name>/SKILL.md` and followed.

1. **Locate the trail**: the progress file `.scratch/<task>/progress.md`, the branch and its commits, and, when those are thin, `recall` over this project's transcripts. Parse a long transcript in a subagent and keep the reduced timeline (**guard-the-context-window**).
2. **Reconstruct state**: the branch and worktree, what already landed (`git log`, `git diff` against the base), open tasks, decisions made. The trail is authoritative input; resist re-deriving it.
3. **Diff done against pending** and name the resume point. Do not re-run the prior reproduction or redo completed work.
4. **Verify inherited claims** against the goal on the real artifact (**prove-it-works**). A passing prior self-report is not the proof.
5. **Route** the remaining work to the matching playbook, appending it to the progress file per `SKILL.md` → Playbooks. This playbook ends here; the routed one owns the rest.
