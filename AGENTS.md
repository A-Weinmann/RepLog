# RepLog — working rules

The [README](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md) apply equally to Claude, Codex and other agents. `app/` is the only active Flutter client; `server/` is optional. No private workout data in Git. No framework change, publication or license change without authorization.

Use English for GitHub issues, PRs, comments, commit messages, developer-facing documentation and new code comments. Preserve existing German user-facing content and stable IDs; localization is separate work (#14). Translate older documentation without losing specifications.

## Relevant documentation

- Always: [architecture](docs/architecture.md), [development](docs/development.md); for privacy, security and rights: [security](docs/security.md), [licensing and contribution rights](docs/licensing.md).
- Before any UI change: read [design](docs/design.md) in full. Preserve eight stable themes, Manrope, shared components, color/glass tokens and accessibility.
- Exercises, equipment images and body representations: [exercises](docs/exercises.md); never invent activation percentages or claim anatomical validation.
- Native platforms/builds: [release](docs/release.md). Preserve Android ID/signature for updates; never present unsigned iOS builds as installable IPAs.
- Data/integration work: [architecture](docs/architecture.md), and for proposed interfaces [integration concept](docs/plans/integrations.md). A proposal does not describe the implemented state.
- Update [roadmap](docs/roadmap.md) and [changelog](CHANGELOG.md) for relevant changes.

## Non-negotiable rules

- Offline-first, no mandatory cloud; preserve photos and original data. External AI only with explicit authorization. Tokens in Secure Storage; remote HTTPS. No databases, backups, training data, .env, keys or personal contents in Git or logs.
- Stable IDs, local calendar days and UTC timestamps. A plan is a template, a workout is a historical snapshot. Only completed sets count. Validate and write transactionally; abort CAS conflicts instead of overwriting. No destructive data migration.
- Body selection is an independent local visual preference, never a physiological or gender-specific recommendation. Document standard exercises individually; do not misclassify unknown custom exercises.
- Check Git state; make only requested changes and reuse existing components. Add and run tests; report CI, physical device tests and open acceptance separately. Do not invent test results or force-push.

Detailed rules live only in the relevant specification, not in additional agent-specific copies.
