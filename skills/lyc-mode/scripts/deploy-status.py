"""Read GitHub deployment history without dispatching a workflow."""
import argparse
import json
import re
import subprocess
from urllib.parse import quote


def api(path):
    result = subprocess.run(["gh", "api", "--method", "GET", path],
                            capture_output=True, timeout=25, check=True)
    return json.loads(result.stdout)


def report(repo, env, target):
    root = f"repos/{repo}"
    deployments = api(f"{root}/deployments?environment={quote(env, safe='')}&per_page=10")
    if not isinstance(deployments, list):
        raise ValueError("unexpected deployments")
    latest = "none"
    for i, deployment in enumerate(deployments):
        if deployment["environment"].casefold() != env.casefold():
            raise ValueError("environment mismatch")
        sha = deployment["sha"]
        statuses = api(f"{root}/deployments/{int(deployment['id'])}/statuses?per_page=1")
        if not isinstance(statuses, list):
            raise ValueError("unexpected statuses")
        state = statuses[0]["state"] if statuses else "unconfirmed"
        if i == 0:
            latest = f"{state}@{sha}"
        if state != "success":
            continue
        included = "not requested"
        if target:
            included = "unknown"
            if target == sha:
                included = "yes"
            else:
                try:
                    relation = api(f"{root}/compare/{target}...{sha}?per_page=1")["status"]
                    if relation in ("ahead", "identical"):
                        included = "yes"
                    elif relation in ("behind", "diverged"):
                        included = "no"
                except ERRORS:
                    pass
        return [latest, sha, statuses[0]["created_at"], included]
    return [latest, "none confirmed in last 10", "-", "unknown"]


ERRORS = (OSError, subprocess.SubprocessError, ValueError, KeyError, TypeError, AttributeError)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repo", help="owner/repository")
    parser.add_argument("environments", nargs="*", help="exact environment names, default: discover")
    parser.add_argument("--commit", help="full SHA to check against the successful deployment record")
    args = parser.parse_args()
    if not re.fullmatch(r"[\w.-]+/[\w.-]+", args.repo) or '..' in args.repo:
        parser.error("expected owner/repository")
    if args.commit and not re.fullmatch("[0-9a-f]{40}", args.commit):
        parser.error("expected full lowercase commit SHA")
    envs = args.environments
    if not envs:
        try:
            data = api(f"repos/{args.repo}/environments?per_page=100")
            envs = [item["name"] for item in data["environments"]]
            if len(envs) < data["total_count"]:
                parser.error("over 100 environments, specify names")
        except ERRORS:
            parser.error("environment lookup failed, check gh access or specify names")
    if not envs:
        parser.error("no GitHub environments found")
    print("GitHub records only. Runtime version unverified.", args.repo, args.commit or "")
    print("environment", "latest attempt", "successful record SHA", "success time", "contains commit", sep="\t")
    failed = False
    for env in envs:
        try:
            row = report(args.repo, env, args.commit)
        except ERRORS:
            row = ["lookup failed", "unknown", "-", "unknown"]
        print(env, *row, sep="\t")
        failed |= row[1] == "unknown" or row[3] == "unknown"
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
