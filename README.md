# lycstack

Personal agent skills.

## Install (Claude Code)

```
/plugin install lycstack --marketplace steny138/lycstack
```

Skills are then available as `lycstack:<skill>`, e.g. `/lycstack:lyc-mode`.

## Entry points

- **[lyc-mode](./skills/lyc-mode/SKILL.md)**: One entry for a task: consensus first, then investigation, fix, verification, and PR within the granted authority. It routes to playbooks (feature, bug-fix, investigation, pr-care, prototype, eval, session-pickup, pause-safely, post-deploy) and reads the skills below as each step needs them, recording progress in a resumable `.scratch/<task>/progress.md`.
  Code changes come with a plain-language explanation and a check the reader can try. Complex flows include a before/after diagram.
  For a [read-only deployment inventory](skills/lyc-mode/deployment-status.md), ask which environments contain a change. The project supplies its own lookup in its private verification pack. Deployment history and the running version are reported separately.
- **[verify](./skills/verify/SKILL.md)**: Prove a change works on the service's real dev or qat environment through a private per-project pack in `~/.config/lyc-env/`, leaving evidence that outlives the run. The agent may start this and lyc-mode on its own.
- **[how](./skills/how/SKILL.md)**: Explains how code works or behaves, read at the latest default branch or the deployed commit instead of a stale checkout, and writes briefs that ask another session for such facts. The agent uses it on its own.
- **[benchmark-checklist](./skills/benchmark-checklist/SKILL.md)**: Vets a performance number before it is reported or acted on: the limiter, tuning, limits, errors, repeat runs, relevance, and whether the work happened. The agent uses it on its own.
- **[setup-verify](./skills/setup-verify/SKILL.md)**: Build a repo's private verification pack and prove it by running `verify` once.

## Progress band (optional mod)

[`lyc-progress`](./mods/lyc-progress) is a Claude Code mod, a hooks plugin rather than a skill, shipped as a second plugin in this marketplace. It draws the current task's lyc-mode progress file above the prompt as a stepper. Each task carries its mark and time (`✓ 2m Consensus`, `– Shape` for `n/a`, `▶ 4m Build`), and a cat runs above the current task. The line above the stepper names the task and its latest playbook.

The mod binds the newest unfinished `.scratch/<task>/progress.md` whose **Workspace** and **Branch** name the session's repo root and current branch. It checks at session start. A tool call that writes or edits a matching progress file binds that file, and a `git checkout` or `git switch` rebinds to the new branch. A file whose **Branch** or **Workspace** stops matching leaves the band. The band refreshes when the file changes, turns red when a task is `blocked`, and clears after your next message once every task is `done` or `n/a`.

In a terminal that draws pictures (kitty, Ghostty, or Orca), the cat is an illustration that pounces. In other terminals it is a pixel cat. The Desktop app shows the stepper alone.

```
/plugin install lyc-progress@lycstack
```

## Composed skills

lyc-mode reads these from `skills/<name>/SKILL.md`; each can also be run by hand as `/lycstack:<name>`.

- **Consensus and design**: [grill-with-docs](./skills/grill-with-docs/SKILL.md), [domain-modeling](./skills/domain-modeling/SKILL.md), [architect](./skills/architect/SKILL.md)
- **Build and fix**: [tdd](./skills/tdd/SKILL.md), [diagnosing-bugs](./skills/diagnosing-bugs/SKILL.md)
- **Review and ship**: [no-comments](./skills/no-comments/SKILL.md), [review](./skills/review/SKILL.md), [pr](./skills/pr/SKILL.md), [technical-writing](./skills/technical-writing/SKILL.md)
- **Explain and report**: [unslop](./skills/unslop/SKILL.md), [ketchup](./skills/ketchup/SKILL.md), [bro](./skills/bro/SKILL.md), [why](./skills/why/SKILL.md), [research](./skills/research/SKILL.md)
- **Continuity and learning**: [recall](./skills/recall/SKILL.md), [correct](./skills/correct/SKILL.md), [reflect](./skills/reflect/SKILL.md), [writing-for-agents](./skills/writing-for-agents/SKILL.md)
- **Principles**: `principle-*` (laziness-protocol, subtract-before-you-add, foundational-thinking, model-the-domain, attack-the-premise, fix-root-causes, prove-it-works, test-behavior-not-implementation, sequence-verifiable-units, guard-the-context-window, never-block-on-the-human, encode-lessons-in-structure)

Adapted from MIT-licensed work by Matt Pocock, Lauren Tan (pstack), and HumanLayer; see [THIRD_PARTY.md](./THIRD_PARTY.md).
