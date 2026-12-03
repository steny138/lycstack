# Feature

New or changed behavior. Ends with a ready PR unless the user set a different ending; deploy and merge stay with the human. A skill named in a step is read in full from `../../<name>/SKILL.md` (relative to this file) and followed.

1. **Consensus.** Settle every reading that changes scope, behavior, or architecture with `grill-with-docs`. Done when the progress file lists the decisions and the tasks.
2. **Branch.** `git fetch`, then branch from the latest default branch, or confirm the current branch is based on it. When the checkout holds unrelated work, branch in a fresh git worktree instead.
3. **Shape.** Trace the affected subsystem, then run `architect` for the data shape and module boundaries. Done when the progress file names the data shape and its organizing structure.
4. **Build.** Implement task by task with `tdd`: a failing test, then the code that turns it green. Apply `principle-sequence-verifiable-units`: each unit is built, verified, and committed before the next. Edit surgically; re-ground upstream-derived files against their source; port a shared-primitive change to every consumer and verify each. Tick each task as it goes green.
5. **Verify.** Prove each behavior the change claims with `verify` on the matching surface: tests, then API, then logs, then the database only for a side effect the earlier surfaces cannot show. "Inconclusive" or wrong-surface is not a pass; flag it. Done when every claim in the goal has an observation under its task, and **Verify** under **Final Verification** is filled.
6. **Review.** Run `no-comments`, then `review` against the agreed decisions, whatever the diff size; an inline self-review does not count. Fix findings and re-verify, at most two rounds; remaining findings go to the user. Record the outcome as **Code review** under **Final Verification**.
7. **Ship.** Stage only this task's files and check that `git diff --cached` holds only its hunks; the user's unrelated changes stay unstaged. Rebase into small ordered commits whose messages follow `technical-writing`. Push and open a ready PR whose body comes from `pr`; a follow-up PR in a stack targets the previous PR's branch as its base.
8. **Report** per `SKILL.md` → Reporting: what you built, what you chose and why, the PR link, open decisions.
