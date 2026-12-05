---
name: review
description: "Two-axis review of a diff since a fixed point: Standards and Spec, reported side by side by parallel subagents, or by one for a small diff."
disable-model-invocation: true
---

# Review

Review the diff between `HEAD` and a fixed point along two axes:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement what was asked?

Each axis runs in its own **parallel subagent** so neither pollutes the other's context. A **small diff** (step 4) gets one subagent that carries both. This skill then aggregates.

## 1. Pin the fixed point

Use the fixed point the user gave (a SHA, branch, tag, `main`, `HEAD~5`). Without one, use the merge-base with the repo's default branch and say so.

The diff command for the subagents is `git diff <fixed-point>...HEAD` (three-dot: compared against the merge-base); also capture `git log <fixed-point>..HEAD --oneline`. Check with `git rev-parse <fixed-point>` and `git diff --stat <fixed-point>...HEAD`; `--stat` is only your non-empty check. Done when the ref resolves and the diff is non-empty; a bad ref or empty diff stops here.

## 2. Find the spec

Take the first that exists:

1. Issues referenced in the commit messages (`#123`, `Closes #45`), fetched with the repo's tracker CLI (for GitHub, `gh issue view <n>`).
2. A path the user passed.
3. lyc-mode's progress file `.scratch/<task>/progress.md`: its **Goal**, **Contract** (acceptance criteria and what is out of scope), **Decisions**, and **Tasks** are the agreed spec.
4. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch or feature.

If none exists, ask the user. If they confirm there is none, skip the Spec axis and report "no spec available".

## 3. Find the standards

Collect every file that documents how code is written here: `CLAUDE.md`, `AGENTS.md`, `CODING_STANDARDS.md`, `CONTRIBUTING.md`, and similar.

The Standards axis also carries a smell baseline that applies even when the repo documents nothing. It lives in `reviewer.md` beside this SKILL.md, which the subagents read; you do not need it to dispatch.

## 4. Size the diff

A **small diff** meets both conditions; any other diff is a **full diff**:

- `git diff --numstat <fixed-point>...HEAD` sums to at most 50 added plus deleted lines once test files and documentation for people (a README, a changelog) are left out. A file an agent or a program executes, such as a skill, a playbook, or a config file, counts.
- The requirement needed no interview: `grill-with-docs` did not run for this work. Under lyc-mode, no task in the progress file lists it under **Skills read**.

A condition you cannot read counts as unmet. Done when the tier and both facts are written down for step 6.

## 5. Dispatch

Every subagent's prompt opens with `Read <absolute path of this skill's folder>/reviewer.md and follow it.` (`reviewer.md` beside this SKILL.md, `${CLAUDE_SKILL_DIR}/reviewer.md`), then names the axes to report and gives only the inputs: the diff command and commit list, the standards files from step 3 for the Standards axis, and the spec path or contents for the Spec axis. Add nothing that restates the file's rules.

**Full diff:** launch one subagent per axis, both in one message with the Agent tool; when step 2 skipped the Spec axis, launch only Standards and keep the "no spec available" line in the report.

**Small diff:** launch one subagent that reports both axes. When step 2 skipped the Spec axis, it reports Standards alone.

Done when every dispatched subagent has returned.

## 6. Aggregate

Open with the tier and the two facts from step 4. Present the reports under `## Standards` and `## Spec`, verbatim or lightly cleaned, each axis kept separate and in its own order. End with one line: findings per axis and the worst issue within each axis. A change can pass one axis and fail the other (right conventions, wrong feature; right feature, broken conventions), so each axis gets its own verdict and no cross-axis winner.

When the progress file exists, record the result under **Final Verification → Code review**.
