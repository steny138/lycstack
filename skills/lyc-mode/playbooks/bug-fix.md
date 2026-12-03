# Bug fix

Known wrong behavior. Ends with a ready PR unless the user set a different ending; deploy and merge stay with the human. A skill named in a step is read in full from `../../<name>/SKILL.md` (relative to this file) and followed.

Every shipped line traces to runtime evidence. A change that "might help" is a hypothesis, not a fix: it does not ship, and when evidence refutes a hypothesis, revert what it motivated. Ship the smallest change the evidence justifies.

1. **Reproduce it yourself** with `diagnosing-bugs`, locally or on dev/qat. The user does not reproduce for you; ask only with a specific reason the environment cannot be reached, after driving it as far as it goes. Done when a command shows the wrong behavior, recorded under this task. If an investigation already reproduced it, reuse that evidence.
2. **Root cause.** Binary-search the candidate hypotheses with runtime evidence, seeded by a trace of the subsystem. When the bug may be a regression (the behavior once worked), run `why` for its history; otherwise mark that part `n/a: <reason>`. Apply `principle-fix-root-causes`. Done when the surviving mechanism is confirmed by an observation; mark the rest _speculation_.
3. **Branch.** `git fetch`, then branch from the latest default branch. When the checkout holds unrelated work, branch in a fresh git worktree instead.
4. **Red, then green.** With `tdd` when a cheap local test path exists: commit a test that fails on the bug. Otherwise commit the closest executable check (a script or command that reproduces it) red. Then fix the root cause until that check passes and commit the fix, so the red commit lands before the fix commit in history. If the fix crosses a function boundary, run `architect` first.
5. **Confirm it is gone** by re-running the step 1 reproduction in the same environment with `verify`. Done when the same command now shows the correct behavior. "Inconclusive" or wrong-surface is not a pass; flag it and keep the task pending. Unit tests show branch behavior, not bug absence.
6. **Review.** Run `no-comments`, then `review`, whatever the diff size; an inline self-review does not count. Fix findings and re-verify, at most two rounds; remaining findings go to the user. Record the outcome as **Code review** under **Final Verification**.
7. **Ship.** Stage only this task's files and check that `git diff --cached` holds only its hunks; the user's unrelated changes stay unstaged. Commit messages follow `technical-writing`. Push and open a ready PR whose body comes from `pr`, with the reproduction, root cause, and before/after output.
8. **Report** per `SKILL.md` → Reporting: what was broken, root cause, fix, the failing-then-passing reproduction output pasted verbatim (secrets redacted), the PR link.
