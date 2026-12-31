# Development

## Requirements

- Flutter stable 3.50.4 (Dart 3.14.4, CI pin); Git.
- Android SDK, JDK 17; Windows: Visual Studio with Desktop development with C++; iOS: macOS/Xcode, see [releases](release.md).
- Optional backend: Node.js 24 (built-in SQLite) or Docker with Compose. Neither Flutter nor the server needs a React/npm installation.

## Run the app locally

The Flutter/Pub-generated `app/pubspec.lock` is tracked. Update packages deliberately with `flutter pub upgrade` and review resulting changes. CI enforces the lockfile and package hashes, checks security advisories reported by Pub and prints the dependency tree. Main-branch push/manual CI may upload temporary development artifacts; PRs do not upload them. Public source collaboration does not authorize a stable or signed release.

```sh
cd app
dart tool/create_platforms.dart android
flutter pub get --enforce-lockfile
dart run tool/prepare_platforms.dart
flutter devices
flutter run
```

For Windows, use `dart tool/create_platforms.dart windows` and `flutter run -d windows`; for iOS, on macOS, use `dart tool/create_platforms.dart ios`. Multiple platforms can be comma-separated. The wrapper preserves `pubspec.yaml` and `pubspec.lock` byte for byte against the Flutter template (even on failure); do not run `flutter create` directly on the existing project. The subsequent lockfile check is mandatory. Setup configures stable app IDs, permissions, icons and native bridges. Do not commit generated runners or edit them as the sole source: native changes belong in `app/tool/`. CI uses the same setup. Do not independently change Android ID `de.adrian.fitness` or iOS bundle ID `de.adrian.replog`.

```sh
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
flutter build windows --release
```

Build native targets only on suitable hosts. Debug APK signing may differ from a personal APK. Distribute the entire Windows release folder together. See [releases](release.md) for additional build and signing guidance.

## Optional local server

Copy `.env.example` to `.env` from the repository root and set a secure random `SYNC_TOKEN` (at least 24 characters). Optionally configure the Ollama URL and model. Never commit .env or share sensitive values in the terminal. Browser access by the optional legacy client requires the exact web origin in CORS_ORIGINS. The app's server address must be the final HTTPS URL without redirects. See [security](security.md).

```sh
npm --prefix server test
node --env-file=.env server/index.mjs
```

Alternatively run `docker compose up -d --build`. Defaults: localhost:8787, local `data/`, container `/data` with existing Compose volume `replog-data`. When moving an existing deployment, preserve the Compose project name/volume, back up SQLite beforehand and check existing non-root container ownership. External use requires correctly configured HTTPS and private authentication. `GET /api/health` checks reachability; no automatic sync.

The server provides its API independently of the earlier React frontend. The historical web UI is no longer built into the Docker image by default. If required, check out an archive/legacy branch separately, build the web client there and mount `dist/` as `/app/dist:ro`, or point `STATIC_DIR` on the host to the existing build directory. Do not present the web client as a currently maintained UI.

## Data migration without loss

1. Export JSON from the old app and back it up outside the phone.
2. Only then test/install the Flutter app. Having the same application ID alone is insufficient for an Android update; the signing key must also match. Do not blindly install a debug APK or uninstall the old app.
3. Profile → Backup → Import JSON (localized labels may differ). Validation checks version, types, IDs, references, dates and image formats. Import explicitly confirms replacement of the current local dataset.
4. Check exercises, plans, history and photos. Legacy starter pictures are not reused as new design-compliant equipment assets. Personal photo and illustration data remain in the snapshot. Appearance is separate and is not overwritten; reminders and body selection are also local settings, not part of the training snapshot.
5. Install Windows separately; transfer the backup manually or use your own HTTPS sync server. Flutter does not read the previous IndexedDB directly.

## Dependency maintenance

Dependabot checks Pub, GitHub Actions and Docker on Mondays at 07:00 (Europe/Berlin). Patch/minor updates are grouped per Pub and Actions ecosystem; major updates remain separate PRs. At most two open regular Pub/Actions PRs each and one Docker PR; do not limit or disable reported security updates. Dependabot Alerts/Security Updates must be enabled in GitHub Settings; verify the status there.

No auto-merge. Maintainers review diffs, upstream changes, package/action origin and potential migrations. CI must pass against current main; for Pub also review the full lockfile diff generated with the pinned Flutter SDK. Prioritize security updates even when a major migration is required. Secure Storage upgrades require a real upgrade test with an existing token (Android/iOS/Windows); coordinate Docker Node major updates with CI, documented runtime and existing volumes. Do not exempt lockfiles or categorically block major security updates.

## Repository rules

The new RepLog repository starts with the reviewed source snapshot and its own configuration. Do not assume settings, Actions history, secrets or rules carry over from earlier private development.

- Apply the [importable main ruleset](../.github/rulesets/main.json) via Settings → Rules → Rulesets; verify it is active and targets only `refs/heads/main`, requires reviewed PRs and all five up-to-date GitHub Actions checks (`test`, `backend`, `android`, `windows`, `ios`), conversation resolution, no force pushes, deletion or bypass actors. This JSON is a template, not proof of enforcement.
- Zero required independent approvals temporarily permit the sole maintainer to review own PRs; increase to one once a second authorized maintainer is available. Delete merged head branches automatically; no auto-merge.
- Verify [security settings](https://github.com/A-Weinmann/RepLog/settings/security_analysis): dependency graph, Dependabot alerts/security updates and malware alerts, read-only Actions token and no Actions-created/approved PRs. Public visibility permits additional eligible security features. Enable and verify them when source collaboration becomes public; store release is separate.
- Signing is restricted to explicit owner-triggered private-repository main workflow runs (never public pre-alpha CI), with the signing secrets and branch restrictions configured in the protected `android-release` environment before first use. Never put signing keys or secrets into source code, forks or pull requests. Required environment review must be verified before signing.
- Verify all rules and checks on an ordinary PR. [Publication checklist (#7)](https://github.com/A-Weinmann/RepLog/issues/7) tracks remaining security, legal and publication work. No publication or paid plan change without approval.

Official guides: [branch deletion](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-the-automatic-deletion-of-branches), [ruleset import](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/managing-rulesets-for-a-repository).

## Git and history

- Flutter is the active client. The earlier React/Capacitor implementation and development history are preserved separately in the maintainer's private archive; this repository does not include them.
- Use only a noreply or approved project email for Git commits; configure locally with `git config user.email "<your GitHub noreply address>"` in your clone, verify before pushing, and do not rewrite shared history. No private data belongs in Git.
- Review all reachable commits, branches, tags, issues, PRs, logs, artifacts and asset rights before public visibility. The new clean history is intentional; historical builds and secrets are not imported.
