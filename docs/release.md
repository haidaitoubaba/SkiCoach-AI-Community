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

## Web app

The web app is served from the `haidaitoubaba/turnpeek` repository, which holds
only the files of `web/dist`. For a version that changes the web app, publish
those files first, compare every served file with the build and walk one
analysis there. The notes link to that address in both languages, and the
release checks confirm that it serves the released version. The separate
`turnpeek-preview` site is for trying unreleased builds and is never linked
from the notes.

## Release page checks

Before requesting a release, update the concrete version and the two complete
guides in [the release body](release-notes.md), plus the first entry in
CHANGELOG.md. Run the following in the repository root on the owner Mac.
For the preview, use the SHA-256 printed by the source package verifier and
the path to that local ZIP. Preview needs Pandoc, Chrome, Node 20+ and
playwright-core. It renders GFM with GitHub-style anchors and intercepts
downloads locally. It cannot verify GitHub.

```sh
python3 scripts/release_notes.py "$VERSION"
node scripts/check_notes.cjs "$VERSION" "$ZIP_SHA256" --preview "$ZIP_PATH"
```

The read-only release job rejects stale or incomplete notes and binds the
body hash to the same checkout as the two archives. The isolated publisher
uses the checked body from Git and confirms the draft matches. After publication
a separate read-only job clicks both pairs of language links at 1280 and 390
pixels, checks the versioned setup guide and compares the direct ZIP download
with the digest from the independent verification job.

For every release and notes-only update, also run the owner check below
with the verified final archive digest from the build, never a checksum
learned from the page being tested. This runs the independent shared
workstation verifier with a temporary specification. Confirm both checks
before reporting success. A failure here can occur after publication.
Inspect the existing release and correct the notes if authorized. Never
redispatch to repair a published release.

```sh
node scripts/check_notes.cjs "$VERSION" "$ZIP_SHA256" --live
```
