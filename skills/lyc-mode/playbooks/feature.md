# Feature

New or changed behavior. Ends with a ready PR unless the user set a different ending. A skill named in a step is read in full from `skills/<name>/SKILL.md` and followed.

1. **Consensus.** Settle every reading that changes scope, behavior, or architecture with `grill-with-docs`. Done when the progress file lists the decisions and the tasks.
2. **Branch.** `git fetch`, then branch from the latest default branch, or confirm the current branch is based on it.
3. **Shape.** Trace the affected subsystem, then run `architect` for the data shape and module boundaries. Done when the progress file names the data shape and its organizing structure.
4. **Build.** Implement task by task with `tdd`: a failing test, then the code that turns it green. Apply **sequence-verifiable-units**: each unit is built, verified, and committed before the next. Tick each task as it goes green.
5. **Verify.** Prove each behavior the change claims with `verify` on the matching surface (tests, then API, then logs, then the database). "Inconclusive" or wrong-surface is not a pass; flag it. Done when every claim in the goal has an observation under its task, and **Verify** under **Final Verification** is filled.
6. **Review.** Run `no-comments`, then `review` against the agreed decisions, whatever the diff size; an inline self-review does not count. Fix findings and re-verify, at most two rounds; remaining findings go to the user. Record the outcome as **Code review** under **Final Verification**.
7. **Ship.** Rebase into small ordered commits whose messages follow `technical-writing`. Push and open a ready PR whose body comes from `pr`.
8. **Report** per `SKILL.md` → Reporting: what you built, what you chose and why, the PR link, open decisions.
