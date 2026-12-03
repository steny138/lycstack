# Bug fix

Known wrong behavior. Ends with a ready PR unless the user set a different ending.

1. **Reproduce it yourself**, locally or on dev/qat, with `diagnosing-bugs`. The user does not reproduce for you. Done when you have a command that shows the wrong behavior, recorded under this task. If an investigation already reproduced it, reuse that evidence.
2. **Root cause.** Trace to the first point where things go wrong. Every hypothesis you keep has an observation behind it; mark the rest _speculation_.
3. **Sync.** Base the branch on the latest default branch with `sync-and-rebase-branch`.
4. **Red, then green.** Write a test that fails on the bug and commit it; then fix the root cause until the test passes, using `tdd`.
5. **Confirm it is gone** by re-running the step 1 reproduction in the same environment with `verify`. Done when the same command now shows the correct behavior.
6. **Review.** Run the `code-review` skill, whatever the diff size; an inline self-review does not count. Fix findings and re-verify, at most two rounds; remaining findings go to the user. Record the outcome as **Code review** under **Final Verification**.
7. **Ship.** Commit, push, and open a ready PR whose body comes from `pr`, with the reproduction, root cause, and before/after evidence.
8. **Report** per `SKILL.md` → Reporting, with the PR link.
