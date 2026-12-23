# Community release policy

Only the owner's explicit request for an exact version authorizes release of
that version in haidaitoubaba/SkiCoach-AI-Community. Once all checks pass,
no additional human approval is needed. Ordinary pushes, tags and merges
never publish. A request to prepare or test does not authorize dispatch.

本规则只适用于社区仓库。用户明确要求发布具体版本后，自动检查全部通过即可发布，无需再次人工审批。准备或测试工作流不授权发布。不得沿用其他版本的授权。

## Before enabling

Use a reviewed PR and successful merged main CI. Retain strict PR protection
for everyone, including administrators, with trusted quality and package checks.
Configure an active tag ruleset for `refs/tags/v*` blocking updates and deletions
with no bypass. Enable immutable releases. Restrict the `community-release`
environment to the main branch only, without reviewers. Only after setup, enable
the repository variable `COMMUNITY_RELEASE_ENABLED=true`. Disable it before
changing protections. No GitHub App or long-lived publishing key is required.

## Per-version procedure

1. Verify public repository status, standard Linux runner eligibility and
   zero-overage policy. Check the exact main merge and CI attempt. Run
   `python3 scripts/release_preflight.py vX.Y.Z FULL_MAIN_SHA` on the owner Mac
   with authenticated gh. Stop on any error. Owner-side administration reads
   cannot be delegated to the Actions token. The enable flag alone is insufficient.
2. Review the version, dependencies, public files and bilingual notes. Test
   the synthetic demo locally, including playback. Only after explicit version
   authorization dispatch the Community release workflow on main with version,
   commit, ci_run, attempt and positive candidate number. Use a fresh dispatch,
   never a rerun. Never share owner tokens with jobs.
3. The read-only job checks owner, SHA, merged PR and all main CI jobs, verifies
   both source ZIPs, then runs tests and the synthetic demo on the extracted RC.
   CI's v0.0.0-rc1 is only a packaging fixture. No Actions artifact is uploaded.
4. The isolated publisher reproduces both archives from Git, compares digests,
   checks freshness and collisions, creates the RC and final tags, and verifies
   only its own new draft. Publication includes a source ZIP, manifest.json
   and SHA256SUMS. Confirm immutability and download bytes after publication.
   Record the release link, run, attempt and digests. This is a source package,
   without weights, private footage or user history.
5. On failure inspect the job and any existing tags or draft. Never delete,
   move or reuse a tag, overwrite a published asset, adopt an unrelated draft
   or bypass checks. A failure after publication requires inspection of the
   live release before any further action. A different version always needs
   a new request.
