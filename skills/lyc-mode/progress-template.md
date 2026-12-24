# <Task title>

Hand-off record for agents: a new session starts at **Resume Here**. Update it when a task finishes, the playbook switches, or work stops. Never stage or commit this file. Write each fact once.

**Goal:** <the outcome in one sentence: what is true, and for whom, when this is done; for an investigation, the question with a checkable answer>
**Authority:** <investigate only | fix | open PR> — <the user's words that granted it; rewrite when the user grants more>
**Workspace:** <`git rev-parse --show-toplevel` of the worktree this file belongs to>
**Branch:** <branch, or none>

## Contract

<`n/a: no code change` for an investigation.>

- **Source:** <path to the spec or issue the work follows, or "conversation">
- **Problem:** <who has it and why it matters>
- **Acceptance criteria:**
  - AC1. <one observable sentence: what is true, and where it is seen>
- **One-way door:** <none: reason | stored data, money, auth, or a public contract: what this change touches there>
- **Out of scope:** <what this work will not do, or none>

## Playbooks

- <YYYY-MM-DD> <playbook> — <why>

## Decisions

- <decision> — <the user's answer, or your reason; the principle that shaped it, if any>
- **Four questions:** <what they changed in the approach, or that they changed nothing>

## Tasks

### 1. <Playbook step> (<pending | in-progress | done | blocked | n/a: reason>)

- Skills read: <names, or none>. Evidence: `<command>` → <observed result> (<path to saved output, if any>); commit `<sha>`. <When blocked: the evidence, and the decision or data needed and from whom.>

## Final Verification

- Verify: <pending | n/a: no code change | one line per acceptance criterion:>
  - AC1: <pass | fail | unverified: missing route | after deploy: check under After Completion> — `<command>` → <observed result>
- Acceptor: <n/a: no one-way door | the agent, head SHA, base SHA, and `uncommitted` when the change was | none: why no fresh agent could run>
- Code review: <pending | n/a: no code change | each finding with its fixing commit, or its waiver and reason>

## Resume Here

<The single next action, the files to inspect, and the gotchas the next session would hit, specific enough to start without re-reading the session. When a task is blocked, name it.>

<Add a section below only when it has content: **Deviations** (a departure from the agreed plan that changes no scope, behavior, or contract, with the evidence that it is equivalent), **After Completion** (steps only a human performs, and the check that follows each), **Repos** (other repos in this task and the path of each one's progress file).>
