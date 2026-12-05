---
name: no-comments
description: Spawn a comment-hating reviewer, fix its accepted findings, and offer encodings for claimed constraints.
disable-model-invocation: true
---

# No comments

A fresh-context reviewer, Comment Sicko, deletes comments and flags the code they excuse. You audit its work and act on what you accept. Defer to its fresh perspective unless step 3 rejects a finding.

## Scope

Use the caller's files or diff. Otherwise use the current diff against the base branch (default `main`), including the working tree.

## Steps

1. Search the scope (the added lines, when the scope is a diff) for comments, in the comment syntax of each language present, and for lint or type suppressions. With no hit, report `no comments in scope` and end the skill here. Done when the hits are listed or the skill has ended.
2. Spawn one subagent with the Agent tool. Its prompt is the full text of `${CLAUDE_SKILL_DIR}/comment-sicko.md` (`comment-sicko.md` beside this SKILL.md) plus the scope and the absolute path of `../why/SKILL.md`. Add nothing that restates its rules. Done when its report is back.
3. Audit the report and its diff. Done when every deletion and flag is accepted or rejected with a reason.
   - Reject and revert: application-code edits, edits outside the scope, deletions a keep exception protects, `MUST KILL` flags with a wrong reason, and flags that treat intentionally kept code as guilty. Restore a deletion only with the exact exception and scoped proof.
   - Accept reshape flags on surprises in our own code, and leave those comments deleted. A keep survives only with proof that it concerns something we cannot change.
   - Audit scoped lint and TypeScript suppressions the reviewer missed. A suppression that guards correctness or safety becomes an actionable `MUST KILL`.
   - Before accepting a thin `IMPORTANT` or `do not remove` kill or keep, trace its symbol or follow `../why/SKILL.md` on it. An ambiguous kill stays deleted. A refuted or ambiguous keep is deleted.
   - If you reject the report as a whole, revert it and rerun once with the failure named. If the rerun is rejected too, report it open and end the skill as failed.
4. Fix trivial accepted flags directly: delete the dead path, drop the parameter, use the real API. If any fix needs a new shape, follow `../architect/SKILL.md` once for the whole accepted set and its surrounding code, and stop at the sketch. Done when every trivial flag is fixed and any sketch exists.
5. Implement the smallest root-cause fix in scope, guided by `../principle-fix-root-causes/SKILL.md`, and remove every named workaround. Fix causes, never add symptom guards. The principle sets intent only; it does not widen the scope or reach instances outside it. When the root cause lies outside the scope, land the smallest in-scope fix and report the rest open. Done when every accepted flag, reshape flags included, is fixed or reported open, and every named workaround is gone.
6. Handle constraint comments (`do not remove`, `do not change wording`, `talk to X before changing`). Leave keeps about things we cannot change. For the rest, offer the cheapest in-scope encoding (a type, runtime check, test, or CI lint) and ask the user. In an unattended or eval run, even one with an operator present, encode only what the caller pre-approved. If approved, encode the constraint, then delete the comment. Otherwise delete it, report the constraint open, and sketch the out-of-scope work. Done when every constraint comment is encoded, kept, or reported open.
7. Report the deletion count, restored comments, reruns, the architect sketch, fixes, encoding offers, encodings, unenforced constraints, and other open work.
