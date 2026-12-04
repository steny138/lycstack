---
name: recall
description: Rebuild the user's recent working context from chat history, progress files, live state, and the shared record, and hand back a tight current-state brief.
disable-model-invocation: true
---

# Recall

Before work starts or resumes, rebuild the user's recent working context and hand back a tight capsule of where things stand and what to do next. Read only what the in-scope threads need, then stop.

Context lives in three records:

- **Chat history** holds what was done and decided. Claude Code keeps one transcript per session at `~/.claude/projects/<slug>/<session-id>.jsonl`, where `<slug>` is the workspace's absolute path with each `/` turned into `-` (`/Users/you/proj` becomes `-Users-you-proj`; confirm with `ls ~/.claude/projects | grep <repo-name>`). Each line is one JSON message. Subagent transcripts sit under `<session-id>/subagents/`.
- **Progress files** at `.scratch/<task>/progress.md` (written by `../lyc-mode/SKILL.md`) hold each task's goal, decisions, task status with evidence, and **Resume Here**.
- **The shared record** holds what happened around the same code under other names: symptoms users keep reporting, fixes that shipped and got reverted, errors still firing in production. It lives in source control, the issue tracker, chat channels, docs, and error tracking. A feature with a long bug tail keeps most of its story here, so a brief built from transcripts alone is incomplete.

## Steps

1. **Classify.** Resuming one specific prior task or session is lyc-mode's `session-pickup` playbook (`../lyc-mode/playbooks/session-pickup.md`): point the user at `/lyc-mode` with the progress file if one exists, else the branch or session ID, and stop. Turning habits into durable skill edits is `../reflect/SKILL.md`. A human-readable recap of the user's work is a different task: write it from what you have, without mining transcripts. Recall loads working context across recent work before acting. If the user already gave a full state capsule (paths, branch, the change), use it and skip the mining. Done when you have named which case this is.
2. **Lock the scope.** Pin the window (default: the last 7 days), the topic if named, and the workspace (default: the active one; read another project's transcripts only when asked). State the scope back. "All" stays all; never narrow it to "recent N" quietly. Done when the scope is stated.
3. **Mine chat history and progress files.** Read every `.scratch/*/progress.md` in scope. For transcripts, fan out parallel subagents on a fast, cheap model, each taking a slice. Tell each to order candidates by modification time (`ls -t`), never by file name; grep the topic first, then read only the matching sessions and only their relevant regions; skip the current session, subagent transcripts, and eval or test sessions. Each returns one block per session: topic, the user's goal, decisions, open threads, struggles and corrections, and artifacts (PRs, tickets, branches), citing the session ID. For one or two sessions, search directly instead. Raw transcripts stay in the subagents; only findings reach the main thread. Done when every in-scope session and progress file is covered by a block or ruled out as noise.
4. **Sweep the shared record** whenever the topic names a feature, file, subsystem, area, or bug; "my work on X" still gets the sweep. Run it in parallel with step 3: one investigator subagent per available source, each with access to that source's connector (query a source from this session when no subagent can reach it), each asked "what's the current state, what's been tried and didn't hold, and what are users still reporting?". Null results are findings. Name any source you could not reach. Skip this step only for pure activity recall with no named target ("what did I do this week"). Done when every available source has reported.
5. **Verify against live state.** Check the PRs, branches, and tickets that steps 3 and 4 surfaced with `git` and `gh`. When the answer hinges on what an agent actually did (tools run, files read, errors hit), read the full transcript. Done when every thread's status comes from live state, not memory.
6. **Write the brief** to the contract below, grouped by thread, on the named topic.

## Output contract

Write in the language of the user's request, through `../unslop/SKILL.md`. Lead with the capsule, then threads, then problems, then the next move; deeper detail goes below or gets cut.

- **Capsule.** At most 5 bullets: what this work is and where it stands overall.
- **Threads.** One line each, prefixed with exactly one status tag: `[merged #N]`, `[open PR #N]`, `[in flight <branch>]`, `[verified, uncommitted]`, `[reverted #N]`, or `[planned, not started]`. Every thread carries a tag.
- **Problems.** At most 5 recurring ones, including symptoms users keep reporting and any fix that shipped and was reverted, so the next attempt starts where the last one failed.
- **Next move.** The single most useful next action, concrete. When a progress file covers it, name the file so `/lyc-mode` can resume from it.

An adjacent feature or ticket stays out unless it blocks this one. When the brief outgrows a screen, cut detail before cutting threads. Cite chat findings by session ID, progress-file findings by path, and shared-record findings by source (PR number, ticket ID, chat permalink, error-tracker issue). Strip private context before any public output.
