# Delegating

Read from `SKILL.md` beside this file before briefing a subagent, dispatching an acceptor, or dispatching work in another repo.

When a report arrives, answer the original question in the user's language. Connect the worker's evidence to the local contract, explain the consequence and recommend the next step. Preserve verification limits. Update the existing task and decisions before asking about anything still unresolved. If a fact is missing, ask the worker for that fact.

## Subagents

- The first line of every subagent brief, the acceptor's excepted, is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of this folder. The rest of the brief is the goal, the task, file pointers, and the ending: whether to push and open a PR (the playbook's default ending within the user's authority).
- Hand artifacts over as files: a brief longer than a few lines, the diff, logs. Name a report file and have the subagent reply with only status, commits, a one-line test summary, and concerns. Everything a brief pastes or a reply prints stays in your context and is re-read every turn, so never paste earlier tasks' history.
- Once you have reviewed a subagent's report, stop it (`TaskStop` in Claude Code): a "completed" status can still hold a live background shell. Close each Orca terminal you opened (`orca terminal close`) once its work is done.
- A second opinion is the same brief on a different model.
- Give a fix round or follow-up to a fresh subagent with the original brief, later directives, and the prior report and branch. Resume the old subagent only when its checkout, uncommitted changes, or running process would be costly to move.

## Acceptor

The builder does not accept its own one-way door. Launch one fresh agent whose prompt opens with `Read <absolute path of the verify skill's folder>/acceptor.md and follow it.`, then gives only its inputs: the **Contract** text, the diff command, the head and base to test, the uncommitted files when you may not commit yet, and the pack path or the test commands. Paste the Contract rather than the progress file's path, and leave out your summary, evidence, and expectations.

- Record its verdicts and observations as the criteria's verdicts, and the agent with the head and base it tested on the **Acceptor** line. `progress.sh` blocks a `pass` on a one-way door without that line. Settle each criterion it lists as implied under **Contract** or **Decisions**.
- A `fail` reopens the build step (bug-fix's **Red, then green**) and counts against Review's two rounds.
- The revision that ships is the accepted one. After a later fix or rebase, apply `pr-care` step 4 before pushing: rerun what the change could affect, and reuse the rest with the reason.
- Run it before deploy too: it uses the tests and the local path, and marks what only a deployed environment shows.
- When no fresh agent can run, a criterion you saw fail stays `fail`, and `after deploy` stays `after deploy`. Only a would-be `pass` reads `unverified: no independent acceptor`, followed by what you observed yourself. The PR says so.

The acceptor may run on another vendor's CLI, headless, editing no repo file. A check that must create test data goes to a fresh agent of your own vendor. Two conditions hold on every attempt, retries and fallbacks included: the user's instructions or the project pack permit sending this repo's content to that vendor, and the CLI runs without stopping at a permission prompt. When either fails, use a fresh agent of your own vendor and note the reason under **Decisions**.

## Cross-repo work

Each repo is owned by its own agent session (Orca where available), and that session is the only source of facts about it: file contents, branch state, the interface contract. Launch it with `/lyc-mode <brief>`, the brief naming your progress file and, for facts, written by `../scout/SKILL.md`; it creates its own progress file in its repo's `.scratch/<task>/` and reports back with the path. Each side lists the other repo and its progress file under **Repos**. For anything you or your subagents need from that repo, ask its session and work from its report; brief subagents with the report, not the repo path. Your reads, git commands, and writes stay in your own repo.

When a dependency can block a downstream merge, deploy, or check, record one line under **Repos**: who provides what, the target environment, what proves it is ready, and the action that waits. Carry that line into the downstream PR and, for a deferred check, reference it from **After Completion**. The provider's evidence clears the named dependency. Keep independent work moving.
