# <Task title>

Hand-off record for agents. Update it at each task completion, playbook switch, or interruption; a new session starts at **Resume Here**. Never stage or commit this file.

**Goal:** <The outcome in one sentence: what is true, and for whom, when this is done; for an investigation, the question with a checkable answer. Rewrite on a playbook switch.>
**Authority:** <investigate only | fix | open PR> — <the user's words that granted it. Rewrite when the user grants more.>
**Workspace:** <`git rev-parse --show-toplevel` of the worktree this file belongs to>
**Branch:** <branch, or none>

## Contract

<Rewrite on a playbook switch. `n/a: no code change` for an investigation.>

- **Source:** <path to the spec or issue the work follows, or "conversation">
- **Problem:** <who has it and why it matters>
- **Acceptance criteria:**
  - AC1. <one observable sentence: what is true, and where it is seen>
- **Out of scope:** <what this work will not do, or none>

## Playbooks

- <YYYY-MM-DD> <playbook> — <why; on a switch, the user's words that triggered it and the previous Goal, Authority, and Contract>

## Decisions

- <decision> — <reason, or the user's answer; the principle that shaped it, if any>

## Deviations

- <a departure from the agreed plan that changes no scope, behavior, or contract> — <evidence that it is equivalent>

## Tasks

### 1. <Playbook step or task> (<pending | in-progress | done | blocked | n/a: reason>)

- Skills read: <skill names read for this task, or none>
- Files: <paths to create, modify, and test; for a code task>
- Check: `<targeted verification command>`
- Evidence: `<command or query>` → <observed result> (<path to saved output, if any>); commit `<sha>`
- Blocked on: <only when blocked: the evidence, and the exact decision or data needed and from whom>

## Final Verification

- Verify: <pending | n/a: no code change | one line per acceptance criterion:>
  - AC1: <pass | fail | unverified: missing route> — `<command>` → <observed result>
- Code review: <pending | each finding and its resolution (fixing task and commit, or waiver and reason) | n/a: no code change>

## After Completion

<Steps only a human performs (deploy, merge) and the check that follows each; or None.>

## Resume Here

<The single next action, the files to inspect, and the gotchas the next session would hit, specific enough to start without re-reading the session. When a task is blocked, name it.>

## Repos

<Other repos in this task and the path of each one's progress file; omit when single-repo.>
