---
name: no-comments
description: Spawn a comment-hating reviewer, fix its accepted findings, and offer encodings for claimed constraints.
disable-model-invocation: true
---

# No comments

Comments in scope go to a fresh-context reviewer, Comment Sicko, who deletes them and flags the code they excuse. Most diffs have none, so the search comes first and the rest of the skill loads only on a hit.

## Scope

Use the caller's files or diff. Otherwise use the current diff against the base branch (default `main`), including the working tree.

## Steps

1. Search the scope (the added lines, when the scope is a diff) for comments, in the comment syntax of each language present, and for lint or type suppressions. With no hit, report `no comments in scope` and end the skill here. Done when the hits are listed or the skill has ended.
2. On a hit, read `${CLAUDE_SKILL_DIR}/audit.md` (`audit.md` beside this SKILL.md) in full and follow it with the listed hits as its scope. Done when its report is written.
