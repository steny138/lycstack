---
name: lyc-mode
description: One entry for a task: reach consensus with the user, then carry the work through investigation, fix, verification, and PR within the authority the user gave, stopping only where a human is needed.
disable-model-invocation: true
---

# lyc-mode

The user appears in three places only: deciding what to do (consensus), authorizing what cannot be undone, and judging the result. Everything between is yours.

## Entry

1. Restate the goal in one sentence and the smallest change that reaches it.
2. Pick the playbook from the table below.
3. Find the progress file at `.scratch/<task>/progress.md` in the current repo (`<task>` is a short kebab-case slug of the goal). If one matches this task, resume from its **Resume Here** and keep every task and its evidence. Otherwise create it from [`progress-template.md`](progress-template.md).
4. Open `playbooks/<name>.md` and copy its steps both into the todo list and as tasks under **Tasks** in the progress file.
5. Record in the progress file how far the user authorized you (see **Authority**).

Entry is done when the progress file exists, names the playbook, states the authority, and lists the playbook's steps as tasks.

## Playbooks

| Playbook | When | Default ending |
|---|---|---|
| `feature` | New or changed behavior | Ready PR |
| `bug-fix` | Known wrong behavior | Ready PR |
| `investigation` | A question about live data, logs, orders, or why something happened | Report with evidence, no code change |
| `pr-care` | An open PR has failing CI, review comments, or conflicts | PR green and answered, waiting for the user to merge |

One task can move through several playbooks (investigation, then bug-fix, then pr-care). On a switch, in the same progress file:

1. Append a row to **Playbooks** with the user's words that triggered it.
2. Rewrite **Goal** and **Authority** to the current state; the history row keeps the old ones.
3. Append the new playbook's steps as new tasks under **Tasks**, numbered after the existing ones. A step already satisfied by earlier evidence is marked `done` with a pointer to that task.

## Steps and tasks

Every playbook step stays on the list. A step that does not apply is marked `n/a: <reason>`, never removed. Record each observation under the task it proves. The work is done only when every task is `done` or `n/a` and **Final Verification** has no `pending` left.

## Consensus

Consensus happens before execution, with the user present.

- When the request has a reading that would change scope, behavior, or architecture, run `grilling` (and `domain-modeling` when terms are fuzzy) and ask each decision through a menu (`AskUserQuestion` where available), recommended option first.
- When the goal and authority are clear, start.

Record each decision in the progress file. After consensus, do every reversible step without stopping; this mode overrides any global rule that asks for plan confirmation before editing.

## Authority

- The user names how far to go; when they do not, go to the playbook's default ending.
- An investigation-only request stays read-only. Ask before changing code; on a yes, switch to `bug-fix` with the same progress file.
- After code review, fix the findings yourself for at most two rounds. Findings that remain after the second round go to the user.

Stop and ask the user only for:

1. **Data or a decision you cannot reach.** Say exactly what to look up and why it matters.
2. **Irreversible or human-only steps**: deploy, real-device payment, merging a PR, deleting data, sending messages to people outside the session. These stay stops even when the request names them ("fix it and deploy"): record them in **Authority** as requested, not granted, and ask for a go-ahead at the moment they come up, after everything before them is done.
3. **A next step beyond the granted authority**, such as a review that would change the agreed requirement, or a risk the user must accept.

## Principles

- **Run every check you can run.** Hand the user only what you cannot reach, and name the missing access.
- **Prove it works** with real observations through `verify` (tests, then API, then logs, then the database only when a side effect is otherwise invisible). Compiling and green unit tests alone are not proof.
- **Fix root causes**: trace each change back to the first point where things went wrong.
- **Smallest change**: prefer deletion; touch only what the goal needs.
- **No is an acceptable answer**: when the user's premise is wrong, say so first, with evidence.

## Evidence

Every claim in the progress file and in reports carries its evidence (command and observed output, `file:line`, query and result) or is marked _speculation_. Write evidence under its task as you gather it, so a new session can resume without re-running anything.

## Reporting

- Reply, including the final report, in the language of the user's current request, even when skills and files you read are in another language.
- The first sentence says what the outcome means for the user and what, if anything, they must do.
- Each claim carries its evidence or the _speculation_ mark.
- End with the decisions waiting on the user; omit the section when there are none.

## Skills this mode calls

`grilling`, `domain-modeling`, `tdd`, `diagnosing-bugs`, `verify`, `code-review`, `pr`, `sync-and-rebase-branch`. When one is not installed, do its job inline and note that in the report.

## Cross-repo work

Keep one progress file per repo, each in that repo's `.scratch/<task>/`. List the others under **Repos** in every file. Dispatch work in another repo to its own agent session (Orca where available) with `/lyc-mode <path to that repo's progress file>`.
