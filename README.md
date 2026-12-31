# RepLog

**Pre-alpha · developer collaboration · not a consumer release**

RepLog is an offline-first workout and fitness tracker built with Flutter. This is the active development repository, intended for developers who want to inspect the code, contribute improvements and help stabilize the project. It is not ready for general use. No stable release or store listing is being offered at this stage. CI development artifacts may be accessible to GitHub users, but they are not public product releases.

## Project scope

- Workout plans, flexible exercise order, set logging, rest timers and session duration
- Calendar, progress analytics, the exercise catalog, mini tutorials and qualitative muscle maps
- Local reminders, theme selection and a shared design system
- JSON backups and an optional self-hosted server for manual synchronization and image recognition

Android and Windows are development targets; iOS remains in development/testing. Features, data formats and interfaces may change. The existing app UI is primarily German; repository collaboration is in English. See [the roadmap](docs/roadmap.md) and [open issues](https://github.com/A-Weinmann/RepLog/issues) for known gaps. Do not rely on pre-alpha builds for important or irreplaceable training records.

## Get started as a developer

```text
app/        Flutter app: lib/core, lib/design, lib/screens, assets, test, tool
server/     Optional Node/SQLite server (API, validation, tests, Dockerfile)
docs/       Architecture, development, design, exercises, releases and roadmap
.github/    Automated tests and native build verification
```

Install Flutter 3.50.4. Android local development example (requires Android SDK and Java 17):

```sh
cd app
dart tool/create_platforms.dart android
flutter pub get --enforce-lockfile
dart run tool/prepare_platforms.dart
flutter run
```

The server is optional. For server development use Node 24 and run `npm --prefix server test` from the repository root. See [development.md](docs/development.md) for all platforms, test commands, safe local data handling and migration notes. Use synthetic data for testing. Export a JSON backup before migrating any existing test installation or changing signing keys.

CI verifies builds, not production readiness. The main-branch CI can retain temporary development artifacts for testing; they are not stable or supported downloads. Official signed releases, store distribution and promotional launch are deferred until separately approved. See [build and release policy](docs/release.md).

## Contribute

Start with the [contribution guide](CONTRIBUTING.md) and an existing [issue](https://github.com/A-Weinmann/RepLog/issues). Discuss larger changes before implementing them; submit small reviewed pull requests with test evidence. Report confidential security issues using the [security policy](SECURITY.md).

- [Architecture](docs/architecture.md) · [Design](docs/design.md) · [Exercise/tutorial specification](docs/exercises.md)
- [Roadmap](docs/roadmap.md) · [Changelog](CHANGELOG.md) · [Discussions](https://github.com/A-Weinmann/RepLog/discussions)
- [Code of conduct](CODE_OF_CONDUCT.md) · [App localization issue #14](https://github.com/A-Weinmann/RepLog/issues/14)

## License

Project-owned code is licensed under [AGPL-3.0-only](LICENSE). Contributions are welcome under the [contribution guide](CONTRIBUTING.md); compliant independent forks and commercial redistribution are permitted. Separate artwork, branding and third-party terms are explained in [NOTICE.md](NOTICE.md); [licensing and contribution rights](docs/licensing.md) covers the rights workflow.

Source collaboration is distinct from official app distribution. The maintainer controls official releases, signing and branding. Never commit personal training data, secrets or backups. Earlier development is retained privately outside this repository; its old history and build artifacts were not imported.
