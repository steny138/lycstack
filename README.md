# lycstack

Personal agent skills.

## Install (Claude Code)

```
/plugin install lycstack --marketplace steny138/lycstack
```

Skills are then available as `lycstack:<skill>`, e.g. `/lycstack:lyc-mode`.

## Entry points

- **[lyc-mode](./skills/lyc-mode/SKILL.md)**: One entry for a task: consensus first, then investigation, fix, verification, and PR within the granted authority. It routes to playbooks (feature, bug-fix, investigation, pr-care, prototype, session-pickup, pause-safely) and reads the skills below as each step needs them, recording progress in a resumable `.scratch/<task>/progress.md`.
- **[verify](./skills/verify/SKILL.md)**: Prove a change works on the service's real dev or qat environment through a private per-project pack in `~/.config/lyc-env/`, leaving evidence that outlives the run. The only skill the agent may start on its own.
- **[setup-verify](./skills/setup-verify/SKILL.md)**: Build a repo's private verification pack and prove it by running `verify` once.

## Composed skills

lyc-mode reads these from `skills/<name>/SKILL.md`; each can also be run by hand as `/lycstack:<name>`.

- **Consensus and design**: [grill-with-docs](./skills/grill-with-docs/SKILL.md), [domain-modeling](./skills/domain-modeling/SKILL.md), [architect](./skills/architect/SKILL.md)
- **Build and fix**: [tdd](./skills/tdd/SKILL.md), [diagnosing-bugs](./skills/diagnosing-bugs/SKILL.md)
- **Review and ship**: [no-comments](./skills/no-comments/SKILL.md), [review](./skills/review/SKILL.md), [pr](./skills/pr/SKILL.md), [technical-writing](./skills/technical-writing/SKILL.md)
- **Explain and report**: [unslop](./skills/unslop/SKILL.md), [ketchup](./skills/ketchup/SKILL.md), [bro](./skills/bro/SKILL.md), [how](./skills/how/SKILL.md), [why](./skills/why/SKILL.md), [research](./skills/research/SKILL.md)
- **Continuity and learning**: [recall](./skills/recall/SKILL.md), [correct](./skills/correct/SKILL.md), [reflect](./skills/reflect/SKILL.md), [writing-for-agents](./skills/writing-for-agents/SKILL.md)
- **Principles**: `principle-*` (laziness-protocol, subtract-before-you-add, foundational-thinking, model-the-domain, attack-the-premise, fix-root-causes, prove-it-works, test-behavior-not-implementation, sequence-verifiable-units, guard-the-context-window, never-block-on-the-human, encode-lessons-in-structure)

Adapted from MIT-licensed work by Matt Pocock, Lauren Tan (pstack), and HumanLayer; see [THIRD_PARTY.md](./THIRD_PARTY.md).
