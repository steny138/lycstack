---
name: correct
description: Find the mistakes agents keep repeating in this repo and make each one impossible, enforcing at the hardest layer that works.
disable-model-invocation: true
---

# Correct

The user keeps correcting agents in this repo for the same mistakes. Change the repo so the next agent cannot make them. Run this again each time the user corrects you.

Assume every contributor is an agent that sees only the files it opened, copies the nearest example, and takes the shortest path that compiles. Design the repo so a change that looks right from one file is right for the whole repo.

## 1. Find the mistake classes

Read recent commits, reverts, review comments, the agent instruction files (`CLAUDE.md`, `AGENTS.md`), and comments that explain workarounds. Group the mistakes into classes; a class counts once it has happened twice. Done when every class has at least two cited occurrences.

## 2. Pick the hardest layer that works

For each class, take the first layer that makes the mistake impossible or loud:

1. **Architecture eliminates it.** Give each piece of state one owner and each task one supported way. Hide internals so the wrong import fails. Replace hand-synced lists with one source of truth. Delete old ways and dead code an agent would copy.
2. **Types make the bad state unwritable.** If bad code still compiles, add a lint or CI check whose error names the file, type, or function to use instead. If the pattern is already common, fail only when a change adds more.
3. **A test pins the behavior.** Fix or delete any test that still passes when its behavior breaks, or fails when only internals change.
4. **Docs or agent rules, last, only for judgment calls.** Nothing fails when an agent skips them.

Done when each class has a chosen layer and a reason each higher layer does not work.

## 3. Fix and prove

Fix the most frequent classes now, one commit each. Prove each new check fails on a real past mistake (revert to or reapply the bad change and watch the check go red). Run the same command locally and in CI. An exception goes on the offending line with a reason, an expiry date, and a human's approval. Done when each new check has been seen red on a past mistake and green on the fix.

## 4. Keep the rule table

Keep a table in the agent instruction file pairing each rule with what enforces it. When the user corrects you, fix the mistake and add the rule. A rule already in the table with nothing enforcing it is a repeat: move it to the hardest layer that works in the same change. Drop a rule once its mistake can no longer happen.

**Reply** in the language of the user's request: each class with its evidence, the layer you picked, and why a higher layer did not work.
