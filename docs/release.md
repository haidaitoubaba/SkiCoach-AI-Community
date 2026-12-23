# SkiCoach AI Community release checks

The intended deliverable is a source ZIP for local installation. See README.md for setup and docs/pose.md for the optional external landmark format. The package has no model weights, recordings, training journal, account configuration or deployment state.

## Read-only CI

The PR and main workflows call the shared quality and portable package jobs at a reviewed revision. The synthetic Linux suite uses a subset of the pinned dependencies and a system font. GPU inference and native macOS rendering still require local validation. The package job uses the sandbox test label v0.0.0-rc1 solely to exercise the package contract. No tag is created and artifact upload is off.

## Promotion checklist

1. Verify included compute, storage and hard spending protection before any metered trigger. Confirm a protected main branch and release tags, a reviewed production release workflow, immutable releases and an independent human approval mechanism that the automation credential cannot approve.
2. Require the PR quality and package checks. After merge, verify both jobs on the exact main SHA and record the run ID and attempt.
3. Only under the approved release policy, bind the RC label to that SHA. Verify the downloaded source ZIP, manifest and checksums against the authenticated run. Test from a fresh workspace with synthetic fixtures and inspect playback locally.
4. Obtain human approval for the precise RC, commit, artifact digest, run attempt and target version. Recheck freshness before using the separately authorized publisher. Rebuild final-labelled archives from the approved commit, verify draft inventory and checksums, then verify published downloads.

This repository's CI workflow has no release writer or approval permission. A test archive cannot be promoted directly.
