# Pack template

The shape of `~/.config/lyc-env/<project>/pack.md`. Fill every section from what exploration found; write `None.` where a route does not exist, so `verify` reports it as missing instead of guessing.

```markdown
# <project> verification pack

Updated: <date> by setup-verify. Repo: <origin URL>.

## Doctor

- <check>: `<command>` → <what a healthy answer looks like>

## Tests

- Focused run: `<command with a filter placeholder>`
- Full run: `<command>` (<duration>)

## Local run

- Start: `<command>` (port <port or how it is chosen per worktree>)
- Ready when: <log line or health URL>
- Needs: <secrets, login, VPN>

## Environments

| | dev | qat |
|---|---|---|
| API | <base URL> | <base URL> |
| Auth | <auth host> | <auth host> |
| Token | `<command>` | `<command>` |
| Test accounts | <where they live, never the values> | <same> |
| Logs | <query endpoint> + <how this env is selected> | <same> |
| Traces | <query endpoint> + <how this env is selected> | <same> |
| Database | `dab.sh up <project> dev` → `http://localhost:<port>/api/<entity>` | <same> |

Query templates: <path in the repo, or inline LogsQL/Jaeger examples>.

## Deployment status

- <environment>: <read-only lookup or reference to deployment.md beside this pack>
- <how to identify the deployed artifact and verify the running version>

## Human-only steps

- <step>: after the user reports it done, run `<check>` and expect <observation>.

## Special steps

<Anything this service needs that the verify method does not cover, or `None.`>

## Features

See `features/`. Empty at setup; `verify` adds one file the first time it drives a feature, with four sections: `Sub-features`, `How to get to it (user POV)`, `Driving it`, `Gotchas`.
```
