---
name: why
description: Explain why code works the way it does, from the commits, PRs, and discussions that shaped it, with citations.
disable-model-invocation: true
---

# Why

Answer "why does X work this way", "why did we pick Y", design rationale, regressions, postmortems, and data-backed thresholds. For how it works at runtime, use `../how/SKILL.md` instead.

Answer from the record, not the code. Trace the commits and PR discussions that introduced the target and each later change (`git log -L` or `git log --follow`, `git blame`, `gh pr view <n> --comments`), and widen to other sources (issues, design docs, linked chats) when the trail is thin.

Reply in the language of the user's request. Cite what the authors wrote (commit, PR number, comment), mark each of your own inferences as _inference_, and name what the record leaves unanswered. Done when every claim in the reply carries a citation or an _inference_ mark.
