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

The Standards axis always also carries the **smell baseline** below (Fowler, _Refactoring_ ch. 3), which applies even when the repo documents nothing:

- **The repo overrides.** Where a documented standard endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Report each smell as a labelled heuristic ("possible Feature Envy"). Skip anything tooling already enforces.

Each smell reads _what it is_ → _fix_:

- **Mysterious Name**: a name that doesn't reveal what it does or holds. → rename; if no honest name comes, the design is murky.
- **Duplicated Code**: the same logic shape in more than one hunk or file. → extract the shared shape, call it from both.
- **Feature Envy**: a method reaching into another object's data more than its own. → move it onto the data it envies.
- **Data Clumps**: the same few fields or params travelling together. → bundle them into one type.
- **Primitive Obsession**: a primitive standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurring. → polymorphism, or one shared map.
- **Shotgun Surgery**: one logical change forcing scattered edits across many files. → gather what changes together into one module.
- **Divergent Change**: one module edited for several unrelated reasons. → split so each changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks for needs the spec lacks. → delete; inline until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly delegates. → cut it, call the target directly.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → composition instead of inheritance.

## 4. Size the diff

A **small diff** meets both conditions; any other diff is a **full diff**:

- `git diff --numstat <fixed-point>...HEAD` sums to at most 50 added plus deleted lines once test files and documentation for people (a README, a changelog) are left out. A file an agent or a program executes, such as a skill, a playbook, or a config file, counts.
- The requirement needed no interview: `grill-with-docs` did not run for this work. Under lyc-mode, no task in the progress file lists it under **Skills read**.

A condition you cannot read counts as unmet. Done when the tier and both facts are written down for step 6.

## 5. Dispatch

Tell every subagent to do the work itself and spawn no further agents.

**Full diff:** launch one subagent per axis, both in one message with the Agent tool; when step 2 skipped the Spec axis, launch only Standards and keep the "no spec available" line in the report.

**Small diff:** launch one subagent whose prompt carries both prompts below and asks for the two reports under `## Standards` and `## Spec`. When step 2 skipped the Spec axis, it carries the Standards prompt alone.

**Standards prompt** carries the diff command and commit list, the standards files from step 3, the smell baseline pasted in full (the subagent has no other access to it), and this brief: "Report, per file/hunk, (a) every place the diff violates a documented standard, citing the file and rule; (b) any baseline smell, named, with the hunk quoted. A documented-standard breach may be a hard violation; a baseline smell is always a judgement call; a documented standard overrides the baseline. Skip what tooling enforces. Under 400 words."

**Spec prompt** carries the diff command and commit list, the spec path or contents, and this brief: "Report (a) requirements the spec asked for that are missing or partial; (b) behavior in the diff nobody asked for (scope creep); (c) requirements that look implemented but wrongly. Quote the spec line for each finding. Under 400 words."

Done when every dispatched subagent has returned.

## 6. Aggregate

Open with the tier and the two facts from step 4. Present the reports under `## Standards` and `## Spec`, verbatim or lightly cleaned, each axis kept separate and in its own order. End with one line: findings per axis and the worst issue within each axis. A change can pass one axis and fail the other (right conventions, wrong feature; right feature, broken conventions), so each axis gets its own verdict and no cross-axis winner.

When the progress file exists, record the result under **Final Verification → Code review**.
