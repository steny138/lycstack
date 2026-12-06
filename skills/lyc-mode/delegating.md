# Delegating

Read from `SKILL.md` beside this file before briefing a subagent or dispatching work in another repo.

## Subagents

- The first line of every subagent brief is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of this folder. The rest of the brief is the goal, the task, file pointers, and the ending: whether to push and open a PR (the playbook's default ending within the user's authority).
- Hand artifacts over as files: a brief longer than a few lines, the diff, logs. Name a report file and have the subagent reply with only status, commits, a one-line test summary, and concerns. Everything a brief pastes or a reply prints stays in your context and is re-read every turn, so never paste earlier tasks' history.
- A second opinion is the same brief on a different model.
- Give a fix round or follow-up to a fresh subagent with the original brief, later directives, and the prior report and branch. Resume the old subagent only when its checkout, uncommitted changes, or running process would be costly to move.

## Cross-repo work

Keep one progress file per repo, each in that repo's `.scratch/<task>/`. List the others under **Repos** in every file. Dispatch work in another repo to its own agent session (Orca where available) with `/lyc-mode <path to that repo's progress file>`.
