# lycstack

Public repo: commit nothing company-internal (service names, hostnames, internal skill names, customer data). Private, per-project material belongs in `~/.config/lyc-env/<project>/`, written by `setup-verify`.

## Layout

Two kinds of Claude Code plugin, each listed in `.claude-plugin/marketplace.json`:

- The skills plugin at the repo root. Each skill lives at `skills/<name>/` and is listed in `.claude-plugin/plugin.json`; `agents/openai.yaml` beside a skill describes it for Codex. Its `hooks/hooks.json` adds a Stop hook that runs `skills/lyc-mode/scripts/progress.sh gate`.
- Mods at `mods/<name>/`: hooks plugins that change Claude Code's interface. Each has its own `.claude-plugin/plugin.json` and is checked with `claude plugin validate mods/<name>` and `claude plugin test mods/<name>`.

Skills compose by reading each other's files, as pstack does: `lyc-mode` is the router and names `../<name>/SKILL.md`; every skill except `lyc-mode`, `verify`, `how`, and `benchmark-checklist` sets `disable-model-invocation: true`, so the rest cost no context until read. A new skill joins the set by getting a trigger line in `skills/lyc-mode/SKILL.md`. Adapted work is credited in `THIRD_PARTY.md`.

## Referencing bundled files

Inside a SKILL.md, reach the skill's own files through `${CLAUDE_SKILL_DIR}` (for example `bash ${CLAUDE_SKILL_DIR}/scripts/x.sh`) and name the folder in prose as well ("the `scripts/` folder beside this SKILL.md"), so agents that do not expand the variable still find it. Run scripts through their interpreter.

## Versioning

Any change under `skills/`, `hooks/`, or the root `.claude-plugin/` bumps `version` in `.claude-plugin/plugin.json` in the same commit; a change under `mods/<name>/` bumps that mod's own `.claude-plugin/plugin.json` instead. Patch for a fix or wording, minor for a new skill or behavior, major for a breaking rewrite.

## Checks

`bash scripts/check.sh` enforces the layout, invocation, reference, template-copy, and versioning rules above, and names the file to fix. It compares versions against `BASE_REF`, which defaults to the merge base with `origin/main`. `bash tests/check.test.sh` proves that each rule still catches its mistake. `bash tests/progress.test.sh` covers the skills' own scripts. CI runs all three, plus `claude plugin validate` for every plugin and `claude plugin test` for every mod. A new repo rule gets a check there and a case in the test.

## Evals

`evals/` holds lyc-mode cases whose graders check tool calls and files, not prose. Before merging a change to how a skill behaves, run them on both the branch and `main`, and compare the scores:

```bash
bash scripts/eval.sh
```

Each run spends your own Claude credit, so CI does not run them. `scripts/eval.sh <case-glob> [options]` picks cases and passes options on; it runs them under neutral names, because an agent can see its case's folder name. Three runs can all agree by chance: rerun a surprising score with more runs before trusting it. A new behavior that lyc-mode must keep gets a case. Before you rely on a grader, run it against `main` or the old behavior and see it fail.
