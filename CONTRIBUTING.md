# Contributing to RepLog

This guide applies to human developers and AI-assisted contributions alike. The project is currently private; coordinate access and contributions with the maintainer. A public license has not been approved; see the [rights notice](LICENSE.md) and [license/CLA concept](docs/licensing.md). Do not publish independent copies of RepLog; establish sufficient rights for individual contributions before merging them.

## Getting started

1. Read the [README](README.md) and [development guide](docs/development.md); run the app or server locally.
2. Read the [architecture](docs/architecture.md). Follow the relevant specification in `docs/`.
3. Coordinate work in an existing [issue](https://github.com/A-Weinmann/RepLog/issues); branch from `main`. Make small, understandable commits and open a pull request referencing the issue.
4. Explain the changes, rationale, test evidence, limitations and screenshots where relevant. Use synthetic test data only.
5. Wait for review and successful CI. Never force-push to main or independently change releases, licensing or architecture.

Use English for issues, pull requests, comments, commits, developer documentation and new code comments. Preserve the existing German app experience; [#14](https://github.com/A-Weinmann/RepLog/issues/14) tracks localization separately. Respect the [code of conduct](CODE_OF_CONDUCT.md).

## Issues and pull requests

- Issues are the active backlog; see the [roadmap](docs/roadmap.md) for major phases. Update existing issues instead of making duplicates. General questions and ideas belong in [Discussions](https://github.com/A-Weinmann/RepLog/discussions).
- A PR is a concrete implementation proposal, not a to-do list. Use Draft while acceptance is incomplete; close superseded or rejected PRs with a reason. Evaluate dependency updates separately.
- Labels: `security` (prioritized remediation, no confidential details), `dependencies` (libraries), `bug`, `enhancement`, `documentation`, `accessibility`; status labels `blocked` (document the blocker), `needs-testing` (acceptance pending), `ready-to-merge` (reviewed, unblocked PRs only). Recheck labels before merging; labels do not replace review or CI.
- Merge deliberately only after current review and all five RepLog CI jobs pass: `test`, `backend`, `android`, `windows`, `ios`. Use `Closes #number` only when all acceptance criteria are fulfilled. No auto-merge. Normal merged head branches may be removed; preserve main, archive/legacy branches and open PR branches.
- [Repository rules](docs/development.md#repository-rules): the active main ruleset requires PRs, up-to-date CI and resolved review conversations. Do not bypass these safeguards with tokens or unreviewed permissions.

## Code

- Dart: follow existing modules and naming conventions, `dart format` changed files, analyze and test. Reuse shared UI components and tokens instead of screen-specific colors or duplication.
- Server: Node 24, existing versioned snapshot contract; test validation, failure cases and migrations. No uncoordinated API breaks or new frameworks.
- Name modules by responsibility. Do not create speculative empty directories, wrappers or redundant documentation.
- UI: [design](docs/design.md); exercises: [exercises](docs/exercises.md); native changes: [release and platforms](docs/release.md). Always consider data integrity, offline behavior and accessibility.
- Test with `flutter analyze --no-fatal-infos`, `flutter test` (in app) and, for server changes, `npm --prefix server test` (at the root). Build native changes for the target platform and test on a device whenever possible.
- Update the relevant specification only where rules change; user-visible changes belong in [CHANGELOG](CHANGELOG.md). Track open work in [GitHub Issues](https://github.com/A-Weinmann/RepLog/issues) and the grouped [roadmap](docs/roadmap.md).
- Verify copyright and license requirements for contributions, fonts, libraries and graphics. Do not copy materials from other apps. Do not contribute employer assets, customer data or third-party secrets.

## Contribution rights and identity

- Before working on a change, confirm access and contribution permission with the maintainer. Until the source-available license and CLA are legally reviewed and approved, no public grant is in force. An external contribution must not be merged unless the authorized rights holder has recorded sufficient usage rights for that contribution.
- Disclose material third-party or AI-assisted contributions, identify their sources and applicable terms, and verify that you are entitled to provide the work. Do not copy code or assets from unrelated projects unless their license permits the intended integration.
- Use a GitHub noreply or otherwise approved public commit address. Check your local Git identity before committing, since old commit metadata and public copies cannot reliably be recalled. Do not put personal contractual information into PRs.
- Keep official APK signing, store publishing, donations and licensing under the project lead’s control. Feature contributions are welcome within the approved terms; official publication is a separate approval.

Report security problems privately to the maintainer, never in public issues. Do not include personal data, tokens or signing material in code, logs or build artifacts. A formal private reporting channel must be established before publication.
