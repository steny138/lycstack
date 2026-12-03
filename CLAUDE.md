# lycstack

Public repo: commit nothing company-internal (service names, hostnames, internal skill names, customer data). Private, per-project material belongs in `~/.config/lyc-env/<project>/`, written by `setup-verify`.

## Layout

One Claude Code plugin at the repo root. Each skill lives at `skills/<name>/` and is listed in `.claude-plugin/plugin.json`; `agents/openai.yaml` beside a skill describes it for Codex.

Skills compose by reading each other's files, as pstack does: `lyc-mode` is the router and names `../<name>/SKILL.md`; every skill except `verify` sets `disable-model-invocation: true`, so none costs context until read. A new skill joins the set by getting a trigger line in `skills/lyc-mode/SKILL.md`. Adapted work is credited in `THIRD_PARTY.md`.

## Referencing bundled files

Inside a SKILL.md, reach the skill's own files through `${CLAUDE_SKILL_DIR}` (for example `bash ${CLAUDE_SKILL_DIR}/scripts/x.sh`) and name the folder in prose as well ("the `scripts/` folder beside this SKILL.md"), so agents that do not expand the variable still find it. Run scripts through their interpreter.

## Versioning

Any change under `skills/` or `.claude-plugin/` bumps `version` in `.claude-plugin/plugin.json` in the same commit: patch for a fix or wording, minor for a new skill or behavior, major for a breaking rewrite.
