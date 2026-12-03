# Bug fix

Known wrong behavior. Ends with a ready PR unless the user set a different ending. A skill named in a step is read in full from `skills/<name>/SKILL.md` and followed.

Every shipped line traces to runtime evidence. A change that "might help" is a hypothesis, not a fix; when evidence refutes a hypothesis, revert what it motivated.

1. **Reproduce it yourself** with `diagnosing-bugs`, locally or on dev/qat. The user does not reproduce for you; ask only with a specific reason the environment cannot be reached, after driving it as far as it goes. Done when a command shows the wrong behavior, recorded under this task. If an investigation already reproduced it, reuse that evidence.
2. **Root cause.** Binary-search the candidate hypotheses with runtime evidence, seeded by a trace of the subsystem. When the bug may be a regression (the behavior once worked), run `why` for its history; otherwise mark that part `n/a: <reason>`. Apply **fix-root-causes**. Done when the surviving mechanism is confirmed by an observation; mark the rest _speculation_.
3. **Branch.** `git fetch`, then branch from the latest default branch.
4. **Red, then green.** With `tdd`: commit a test that fails on the bug, then fix the root cause until it passes, so the failing test lands before the fix in history. If the fix crosses a function boundary, run `architect` first.
5. **Confirm it is gone** by re-running the step 1 reproduction in the same environment with `verify`. Done when the same command now shows the correct behavior. Unit tests show branch behavior, not bug absence.
6. **Review.** Run `no-comments`, then `review`, whatever the diff size; an inline self-review does not count. Fix findings and re-verify, at most two rounds; remaining findings go to the user. Record the outcome as **Code review** under **Final Verification**.
7. **Ship.** Push and open a ready PR whose body comes from `pr`, with the reproduction, root cause, and before/after output; commit messages follow `technical-writing`.
8. **Report** per `SKILL.md` → Reporting: what was broken, root cause, fix, failing-then-passing output, the PR link.
