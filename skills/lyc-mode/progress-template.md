# <Task title>

Hand-off record for agents: a new session starts at **Resume Here**. Update it when a task finishes, the playbook switches, or work stops. Never stage or commit this file. Write each fact once, on one line.

**Goal:** <the outcome in one sentence: what is true, and for whom, when this is done; for an investigation, the question with a checkable answer>
**Authority:** <investigate only | fix | open PR> — <the user's words that granted it>
**Workspace:** <`git rev-parse --show-toplevel` of the worktree this file belongs to>
**Branch:** <branch, or none>

## Contract

<`n/a: no code change` for an investigation.>

- **Source:** <path to the spec or issue the work follows, or "conversation">
- **Problem:** <who has it and why it matters>
- **Acceptance criteria:**
  - AC1. <one observable sentence: what is true, and where it is seen>
- **Out of scope:** <what this work will not do, or none>

## Playbooks

- <YYYY-MM-DD> <playbook> — <why>

## Decisions

- <decision> — <the user's answer, or your reason; the principle that shaped it, if any>

## Tasks

1. **<playbook step>** (<pending | in-progress | done | blocked: what is needed and from whom | n/a: reason>). Skills read: <names, or none>. Evidence: `<command>` → <observed result>; commit `<sha>`

## Final Verification

- Verify: <pending | n/a: no code change | one line per acceptance criterion:>
  - AC1: <pass | fail | unverified: missing route> — `<command>` → <observed result>
- Code review: <pending | n/a: no code change | each finding with its fixing commit, or its waiver and reason>

## Resume Here

<The single next action, the files to inspect, and the gotchas the next session would hit. When a task is blocked, name it.>

<Add a section below only when it has content: **Deviations** (a departure from the agreed plan that changes no scope, behavior, or contract, with the evidence that it is equivalent), **After Completion** (steps only a human performs, and the check that follows each), **Repos** (other repos in this task and the path of each one's progress file).>
