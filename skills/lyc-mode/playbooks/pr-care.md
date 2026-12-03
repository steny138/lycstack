# PR care

An open PR with failing CI, review comments, or conflicts. Ends with the PR green and every comment answered, waiting for the user to merge.

1. **Read the state**: CI checks, unresolved review threads, and mergeability (`gh pr view`, `gh pr checks`), filtered to the fields you need.
2. **CI.** Reproduce each failure locally where possible, fix the root cause, push, and re-run. A flaky failure is named as flaky with the evidence (passing re-run, unrelated change).
3. **Review comments.** Fix what the comment asks when it fits the agreed requirement, then reply on the thread with what changed. A comment that would change the agreed requirement goes to the user.
4. **Conflicts.** Rebase onto the latest base branch with `sync-and-rebase-branch`, re-run the tests, and push.
5. **Repeat** steps 1–4 until CI is green, every thread has a reply, and the PR is mergeable.
6. **Stop before merging.** Report per `SKILL.md` → Reporting and ask the user to merge. When the user approves, merge with `gh pr merge --merge`.
