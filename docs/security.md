# Security and quality review

Initial review: 2026-12-29. Public-readiness metadata update: 2026-12-30. This is not an external penetration-test certification.

## Architecture and protection boundaries

- The app is offline-first. SQLite training data and separately stored local settings remain on-device by default. SQLite is not automatically end-to-end encrypted; device lock and OS protection remain important. Exports contain personal data and photos in plaintext.
- Optional server: one private instance for one person or trusted group, not a multi-tenant service; no automatic synchronization. Bearer token in Secure Storage, server configuration only through explicit user action. HTTPS except loopback; final HTTPS URL rather than redirects; explicit upload/restore confirmation and CAS.
- Image recognition sends selected images to the user's own server only after an action; its configured AI service may process them. No mandatory third-party analytics. No redirects for photo/data transfer.
- The server binds to loopback by default (Compose publishes loopback only). Add TLS/authentication and rate limits on the reverse proxy. A strong randomly generated token (at least 24 characters) is required for protected functions. A compromised token grants access to the entire server snapshot; rotate it.
- Never publish SQLite/backups, secret files or signing material; review local filesystem permissions. Docker runs non-root with minimal capabilities; verify existing volume permissions. Optional static legacy UI: serve only an isolated build folder. Put the exact browser origin in CORS_ORIGINS for web API access.
- Limit of 64 MiB per sync upload, at most two concurrent upload/recognition requests and one recognition operation at a time. Recognition response max 1 MiB, Flutter snapshot response max 65 MiB; JSON import max 100 MiB, checked before/after streaming. These limits are not a substitute for rate limiting when exposed to the internet.

## Reviewed state and clean history

- The earlier private development history remains archived privately, not transferred into this repository. A scoped review covered 47 reachable commits, 423 blob versions (386 text, 37 binary), 14 issues, nine PRs, 15 comments/reviews, and 178 available completed-job logs. Tested credential patterns found no confirmed live credential; binary metadata review did not identify embedded EXIF/XMP/text metadata in the image files. This is not a forensic or professional independent audit.
- This repository starts with an audited 113-file source snapshot; every retrieved original file was checked against its Git blob SHA before preparation. Only source, original assets, tests and documentation are retained, with selected collaboration/workflow changes. Git history, historical build ZIPs (89 in the private inventory), old logs, keys, private account information, archived branches and closed PRs are intentionally not imported. The old ZIP payloads were not inspected and remain private.
- The owner approved GitHub web commit email privacy; the initial new commit used noreply author and committer addresses. Verify all new reachable commits before publication, not just the first one.
- Active source review previously covered authentication, snapshot validation, SQLite CAS, backups, bounded HTTP, native permissions and reminders, CI and signing. Regression tests cover invalid input, redirects, snapshot integrity, CORS and related safeguards. The earlier five-platform CI passed, but that does not verify the new repository or new configuration.
- Flutter dependencies are locked; CI enforces the lockfile and checks Pub advisory warnings. Direct Actions are pinned, checkout does not persist credentials, and PRs do not upload official APK artifacts or get signing secrets. Transitive action/native dependencies and runner/container bases still need review.
- Known File Picker security migration remains tracked in #1. Secure Storage migration and coordinated Node upgrade remain tracked separately. A green build does not prove security, device compatibility or release readiness.
- Recheck actual rulesets, Actions permissions, Dependabot, malware alerts and privacy/security features in this repository; no settings are assumed to transfer. Public visibility is a separate approval; enable eligible secret scanning, push protection, code scanning and private vulnerability reporting at that point. No paid security add-ons without approval.

## Secure development and publication

[#7](https://github.com/A-Weinmann/RepLog/issues/7) is the authoritative publication checklist.

- [ ] Owner: verify 2FA, minimal maintainer permissions, protected main, required CI, Dependabot, eligible secret scanning/code scanning and confidential vulnerability reporting. Move signing to a protected environment with manual approval; never grant secrets to PRs. Recheck direct Action SHAs for updates. Confirm public fork workflow approval settings.
- [ ] Verify the [checksum-pinned Gitleaks workflow](../.github/workflows/secret-scan.yml) on the new repository. It scans fetched heads/tags, the checked-out PR and working files with redacted output and no raw-report uploads. Complete the separate review of all reachable refs, relevant PR refs, comments/attachments, commit identity, current Actions logs/artifacts and release data. Review binary metadata and asset provenance/rights. Revoke/rotate any exposed secrets; deleting them from Git alone is insufficient. Never import or destroy the private archive without approval.
- [ ] Flutter lockfile is present; before release recheck advisories and native dependency lockfiles, OS/Docker images and toolchain. Inventory software and third-party notices for final artifacts. No unattended major upgrades.
- [ ] Verify on real Android/iOS/Windows devices: private storage, backup/restore, Secure Storage, permission handling, bundled licenses, secure deletion, data export and lock-screen notifications. No remote backups without transparent choice.
- [ ] Test TLS/reverse proxy, rate limits, DB permissions, restore and optional Docker setup. No public shared-token centralized server.
- [ ] Finalize privacy/operator/store disclosures, AGPL compliance and rights chain (including asset provenance and any additional contributor permission needed), signing and independent security acceptance. The repository remains private until the decision.

References: [GitHub Actions security](https://docs.github.com/en/actions/reference/security/secure-use), [Dart Pub lockfile](https://dart.dev/tools/pub/cmd/pub-get), [Dart security advisories](https://dart.dev/tools/pub/security-advisories), [Flutter license registry](https://api.flutter.dev/flutter/foundation/LicenseRegistry-class.html).
