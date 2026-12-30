# RepLog

An offline-first workout and fitness tracker for Android and Windows; iOS is in development and testing. One shared Flutter client, SQLite on the device, no mandatory cloud or account.

- Workout plans, flexible exercise order, set logging, rest timers and session duration
- Calendar, progress analytics, 166 standard exercises with offline mini tutorials and qualitative muscle maps
- Local reminders (Android/iOS), eight color systems, Manrope and subtle frosted glass
- JSON backups and an optional self-hosted server for manual synchronization and image recognition

## Try the app

RepLog is in private pre-release development. No stable public release has been published. The following CI artifacts are development builds, not store releases. Open the latest successful **RepLog CI** run on [Actions](https://github.com/A-Weinmann/RepLog/actions) and download the corresponding artifact:

| Platform | Artifact |
|---|---|
| Android | RepLog-Flutter-debug-APK (extract ZIP, install APK) |
| Windows | RepLog-Flutter-Windows (extract the entire folder) |
| iOS | RepLog-iOS-unsigned / RepLog-iOS-simulator (development builds, not directly installable IPAs) |

Export a JSON backup before migrating Android apps or changing signing keys. Do not blindly uninstall an existing app. See [development and migration](docs/development.md) and [builds and releases](docs/release.md). Official versioned downloads will be listed on [Releases](https://github.com/A-Weinmann/RepLog/releases) only after approval.

## Code and getting started

```text
app/        Flutter app: lib/core, lib/design, lib/screens, assets, test, tool
server/     Optional Node/SQLite server (API, validation, tests, Dockerfile)
docs/       Architecture, development, design, exercises, releases and roadmap
.github/    Automated tests and native builds
```

Install Flutter 3.50.4. Android example (requires Android SDK and Java 17):

```sh
cd app
dart tool/create_platforms.dart android
flutter pub get --enforce-lockfile
dart run tool/prepare_platforms.dart
flutter run
```

The server is not required to use RepLog. For server development: Node 24, `npm --prefix server test`. See [development.md](docs/development.md) for setup.

## Contribute and discuss

- [Contribution guide](CONTRIBUTING.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Security](SECURITY.md)
- [Issues](https://github.com/A-Weinmann/RepLog/issues) · [Pull requests](https://github.com/A-Weinmann/RepLog/pulls) · [Discussions](https://github.com/A-Weinmann/RepLog/discussions)
- [Architecture](docs/architecture.md) · [Design](docs/design.md) · [Exercise tutorials](docs/exercises.md) · [Roadmap](docs/roadmap.md) · [Changelog](CHANGELOG.md)

English is the working language for repository collaboration. The developer-facing Markdown specifications are in English; stable identifiers and existing German user-facing content are preserved. Internationalizing the app itself is tracked in [#14](https://github.com/A-Weinmann/RepLog/issues/14).

## License and project status

RepLog’s project-owned code is licensed under [AGPL-3.0-only](LICENSE). Contributions are welcome under the [contribution guide](CONTRIBUTING.md); compliant independent forks and commercial distribution are permitted. Separate artwork, branding and third-party terms are explained in [NOTICE.md](NOTICE.md); [licensing and contribution rights](docs/licensing.md) covers the release and rights workflow. Official releases are maintained by the project owner and are intended to remain free.

The repository remains private pending the publication review. No store release has been approved. Do not commit personal training data, secrets or backups. The earlier development history, including React/Capacitor, is retained privately outside this repository; no old build artifacts or private history are part of it.
