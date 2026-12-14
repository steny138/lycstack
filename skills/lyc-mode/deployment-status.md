# Deployment inventory

Identify the repository and the environments the user cares about. For GitHub, run the following from the lyc-mode skill directory (the scripts folder beside SKILL.md). Omit environment names to discover them. Use exact names from the project, including production aliases. Include a full commit SHA only when checking a specific change. For a merged PR, use its landed commit.

    python3 ${CLAUDE_SKILL_DIR}/scripts/deploy-status.py OWNER/REPO dev qat prod --commit FULL_SHA

Report a row per environment with the latest attempt, newest deployment by creation order whose latest status is success, success time, and whether its SHA includes the target by ancestry. The search covers ten deployments per environment. Keep failed, pending, inactive, missing and inaccessible records distinct from a successful rollout. An unknown result or failed lookup leaves the question open. Keep usable rows on partial failure.

Check the workflow's artifact source. A deployment SHA may identify only the workflow revision. For promoted builds, trace the artifact to its source commit before claiming inclusion. For other providers or missing records, use the project's read-only pipeline or version lookup. A green build alone proves no deployment. Report runtime version separately using the project's read-only version check where available. Leave it unknown without evidence. Never dispatch, retry or approve a deployment here.
