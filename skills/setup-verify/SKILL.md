---
name: setup-verify
description: Build this repo's private verification pack in ~/.config/lyc-env so agents can prove changes on dev and qat themselves.
disable-model-invocation: true
---

# Setup verify

Write the pack the `verify` skill reads for this repo: how an agent reaches dev and qat (API, logs, traces, a read-only database route), how it runs tests and the branch locally, and which steps stay human. Setup maps no features: `features/` starts empty and `verify` adds an entry the first time it drives a feature. The pack is personal and holds company-internal hostnames, so it lives in `~/.config/lyc-env/<project>/` and never in a repo. The project key is the basename of `git remote get-url origin` without `.git`.

This is a prompt-driven skill. Explore, present what you found, confirm with the user, write, then prove the pack by running it. Re-running updates the pack in place.

## 1. Explore the repo, not the user

Answer each from the codebase and the user's local files; ask only what you cannot observe. Read whatever exists:

- **Pack:** does `~/.config/lyc-env/<project>/` already exist? On a re-run, its contents are the current answers.
- **Tests:** the test command and how long a focused run takes.
- **Local run:** can the branch start locally against a dev database? The command, port, readiness signal, and what it needs (secrets, `az login`, a VPN).
- **Deployed API:** dev and qat base URLs, auth hosts, test accounts, and the token route (scripts, `.http` files, env files).
- **Logs and traces:** query endpoints for dev and qat, how environments are told apart, and documented query templates.
- **Database:** a read-only route (a DAB config, a connection-string file), which environment each local connection file points at, and the authentication it uses.
- **Deployment status:** Find the read-only evidence for each environment, including how to trace an artifact to source and check the running version. Preserve any private `deployment.md` and reference it from the pack. Keep provider commands and helper scripts in the private project directory. Mark missing routes as unknown.
- **Human-only steps:** what no agent can do here (real-device payments, deploys, production infrastructure).
- **Permissions:** which read-only commands the agent will need that `~/.claude/settings.json` does not yet allow.

## 2. Present findings and ask

Summarise what is present and what is missing. Then take the sections in order, one decision per menu, recommended answer first; skip a section exploration already settled.

- **Environments:** dev, qat, or both.
- **Database ports:** one local port per environment, clear of ports already in use (check with `lsof -iTCP:<port> -sTCP:LISTEN`).
- **Human-only steps:** confirm the list and the check the agent runs after each.
- **Permissions:** the allow-list entries to add.

A secret the repo's local files do not hold (a qat connection string, a client secret) is written by the user, never pasted into chat: create the file with a placeholder line, give the user its path, and continue once they say it is filled.

## 3. Confirm the draft

Show the draft `pack.md` (shape: [pack-template.md](pack-template.md)), the file list with secrets masked, and the exact allow-list entries. Let the user edit before writing.

## 4. Write

- `~/.config/lyc-env/<project>/pack.md` and an empty `features/` directory. On a re-run, keep every existing feature file. Write the shared helper as bare `dab.sh`, never as a path: `verify` runs it from its own skill folder, so the pack stays valid across installs and versions.
- `~/.config/lyc-env/<project>/dab/dab-config.json`: a pinned copy of the repo's read-only DAB config, so the route survives any worktree being deleted. Confirm every entity grants `read` only before copying.
- `~/.config/lyc-env/<project>/dab/<env>.env` per environment, holding `DAB_PORT=` and `DAB_SQL_CONNECTION_STRING=`, written with mode `600`.
- The confirmed entries in the `permissions.allow` list of `~/.claude/settings.json`, merged with what is there.

## 5. Prove it

Call the Skill tool with "verify" and use its method to drive every route the pack names, once each, on each configured environment: the doctor checks, a token, one read-only API call, one log query, one trace query, one database read, and the test command; the local run too when the pack has one. Record each observation in `evidence.md`, clean up, and confirm the evidence survives. These are route checks, not feature claims: write no feature file. Fix the pack where a step fails and run again. Setup is complete only when every route passes or is reported unverified, with evidence on disk; a pack that never ran is a draft.

## 6. Report

What the pack holds, each route with its verdict and the evidence path, and every route still unverified (an environment never driven, a missing secret, a local run that did not start), each with what would close it.
