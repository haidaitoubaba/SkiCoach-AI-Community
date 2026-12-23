"""Read-only owner-side preflight. Never dispatch, mutate settings or publish."""
import json
import re
import subprocess
import sys
from typing import Any

REPO = "haidaitoubaba/SkiCoach-AI-Community"


def read(path: str) -> Any:
    return json.loads(subprocess.check_output(["gh", "api", f"repos/{REPO}{path}"]))


def gaps(version: str, sha: str) -> list[str]:
    if not re.fullmatch(r"v(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)", version):
        raise ValueError("Expected vX.Y.Z")
    if not re.fullmatch("[0-9a-f]{40}", sha):
        raise ValueError("Expected a full commit SHA")
    missing = []
    repo = read("")
    if repo["private"] or repo["default_branch"] != "main" or repo["full_name"] != REPO:
        missing.append("public community main")
    if read("/branches/main")["commit"]["sha"] != sha:
        missing.append("current main SHA")
    p = read("/branches/main/protection")
    checks = p.get("required_status_checks") or {}
    required = {"quality / Required quality gate", "source-package-test / package"}
    if not (checks.get("strict") and required <= {
            c["context"] for c in checks.get("checks", []) if c["app_id"] == 15368}
            and p.get("required_pull_request_reviews") is not None
            and p["enforce_admins"]["enabled"] and not p["allow_force_pushes"]["enabled"]
            and not p["allow_deletions"]["enabled"]):
        missing.append("strict protected main with trusted PR gates")
    if not read("/immutable-releases")["enabled"]:
        missing.append("immutable releases")
    rules = [read("/rulesets/" + str(r["id"])) for r in read("/rulesets?per_page=100")
             if r["target"] == "tag" and r["enforcement"] == "active"]
    if not any("refs/tags/v*" in r["conditions"]["ref_name"]["include"]
               and not r["conditions"]["ref_name"]["exclude"] and r.get("bypass_actors") == []
               and {"update", "deletion"} <= {rule["type"] for rule in r["rules"]} for r in rules):
        missing.append("v* tag update/deletion protection without bypass")
    env = next((e for e in read("/environments?per_page=100")["environments"]
                if e["name"] == "community-release"), None)
    if not env or not (env.get("deployment_branch_policy") or {}).get("custom_branch_policies"):
        missing.append("community-release environment restricted to main")
    else:
        policies = read("/environments/community-release/deployment-branch-policies")
        if policies["total_count"] != 1 or [(r["type"], r["name"]) for r in policies["branch_policies"]] != [("branch", "main")]:
            missing.append("main-only deployment policy")
    return missing


if __name__ == "__main__":
    problems = gaps(*sys.argv[1:])
    if problems:
        sys.exit("Missing: " + ", ".join(problems))
    print("Protection checks passed. No workflow dispatched.")
