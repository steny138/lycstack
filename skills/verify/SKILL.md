---
name: verify
description: Prove a code change works against the service's real dev or qat environment, using the project's pack in ~/.config/lyc-env. Use before claiming a change works, when a change has side effects (rows, messages, invoices) to confirm, or when asked to check something on dev or qat.
---

# Verify

Prove each claim a change makes with an observation you ran yourself, and leave evidence that outlives the run. The project's pack supplies the commands, URLs, and feature map; this skill supplies the method, the same for every project.

## Guardrails

- **dev and qat only.** Every URL, database, and log endpoint comes from the pack, and the pack holds only dev and qat. Production investigation belongs to other skills.
- **Secrets stay in files.** Connection strings, tokens, and passwords pass through files and environment variables; filter every output (`jq`, LogsQL `| fields`) so none reaches the transcript or the evidence.
- **Write only through the product.** Create data the way a user does, through the feature's own API, with the test accounts the pack names. The database is read-only. Delete only what this run created. A probe sent to draw a rejection is a write whenever the rejection fails to come: send one only after reading the code that is deployed there shows the rejection is certain, and only where a success and the data it leaves are acceptable.
- **Hands and authority stay human.** A step the pack lists under human-only (a real-device payment, a deploy) is asked for with the exact check you will run once the user reports it done.

## 1. Load the pack

Run `bash ${CLAUDE_SKILL_DIR}/scripts/pack.sh`, in the `scripts/` folder beside this SKILL.md. It prints the pack's path, `~/.config/lyc-env/<project>/pack.md`, where `<project>` is the basename of the origin remote without `.git`, so every worktree of a repo shares one pack. Read that file. When its output starts with `none`, stop and tell the user to run `/setup-verify` in this repo.

## 2. List the claims

Write down every behaviour the change claims and every side effect it should leave (a row, an outbox message, a log line, a trace span). Match each claim to an entry in the pack's `features/`. A claim with no entry still gets verified: find the real user path from the repo (routes, request files, docs), drive it, and once it is verified write `features/<feature>.md` from the path you actually drove, with four sections: `Sub-features`, `How to get to it (user POV)`, `Driving it` (token, calls, the dev data used, and what to observe afterwards), `Gotchas`.

When a claim relies on new or changed deployment settings, verify the effective setting in each in-scope environment through the deployed configuration source or an observable behavior that depends on it. Record the source and result with secret values masked. Before deploy, leave that environment check under **After Completion**.

## 3. Pick the lowest rung that observes each claim

The ladder, in order: **tests** → **API** → **logs and traces** → **database**. Stop at the first rung that observes the claim, and climb only for what it cannot see (a side effect the API does not return is a database or log claim).

Deployed dev and qat run whatever was last deployed, not this branch. Before deploy, the branch's behaviour is observed through tests or a local run of the branch (when the pack has a local-run route); deployed environments prove a branch only after the user reports it deployed.

## 4. Doctor

Before asking for credentials or a device, compare the pack's instructions with the current auth policy and supported test paths. Check which version is deployed when it matters. If they disagree, record the discrepancy, run safe local checks and state what still needs live proof. Never request an obsolete password, rebind a device or change a pack to unblock verification.

Run the pack's doctor checks before driving anything: credentials valid, health endpoints answer, each database route up. Start a database route with the shared helper `dab.sh`, which lives in the `scripts/` folder beside this SKILL.md. Packs write it as bare `dab.sh`; run it through that path:

```bash
bash ${CLAUDE_SKILL_DIR}/scripts/dab.sh up <project> <env>      # starts it in the background if it is not already up
bash ${CLAUDE_SKILL_DIR}/scripts/dab.sh status <project> <env>
```

Database routes are shared by every worktree; leave them running. A query that answers "entity not found" for a table that exists means DAB started before the table was deployed: run `dab.sh restart <project> <env>` once and retry. Fix what the doctor finds, or report precisely what is broken and which route it blocks.

## 5. Drive and record

Run each claim's check. Evidence lives in `~/.local/state/lyc-env/<project>/evidence/<branch>/<UTC timestamp>/`: one `evidence.md` plus the filtered raw outputs it cites. Each claim in `evidence.md` carries:

- the claim, the environment, and the commit under test;
- the exact command (secrets referenced by variable, never inlined);
- the observation, quoted from the output;
- the verdict: **pass**, **fail**, or **unverified** with the missing route named.

A check that passes on a path the user never takes proves nothing: drive the real user path, and observe the resulting state, not only the response code.

## 6. Clean up

Stop what this run started (a local service, by the PID you recorded), never by process name. Shared database routes stay up. Then confirm `evidence.md` is still at its path: the run is complete only when the evidence survives the cleanup.

## 7. Report

Every claim with its verdict and one line of observation, plus the evidence path. Unverified claims lead, each with the route that would close it. When a mapped feature's steps were wrong, fix its file in the pack in the same run.
