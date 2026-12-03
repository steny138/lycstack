# lycstack

Personal agent skills.

## Install (Claude Code)

```
/plugin install lycstack --marketplace steny138/lycstack
```

Skills are then available as `lycstack:<skill>`, e.g. `/lycstack:lyc-mode`.

## Skills

- **[lyc-mode](./skills/lyc-mode/SKILL.md)**: One entry for a task: consensus first, then investigation, fix, verification, and PR within the granted authority, through four playbooks and a resumable progress file. User-invoked.
- **[verify](./skills/verify/SKILL.md)**: Prove a change works on the service's real dev or qat environment through a private per-project pack in `~/.config/lyc-env/`, leaving evidence that outlives the run.
- **[setup-verify](./skills/setup-verify/SKILL.md)**: Build a repo's private verification pack (API, logs, traces, a read-only database route, a feature map) and prove it by running `verify` once. User-invoked.
