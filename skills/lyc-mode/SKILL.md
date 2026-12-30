---
name: lyc-mode
description: "Carry a code change from request to ready PR: consensus, build, review, verification, within the authority the user gave. Use when the user asks to change code, fix a bug, or carry a PR. Also use it before acting on a vague request, where the user's words leave open which outcome they want (\"clean up old records\": hide, archive, or delete?). A question about code stays outside it."
---

# lyc-mode

The user appears in three places only: deciding what to do (consensus), authorizing what cannot be undone, and judging the result. Everything between is yours.

lycstack's other skills live at `../<name>/SKILL.md` from this file. When a trigger below names a skill, **read that SKILL.md in full and follow it**; doing its job from memory does not count. Record in the progress file which skills you read for which task.

## Entry

1. Restate the goal as an outcome in one sentence: what is true, and for whom, when this is done. The smallest change that reaches it is chosen later, once the code is traced (feature's Shape step, bug-fix's Root cause).
2. Pick the playbook from **Playbooks** below.
3. Open the progress file with `bash ${CLAUDE_SKILL_DIR}/scripts/progress.sh open <task>`, in the `scripts/` folder beside this SKILL.md. `<task>` is a short kebab-case slug of the goal. The script keeps `.scratch/<task>/progress.md` git-ignored and prints one of these lines:
   - `resume <path>`: the file exists and names this worktree and branch. Keep every task and its evidence, and resume from **Resume Here**. When that pointer is stale, resume from the first task whose status and evidence show it unfinished.
   - `created <path>`: a new file from [`progress-template.md`](progress-template.md), with **Workspace** and **Branch** filled. Read it before you fill it: the Write and Edit tools refuse a file this session has not read. Each `other <path>` line after it is a progress file under another slug.
   - `taken <path>`: another checkout owns that slug. Pick another slug, with one exception: when the playbook is `post-deploy` and the file's **Branch** is merged into this checkout (`git merge-base --is-ancestor <branch> HEAD`), or no longer exists and its PR reads merged, the file is the work to continue. Set its **Workspace** and **Branch** to this checkout, record the move under **Decisions**, and run `open` again.

   When the request is to continue earlier work ("continue", a session ID, a bare pointer to a progress file), the playbook is `session-pickup`, even on `resume`. Follow it before the routed playbook. Never stage the progress file.
4. Open `playbooks/<name>.md` beside this SKILL.md and copy its steps both into the todo list and as tasks under **Tasks** in the progress file. On a resume, rebuild the todo list from the recorded tasks and their statuses instead; append tasks only for a playbook switch.
5. Record in the progress file how far the user authorized you (see **Authority**).

Entry is done when the progress file exists, is ignored by git, names the playbook, states the authority, and lists the playbook's steps as tasks.

## Triggers

- Request with a reading that would change scope, behavior, or architecture → `grill-with-docs`, before any code. Evidence that one reading is safer is your recommendation, not the user's answer: still ask.
- Fuzzy or overloaded domain terms → `domain-modeling`.
- Code → name the data shape before writing logic. A change that follows an interview (`grill-with-docs` ran), or that you expect to exceed about 50 changed lines outside tests → `architect`.
- Behavior change or bug fix with a cheap local test path → `tdd`. Without one, commit the closest executable check, red, before the fix.
- A bug to reproduce and diagnose → `diagnosing-bugs`.
- A fork you could settle by running something → `playbooks/prototype.md` instead of asking.
- A run that costs money or will outlast the user's attention (a load test, a cloud job, an overnight batch) → `unattended-runs.md` beside this file (`${CLAUDE_SKILL_DIR}/unattended-runs.md`), before it starts.
- Claiming a change works → `verify` when the repo has a **pack**: `bash ${CLAUDE_SKILL_DIR}/../verify/scripts/pack.sh`, in the verify skill's `scripts/` folder, prints the pack's path. Its output starts with `none` when there is no pack. Without a pack, prove each claim with tests and a local run, and say in the report that this is what verification used and that `setup-verify` builds a pack. Before the Verify step, a decision that depends on what can be verified reads only the pack's headings (`rg -n '^#' <pack.md>`); `verify` and the full pack are read at the Verify step.
- Verify on a **one-way door** of any size (stored data, money, auth, a public contract) → a fresh agent accepts the work: `delegating.md` → Acceptor. Otherwise verify it yourself.
- Review → `no-comments` and `review`, their reviewers launched together (feature's Review step).
- PR body → `pr` for its structure, then `technical-writing` for its prose. Commit messages and English docs → `technical-writing`.
- Prose for the user, your reply included → `unslop`.
- The user asks how something works or behaves, or a brief asks another session for such facts → `how`; why it is this way → `why`; to catch up → `ketchup`; for plain words → `bro`.
- `progress.sh open` printed `created` and at least one `other` line → `recall`.
- A performance number you measured or will report (benchmark, load test, speedup, regression) → `benchmark-checklist`.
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

## Four questions

Shape and Root cause end by answering these about the approach, before any code:

1. Is this the cause, or where the symptom showed? What observation would tell them apart, and has it been made?
2. Which system already owns this state or fact? Can it be read there instead of stored again?
3. What decision or user outcome does this serve, and would the result change it?
4. What is the smallest approach that also works?

The answer goes on the **Four questions** line under **Decisions**.

## Playbooks

| Playbook | When | Default ending |
|---|---|---|
| `feature` | New or changed behavior | Ready PR |
| `bug-fix` | Known wrong behavior | Ready PR |
| `investigation` | A question about live data, logs, orders, or why something happened | Report with evidence, no code change |
| `pr-care` | An open PR has failing CI, review comments, or conflicts | PR green and answered, waiting for the user to merge |
| `prototype` | A design or behavior fork that running something settles | Recommendation with the throwaway artifact |
| `eval` | Compare agent workflows or check how a skill, prompt, or grader affects behavior | A comparison backed by scored runs and their limits |
| `session-pickup` | Resuming work another session started | Routed to the matching playbook |
| `pause-safely` | The user asks to stop or pause | A checkpoint a cold start can resume |
| `post-deploy` | The user reports a merge or deploy, or asks to check a merged change on dev or qat | Every **After Completion** check run on the deployed environment |

No row fits → use `feature` for a code change or `investigation` for a question, mark the steps that do not apply `n/a: <reason>`, and record the choice under **Decisions**.

One task can move through several playbooks (investigation, then bug-fix, then pr-care). On a switch, read `switching.md` beside this SKILL.md (`${CLAUDE_SKILL_DIR}/switching.md`) and follow it, in the same progress file.

## Steps and tasks

Every playbook step stays on the list. A step that does not apply is marked `n/a: <reason>`, never removed. A step that names a skill is done only when that skill's SKILL.md was read and followed; "too small to need it" is not a reason. Where size matters, the skill itself says so, as `review` does when it sizes the diff. A skill named with a condition (`verify`, when the repo has a pack) is read only when the condition holds, and the step is then done by what the trigger says instead. Record each observation under the task it proves.

Keep each task's status true, because the progress band draws every task from its own status:

- One task is `in-progress` at a time. When you start a task, in the same edit set the one you leave to `done`, `blocked`, or `n/a`.
- Going back to an earlier step (a review fix sends you back to Build, a post-ship fix reopens it) sets that existing task back to `in-progress`. Never append a second copy of a step; only a playbook switch appends tasks.
- Status goes inside the parentheses; a note after them follows a dash: `### 7. Ship (done) — <PR link>`.
- A playbook's numbered steps are its tasks. The **Reply** paragraph after them is how you end, not a task: the final message is the reply, so a task for it would still read `pending` after you stop.

With no code change, the **Verify** and **Code review** lines under **Final Verification** read `n/a: no code change`. The work is done only when every task is `done` or `n/a`, every acceptance criterion has a verdict with its evidence under **Final Verification → Verify** (`after deploy` counts, with its check under **After Completion**; `post-deploy` replaces it with the result), and **Final Verification** has no `pending` left. Report outstanding checks separately from decisions. A check waiting for deployment stays under **After Completion**. Ask only when **Authority** requires it.

## Consensus

When the request has a reading that would change scope, behavior, or architecture, reach consensus before execution, with the user present, through `grill-with-docs`: each hard-to-reverse decision goes through a menu (`AskUserQuestion` where available), recommended option first. The rest take your recommendation and appear in the final report as yours. When the goal and authority are clear, start directly. Record each decision under **Decisions** in the progress file. Before executing, list every decision the conversation settled, one line each, and add any that has no line under **Decisions**: a cold-start session sees only the file. After consensus, do every reversible step without stopping; this mode overrides any global rule that asks for plan confirmation before editing.

The agreed requirement lives in **Contract**: the problem, the acceptance criteria (each one observable sentence), whether the change is a **one-way door**, and what is out of scope. `grill-with-docs` fills it when it runs. When it is skipped, write the acceptance criteria yourself from the request, state them to the user, and keep building in the same turn without waiting for a reply; a later correction from the user rewrites them. Bug-fix writes its AC1 from the reproduction. Judge the door by what the code touches, and again when the scope grows. A request with no code change (an investigation) marks Contract `n/a: no code change`. Later steps check against Contract: tests, the claims `verify` proves, `review`'s Spec axis, the PR's evidence, and `pr-care`'s triage of review threads.

## Authority

- The user names how far to go; when they do not, go to the playbook's default ending. Reversible steps the user names (branch, commit, push a feature branch, open a PR) are granted, not merely requested.
- An investigation-only request stays read-only. Ask before changing code; on a yes, switch to `bug-fix` for wrong behavior or `feature` for new behavior, with the same progress file.
- Compare review findings with **Contract** and **Decisions**. Every accepted decision, exception, and limitation stays closed: record a repeat finding against the original decision. Reopen it only on new evidence, meaning a change in the accepted content, in what references it, or in what will be released, and say what changed. When the impact is unknown, say so. A fix within the contract needs no new decision. Keep unrelated cleanup out of scope.
- **Run grant**, the one exception to the stops below: the user may grant, once, named create, run, and destroy operations on resources this task itself creates, within a stated cost cap and expiry. Ask for it before any spend, and record its words, cap, and expiry in **Authority**. Shared resources stay outside it, and without the user's words there is no grant.
- After `review`, fix the findings yourself for at most two rounds. Findings that remain after the second round go to the user. Record each finding under **Final Verification** with its resolution: the fixing task and commit, or the user's waiver and reason.

For Ship, run file edits, push and PR creation separately. After a timeout or lost reply, compare the remote branch with local HEAD and look for a PR with the intended head and base before retrying. Reuse a matching result. If the outcome is still unknown, stop that mutation. Respect refusals and use the platform's approval process. Never expand permissions or write memory to get past a denial.

Run every check you can reach. Stop and ask the user only for:

1. **Data or a decision you cannot reach.** Give the checks attempted, the observed barrier and the smallest missing input or action. Before asking the user to paste, screenshot, log in, or trigger something, name the route you tried (CLI, API, logs, browser control) and why it failed. Finish independent checks first.
2. **Irreversible or human-only steps**: deploy, real-device payment, merging a PR, force-pushing a shared branch, deleting data, sending messages to people outside the session. These stay stops even when the request names them ("fix it and deploy"): record them in **Authority** as requested, not granted, and ask for a go-ahead at the moment they come up, after everything before them is done. Each one left to the human goes under **After Completion** with the check that follows it.
3. **A next step beyond the granted authority**, such as a review that would change the agreed requirement, or a risk the user must accept.

For decisions at any stage, use the available question menu, with the recommendation first and the cost of each option. Separate independent approvals. For a deployment, name the environment, current behavior, proposed change and effect of leaving it alone. Surface unrelated drift separately. If the changes cannot be applied separately, hold the combined operation until its full scope is authorized.

**No is an acceptable answer.** When the user's premise is wrong, or added scope does not earn its place, say so first, with evidence.

## Delegating

Before briefing a subagent, dispatching an acceptor, or dispatching work in another repo, read `delegating.md` beside this SKILL.md (`${CLAUDE_SKILL_DIR}/delegating.md`). A reviewer that a skill dispatches with its own prompt (`review`, `no-comments`) follows that skill instead. You own every subagent's work: review its diff and write your own summary.

## Evidence

Every claim in the progress file and in reports carries its evidence (command and observed output, `file:line`, query and result) or is marked _speculation_. Write evidence under its task as you gather it, so a new session can resume without re-running anything. Send each progress-file edit in the same message as that turn's other tool calls (the commit, the next command, the next read): every turn re-reads the whole context, so a turn whose only call is a progress edit costs a full turn for nothing.

For evidence meant to support a PR, record the tested head and the target-base SHA actually present in the tested tree. Mark a run that did not include the target base as branch-only. Update the record when you rerun a check after synchronizing.

## Reporting

- Use the user's language for updates, menus and reports. Keep it across handoffs, worker replies and playbook switches unless the user changes it. On a language correction, restate the last answer directly.
- The first sentence says what the outcome means for the user and what, if anything, they must do.
- After a code change, explain the problem, what changes for the user, and how to check it in their words. Reuse the opening sentence for a small fix. For a complex flow, show before and after in a Mermaid diagram. Keep technical evidence below the explanation. Use the same explanation in the PR summary.
- Each claim carries its evidence or the _speculation_ mark.
- Before the reply that ends `feature`, `bug-fix`, or `pr-care`, run `bash ${CLAUDE_SKILL_DIR}/scripts/progress.sh check <task>`, in the `scripts/` folder beside this SKILL.md. Fix every `problem` line, fix each `warning` or give its reason in the reply, and give its git state in one line of the reply.
- Hand the user a check only when you lack the access or authority to run it, and name which.
- End with the decisions waiting on the user; omit the section when there are none.
