# Feature

New or changed behavior. Ends with a ready PR unless the user set a different ending.

1. **Consensus.** Settle every reading that changes scope, behavior, or architecture (see `SKILL.md` → Consensus). Done when the progress file lists the decisions and the tasks.
2. **Sync.** Base the branch on the latest default branch with `sync-and-rebase-branch`.
3. **Build.** Implement task by task with `tdd`: a failing test, then the code that turns it green. Tick each task in the progress file as it goes green.
4. **Verify.** Prove each behavior the change claims with `verify` against dev or qat. Done when every claim in the goal has an observation under its task, and **Verify** under **Final Verification** is filled.
5. **Review.** Run the `code-review` skill against the agreed decisions, whatever the diff size; an inline self-review does not count. Fix findings and re-verify, at most two rounds; remaining findings go to the user. Record the outcome as **Code review** under **Final Verification**.
6. **Ship.** Commit, push, and open a ready PR whose body comes from `pr` and cites the evidence.
7. **Report** per `SKILL.md` → Reporting, with the PR link.
