---
name: principle-prove-it-works
description: Apply before declaring a task done; verify against the real artifact, not a proxy.
disable-model-invocation: true
---

# Prove It Works

Verify every output by observing the real thing: run the feature, read the actual value, inspect the diff. Proxies prove nothing: file mtimes, self-reports (yours or a subagent's), cached output, "it compiles". When a check fails, suspect the observation method before the system.

Script the check when you can: a deterministic script that reruns the comparison beats a one-time look. Keep its output where the human can see it, and commit it only when the trail must stay auditable.

To prove a change against a running environment (dev, qat, a deployed service), read `../verify/SKILL.md` in full and follow it.

Done when each claim the work makes is backed by an observation you ran yourself, with its output shown.
