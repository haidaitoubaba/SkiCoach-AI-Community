# SkiCoach AI Community

For haidaitoubaba/SkiCoach-AI-Community only, the owner's explicit request to
publish one exact version authorizes that version through the automated release
checks in docs/release.md. No second human or RC approval is required. This
repository-specific exception overrides the general human release review rule.
Never infer a version request from a push, merge, tag, or previous release.
Do not dispatch when the user asks only to prepare a workflow. Preserve PR,
main CI, protection, cost, packaging and integrity checks. Never publish by
hand to bypass a missing check. Do not apply this exception to other projects.

## Help and user manual

The in-app Help and the user manual are both built from `web/src/guide.js`.
Any change to what the person sees or does updates that file, in Chinese and
English, in the same change. `web/tests/help-labels.test.js` checks that the
help only names controls the app has. Add a removed tool's name to its list.
