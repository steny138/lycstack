# Deployment inventory

Identify the repository, environments and change in scope. Resolve a merged PR to the change that actually landed.

1. Run the pack lookup from the target checkout as described in lyc-mode's Triggers. Read the **Deployment status** section of the project's private pack. For a deployment-only setup or an older pack without that section, look for `deployment.md` in the same project directory (`~/.config/lyc-env/<origin basename without .git>/`). Check the repository identity before using a route.
2. Use only the project's documented read-only lookups. Never dispatch, retry or approve a deployment. If a route is unavailable, inspect existing project documentation for a read-only source. Report missing evidence as unknown and name the missing lookup. Do not create a pack during an investigation.
3. Report each environment's latest attempt, last confirmed successful release and time, and running version separately. Cite the source of each observation. Keep usable rows when another environment fails. A failed attempt does not establish which version is live.
4. Trace the deployed artifact to its source before reporting whether it includes the requested change. A build result or pipeline revision alone cannot establish this. If runtime proof is missing, qualify inclusion as release history only.
