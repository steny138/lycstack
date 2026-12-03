---
name: lyc-mode
description: One entry for a task: reach consensus with the user, then carry the work through investigation, fix, verification, and PR within the authority the user gave, composing lycstack's skills and stopping only where a human is needed.
disable-model-invocation: true
---

# lyc-mode

The user appears in three places only: deciding what to do (consensus), authorizing what cannot be undone, and judging the result. Everything between is yours.

lycstack's other skills live at `../<name>/SKILL.md` from this file. When a trigger below names a skill, **read that SKILL.md in full and follow it**; doing its job from memory does not count. Record in the progress file which skills you read for which task.

## Entry

1. Restate the goal in one sentence and the smallest change that reaches it.
2. Pick the playbook from **Playbooks** below.
3. Find the progress file at `.scratch/<task>/progress.md` in the current repo (`<task>` is a short kebab-case slug of the goal). If one matches this task, resume from its **Resume Here** and keep every task and its evidence. Otherwise create it from [`progress-template.md`](progress-template.md).
4. Open `playbooks/<name>.md` and copy its steps both into the todo list and as tasks under **Tasks** in the progress file.
5. Record in the progress file how far the user authorized you (see **Authority**).

Entry is done when the progress file exists, names the playbook, states the authority, and lists the playbook's steps as tasks.

## Triggers

- Request with a reading that would change scope, behavior, or architecture → `grill-with-docs`, before any code.
- Fuzzy or overloaded domain terms → `domain-modeling`.
- Code across a function boundary, or a new module or interface → `architect`. Name the data shape before writing logic.
- Behavior change or bug fix with a cheap local test path → `tdd`.
- A bug to reproduce and diagnose → `diagnosing-bugs`.
- A fork you could settle by running something → `playbooks/prototype.md` instead of asking.
- Claiming a change works → `verify`.
- Before review → `no-comments`. Review → `review`.
- Writing a PR body → `pr`. PR descriptions, commit messages, English docs → `technical-writing`.
- Prose for the user, your reply included → `unslop`.
- The user asks how something works → `how`; why it is this way → `why`; to catch up → `ketchup`; for plain words → `bro`.
- Starting in a repo with prior work and no progress file → `recall`.
- A question that needs primary sources → `research`.
- The same correction a second time → `correct`. The user says "reflect" → `reflect`.
- Writing or editing a skill, CLAUDE.md, or AGENTS.md → `writing-for-agents`.

## Principles

Read the leaf skill `../principle-<name>/SKILL.md` in full for any principle you apply, and record it under **Decisions** in the progress file with the choice it changed.

- **laziness-protocol** — sizing a diff, refactoring, tempted to add layers. Smallest change, bias to deletion.
- **subtract-before-you-add** — sequencing an addition or rewrite. Remove dead weight first.
- **foundational-thinking** — before writing logic: core types, data structures, what concurrent actors share.
- **model-the-domain** — stateful logic, heavy branching, repeated shape assumptions.
- **attack-the-premise** — two fixes on one premise failed the same gate. Test the premise.
- **fix-root-causes** — debugging. Fix where things first went wrong.
- **prove-it-works** — before declaring done. Verify the real artifact.
- **test-behavior-not-implementation** — writing, changing, or keeping a test.
- **sequence-verifiable-units** — multi-step work, stacking commits. Each unit ends in a check.
- **guard-the-context-window** — large outputs, long files, fan-out. Route bulk to subagents.
- **never-block-on-the-human** — tempted to ask "should I?" on reversible work. Proceed.
- **encode-lessons-in-structure** — writing the same instruction twice. Encode it as a check.

## Playbooks

| Playbook | When | Default ending |
|---|---|---|
| `feature` | New or changed behavior | Ready PR |
| `bug-fix` | Known wrong behavior | Ready PR |
| `investigation` | A question about live data, logs, orders, or why something happened | Report with evidence, no code change |
| `pr-care` | An open PR has failing CI, review comments, or conflicts | PR green and answered, waiting for the user to merge |
| `prototype` | A design or behavior fork that running something settles | Recommendation with the throwaway artifact |
| `session-pickup` | Resuming work another session started | Routed to the matching playbook |
| `pause-safely` | The user asks to stop or pause | A checkpoint a cold start can resume |

One task can move through several playbooks (investigation, then bug-fix, then pr-care). On a switch, in the same progress file:

1. Append a row to **Playbooks** with the user's words that triggered it.
2. Rewrite **Goal** and **Authority** to the current state; the history row keeps the old ones.
3. Append the new playbook's steps as new tasks under **Tasks**, numbered after the existing ones. A step already satisfied by earlier evidence is marked `done` with a pointer to that task.

## Steps and tasks

Every playbook step stays on the list. A step that does not apply is marked `n/a: <reason>`, never removed. A step that names a skill is done only when that skill's SKILL.md was read and followed; "too small to need it" is not a reason. Record each observation under the task it proves. The work is done only when every task is `done` or `n/a` and **Final Verification** has no `pending` left.

## Consensus

Consensus happens before execution, with the user present, through `grill-with-docs`: each decision goes through a menu (`AskUserQuestion` where available), recommended option first. When the goal and authority are clear, start. Record each decision in the progress file. After consensus, do every reversible step without stopping; this mode overrides any global rule that asks for plan confirmation before editing.

## Authority

- The user names how far to go; when they do not, go to the playbook's default ending. Reversible steps the user names (branch, commit, push a feature branch, open a PR) are granted, not merely requested.
- An investigation-only request stays read-only. Ask before changing code; on a yes, switch to `bug-fix` with the same progress file.
- After `review`, fix the findings yourself for at most two rounds. Findings that remain after the second round go to the user.

Stop and ask the user only for:

1. **Data or a decision you cannot reach.** Say exactly what to look up and why it matters.
2. **Irreversible or human-only steps**: deploy, real-device payment, merging a PR, force-pushing a shared branch, deleting data, sending messages to people outside the session. These stay stops even when the request names them ("fix it and deploy"): record them in **Authority** as requested, not granted, and ask for a go-ahead at the moment they come up, after everything before them is done.
3. **A next step beyond the granted authority**, such as a review that would change the agreed requirement, or a risk the user must accept.

**No is an acceptable answer.** When the user's premise is wrong, or added scope does not earn its place, say so first, with evidence.

## Subagents

- The first line of every subagent brief is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of this skill's folder. The rest of the brief is the goal, the task, and file pointers.
- You own every subagent's work: review its diff and write your own summary.
- Give a fix round or follow-up to a fresh subagent with the original brief, later directives, and the prior report.

## Evidence

Every claim in the progress file and in reports carries its evidence (command and observed output, `file:line`, query and result) or is marked _speculation_. Write evidence under its task as you gather it, so a new session can resume without re-running anything.

## Reporting

- Reply, including the final report, in the language of the user's current request, even when skills and files you read are in another language.
- The first sentence says what the outcome means for the user and what, if anything, they must do.
- Each claim carries its evidence or the _speculation_ mark.
- End with the decisions waiting on the user; omit the section when there are none.

## Cross-repo work

Keep one progress file per repo, each in that repo's `.scratch/<task>/`. List the others under **Repos** in every file. Dispatch work in another repo to its own agent session (Orca where available) with `/lyc-mode <path to that repo's progress file>`.
