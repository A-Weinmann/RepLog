# Builds, platforms and releases

Binding supplement: [design](design.md). A successful build does not replace physical device acceptance or Apple review.

## Android and Windows

**Pre-alpha source collaboration, not a consumer release.** CI tests Flutter and Node separately and compiles Android, Windows and iOS. Main-branch push/manual runs retain temporary Android debug APK, complete Windows directory and iOS development artifacts; PRs do not upload them. The maintainer approved retaining existing and future development artifacts even when public source visibility makes them downloadable by signed-in GitHub users with read access. These are transient CI outputs, not stable or supported app releases, and do not replace local testing. No GitHub Release, store submission or promotion is planned during this phase.

The manually triggered workflow Signed Flutter Android APK is restricted to private repositories, the owner, explicit confirmation and main; it is disabled by the job condition for public pre-alpha collaboration. When separately authorized in a private environment, it builds an APK with the existing personal signing key. Secrets: ANDROID_KEYSTORE_B64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD. Only trusted maintainers should run this workflow. The key is stored in temporary runner files and removed afterwards. Do not replace it: signing and package ID determine update compatibility. Verify upgrade and version code on a physical device before release. No automatic Play Store upload.

## iOS: GitHub Actions / local Mac

Same Flutter version as Android and Windows (3.50.4). macOS runner with Xcode 26/iOS 26+ SDK; workflow verifies SDK version. Generated runner is iPhone-first, bundle ID `de.adrian.replog`, minimum deployment target at least iOS 15 (if template/plugins require higher, use that minimum). Confirm bundle ID and developer team before public release.

```sh
cd app
dart tool/create_platforms.dart ios
flutter pub get --enforce-lockfile
dart run tool/prepare_platforms.dart
flutter build ios --release --no-codesign
flutter build ios --simulator --debug
```

The main-branch development artifacts include `RepLog-iOS-unsigned` (unsigned Runner.app in ZIP, **not** directly installable on an iPhone) and `RepLog-iOS-simulator` (simulator app in ZIP). For simulator testing, extract the ZIP on macOS and install into a booted compatible simulator with `xcrun simctl install booted Runner.app`. These are CI artifacts, not signed IPAs or product releases.

For a physical iPhone, sign with Xcode and register device. For TestFlight or App Store: Apple Developer Program, registered bundle ID, provisioning/distribution and signed `flutter build ipa`; no secrets in Git, no automatic upload. CI builds primarily serve technical verification.

## Native features

- Swift AppDelegate and method channels configured reproducibly after `dart tool/create_platforms.dart ios`; UIScene/implicit engine according to Flutter documentation.
- Local UserNotifications: weekdays, daily repeating trigger, on/off, standard sound or silent, absolute rest time. No push infrastructure or persistent background task. Maximum 63 routine reminders + one rest timer. Permission requested from reminder profile, iOS Settings accessible. No delivery guarantee under Focus, silent mode or OS restrictions; test time changes, rescheduling and foreground/background on device.
- Profile → Appearance → Apply iPhone app icon. Sage primary, seven alternate icons; all from identical Manrope outline and existing palette, opaque 1024² PNGs, system-masked. Respect iOS system prompt and errors.
- Native Reduce Transparency EventChannel, opaque glass fallback, iOS page transitions and time picker. Retain High Contrast and existing Reduce Motion.
- Camera/photo purpose strings and local network description; ATS remains restricted by default. No HealthKit, login, IAP, tracking or new cloud.
- Local SQLite data in Application Support, backup exclusion and file protection configured; manual JSON backups remain possible. Verify actual protection including SQLite WAL/SHM, Keychain, user export and plugin behavior on device before release.

## Outstanding release work

- Build and simulator/iPhone acceptance; all eight themes, touch targets, large text/VoiceOver, timer and repeated launches, photos/backup, Keychain and alternate icons. Material icons have fixed stroke widths: use consistent family and optical matching, separately accept custom stroke widths if needed. No fully native Liquid Glass UI.
- Public privacy page with operator/support, accurate app privacy declaration including plugins, audit required privacy manifests and Required Reason APIs based on actually integrated SDKs. No blanket declarations. Verify deletion of all local data, privacy/backup scenarios and App Store metadata thoroughly.
- Apple team/signing, certificates, unique bundle ID, TestFlight, review and age rating only after approval. Recheck official App Store requirements before publication.

## iOS: workouts, reminders, photos and privacy

### Rest periods and reminders

- Local notifications for rest periods and user-created workout/creatine/protein reminders on iOS via UserNotifications or compatible Flutter plugin [A7].
- Display rests based on stored end timestamp instead of a UI-only counter; restore timer correctly after background, lock screen, app restart and process termination.
- Schedule/replace/remove associated local notification on start/change/cancel. Reminders can be enabled/disabled per weekday and time; avoid duplicates.
- Request alert/sound permission in context. Optional short standard notification sound; no guaranteed audible delivery under Focus, silent settings, missing permission or OS restrictions.
- No persistent background tasks merely for a countdown. No misuse of Background Modes or critical alert entitlements.
- Test calendar-time logic during timezone/DST changes and recurring reminders; update scheduled notifications when necessary.
- Do not derive dosage promises or medical advice from simple reminder functionality.

### Photos and external AI

- Use camera/images only following the corresponding user-triggered function. iOS purpose strings only for actually needed access (e.g. `NSCameraUsageDescription`, where appropriate `NSPhotoLibraryUsageDescription`).
- Prefer system photo picker when selection of individual images suffices.
- Photo acceptance and local catalog also function without consent to external AI.
- Before sharing personal data or user photos with third parties, including external AI: explain recipient, purpose and processing, obtain explicit consent where required by Apple rules, and transfer only necessary data [A8].
- No concealed uploads or hidden training telemetry; remove metadata such as location when required and verify user-controlled delete/export functions.

### Fitness data, HealthKit and profiles

- Position RepLog as a training log and exercise library, not a medical diagnostic or treatment system.
- No unsupported health claims, exact muscle activation degrees, guaranteed results or medical measurements.
- HealthKit/Apple Health is optional and **not** a general admission requirement. If integrated later: capability/entitlements, relevant purpose strings (`NSHealthShareUsageDescription` / `NSHealthUpdateUsageDescription` as applicable), request individual data types only as needed. Denial must not unnecessarily block core functions.
- Observe Apple health/fitness data rules: especially restrictive use/sharing, no use for advertising/marketing or impermissible data mining, no false HealthKit entries, no storage of personal health information in iCloud [A8, sec. 5.1.3]. Review backups/cloud sync before including such data.
- Protect local workout data, profile option and photos; provide user-controlled export and deletion of local data. No mandatory cloud, account or sex disclosure.

## App Store: mandatory and conditional release requirements

**Reviewed 2026-12-29. Recheck official Apple pages before every release.** This list is a release worklist, not legal review or an assurance of acceptance. Translation does not constitute a new verification of platform requirements.

| Check | Category | Developer implementation or verification |
|---|---|---|
| Apple Developer Program | APPLE REQUIRED | Membership, App Store Connect, agreements; regular USD 99/year or regional price [A9]. |
| Toolchain | APPLE REQUIRED | Since 2026-04-28, at least Xcode 26 with iOS 26 SDK or newer at upload. Since 2026-09-09, minimum iOS/iPadOS deployment target 13; Flutter/plugins may require higher. Recheck current upload requirements [A10]. SDK minimum differs from minimum supported iOS version. |
| Signing | APPLE REQUIRED | Stable unique bundle ID, correct team/signing and distribution context, version/build number, correct capabilities; validate release build. |
| App completeness | APPLE REQUIRED | No crashes, placeholders, broken links or empty demo screens; sufficient actual functionality; all advertised functions available. Ensure review access [A8, A11]. |
| Privacy | APPLE REQUIRED | Publicly reachable privacy policy in store metadata and readily accessible in app; accurately describe actual processing and third parties [A8, A12]. |
| Privacy nutrition label | APPLE REQUIRED | Complete App Privacy accurately in App Store Connect, including SDKs. Claim "Data Not Collected" only if actual processing meets Apple's definition [A12]. |
| Privacy manifest | APPLE REQUIRED where applicable | Review app and plugins; `PrivacyInfo.xcprivacy`, acceptable reasons for actual Required Reason APIs used, relevant data types/tracking declaration; check required manifest/signature obligations for affected SDKs [A13]. |
| Permissions | APPLE REQUIRED where applicable | Understandable purpose strings and required capabilities; minimal access, no unnecessary forced consent. |
| Account deletion | APPLE REQUIRED if account creation | Full account deletion initiatable from app, not merely logout/deactivation; handle lawful retention separately [A14]. |
| Login services | APPLE REQUIRED if applicable | For third-party/social login to primary account, check guideline 4.8 and exceptions; integrate suitable equivalent login option, e.g. Sign in with Apple, if applicable [A8]. |
| Tracking | APPLE REQUIRED if tracking | ATT permission if tracking as defined by Apple; no fingerprinting workarounds and no unnecessary ATT prompt if no tracking [A8, A12]. |
| Payments | APPLE REQUIRED if monetized | Check applicable in-app purchase rules and regional exceptions for digital features/subscriptions; transparent pricing/subscriptions, support restore and management where relevant [A8]. |
| Content and rights | APPLE REQUIRED | Confirm rights to font, icons, photos, illustrations, tutorials and third-party content; no misleading or copied brand identity. |
| EU publication | APPLE REQUIRED | Correctly declare DSA trader status in App Store Connect; verify required published contact information for EU traders. Do not assume status based solely on a free app [A15]. Review privacy/GDPR and other obligations separately based on actual processing. |
| Export compliance | APPLE REQUIRED where applicable | Truthfully answer encryption questions and any required documentation. Do not set `ITSAppUsesNonExemptEncryption` without assessment [A16]. |
| Store metadata | APPLE REQUIRED | App name, required descriptions/metadata, category, support URL, age-rating questionnaire, privacy URL and appropriate screenshots. Screenshots show real UI, not simulated functionality [A11, A17]. |
| Review information | APPLE REQUIRED where applicable | Contact, explanation of nonobvious functions, functioning demo credentials/review mode if login, required backend access and permission guidance [A11]. |

**Not generally required by Apple:** Liquid Glass, HealthKit, Apple Watch, sign-in, a subscription, push server, cloud sync, iCloud, specific AI models or exclusively native SwiftUI. Flutter is possible. Implement these options only for genuine product value.

## Flutter development: proposed iOS release workflow

RepLog remains a Flutter project; no parallel rewrite in Swift required. Individual native integrations via compatible plugins/platform channels where necessary.

1. Review project, [AGENTS.md](../AGENTS.md), [design](design.md), relevant Flutter/iOS configuration. Inventory `ios/Runner`, asset catalog, `Info.plist`, entitlements, plugins, minimum iOS version, build settings and privacy manifests.
2. Extend unified UI primitives and central tokens according to [design](design.md). Handle platform differences declaratively and centrally.
3. Ensure Dart/Flutter version and iOS plugin compatibility. Do not break existing Android builds.
4. Run `flutter analyze` and `flutter test` locally; widget/golden tests for representative screens, all eight themes, light/dark, small/large viewports, text scaling and edge cases.
5. Build iOS on **macOS with current Apple-compliant Xcode**. Existing development workflow uses Windows/GitHub Actions: provide macOS runner/build machine; safeguard signing secrets in CI, never in repository.
6. Physical iPhone functional tests (simulator supplement): VoiceOver, onboarding, offline workout, rest during lock/background, notifications, photo selection, theme switch, app restart and restoration.
7. `flutter build ipa` on suitable macOS runner or archive in Xcode [A18], validate signed release build and upload to App Store Connect.
8. TestFlight beta with physical devices; fix findings, verify release metadata and privacy declarations against actual code.
9. Submit following successful acceptance. Document Apple review feedback and address it specifically.

## iOS release checklist

- [ ] Official requirements rechecked; iOS SDK/toolchain, minimum version and signing correct.
- [ ] Physical device and simulator tested on supported iOS versions; iPad compatibility if applicable.
- [ ] Workout possible offline without account/internet; sets/workouts persist.
- [ ] Timer and reminders tested with granted/denied permission and foreground/background; limitations understandable.
- [ ] Photos and external AI process data only as described and permitted.
- [ ] Privacy policy, App Privacy, tracking status and required privacy manifests match code/SDKs.
- [ ] Conditional criteria (HealthKit, account, login, IAP, EU status, export compliance) reviewed.
- [ ] Production-ready icons/screenshots, age rating, support/privacy URLs, metadata and review information available.
- [ ] TestFlight/release IPA validated. No dummy data in production, no broken functionality.
- [ ] Untested points explicitly documented; do not mark completed.

## Official sources and technical references

Review date: 2026-12-29. Apple websites take precedence over these working notes as authoritative current product requirements.

- [A1] Apple Human Interface Guidelines, overview: https://developer.apple.com/design/human-interface-guidelines/
- [A2] Apple HIG, Layout: https://developer.apple.com/design/human-interface-guidelines/layout
- [A3] Apple HIG, Accessibility: https://developer.apple.com/design/human-interface-guidelines/accessibility
- [A4] Apple HIG, Materials/Liquid Glass: https://developer.apple.com/design/human-interface-guidelines/materials
- [A5] Apple HIG, App icons: https://developer.apple.com/design/human-interface-guidelines/app-icons/
- [A6] Apple, Alternate App Icons: https://developer.apple.com/documentation/xcode/configuring-your-app-to-use-alternate-app-icons
- [A7] Apple UserNotifications, authorization: https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications
- [A8] Apple App Review Guidelines (especially 2.1, 2.3, 3.1, 4.2, 4.8, 5.1): https://developer.apple.com/app-store/review/guidelines/
- [A9] Apple Developer Program: https://developer.apple.com/programs/
- [A10] Apple Upcoming Requirements: https://developer.apple.com/support/upcoming-requirements/
- [A11] Apple, Submitting apps: https://developer.apple.com/app-store/submitting/ and https://developer.apple.com/help/app-review/before-submitting-for-review/complete-review/
- [A12] Apple, App Privacy Details: https://developer.apple.com/app-store/app-privacy-details/ and https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/
- [A13] Apple, Privacy manifest files: https://developer.apple.com/documentation/bundleresources/privacy-manifest-files
- [A14] Apple, Account deletion: https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/
- [A15] Apple, EU DSA trader requirements: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements
- [A16] Apple, Export compliance: https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/
- [A17] Apple, Screenshot specifications: https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/
- [A18] Flutter, Build and release an iOS app: https://docs.flutter.dev/deployment/ios
- [T1] MDN, OKLCH color space: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color_value/oklch
- [T2] MDN, Color space interpolation: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color-interpolation-method
- [T3] MDN, Viewport units: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/length
- [T4] MDN, Blend modes: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/blend-mode

**Note:** This specification supplements the approved design direction, not a completed code or App Store audit. Update release section if Apple guidelines or Flutter toolchain change.

## Public publication (not yet approved)

- [ ] Audit repository and entire reachable Git history, archive branches, Actions logs and artifacts for personal data, secrets and embedded third-party content; rotate affected secrets if necessary.
- [x] Code license selected: [AGPL-3.0-only](../LICENSE).
- [ ] Review [licensing and chain of rights](licensing.md), including third-party/asset/brand rights, Corresponding Source offers for public binary/network releases, and any additional contributor permission needed for store distribution. Preserve the license and notices in official packages; keep the exact versioned source available. No contradictory EULA.
- [ ] Complete [security and quality review](security.md) with all remaining release gates.
- [ ] Agree contributor rules, responsibilities, review/branch protection and confidential security reporting.
- [ ] Legally review privacy/security, operator/store information where applicable, support and donation rules. Do not claim charitable status.
- [ ] Prepare physical-device and security acceptance, reproducible builds, signing, straightforward GitHub Releases with versioned files, checksums and installation instructions.
- [ ] After approval create public project website and store listings with clear project description. Repository remains private until explicit decision.

Linked platform references are from the previous specification; recheck current store requirements before actual release.

### Signed workflow permission boundary

The private signed Android workflow is manual, requires explicit confirmation, runs on main only when started/re-run by the repository owner, and uses the `android-release` environment. Configure environment-only signing secrets, its main deployment branch restriction and owner-controlled approvals before the first run; do not copy old signing secrets automatically. The temporary signed APK artifact includes a SHA-256 checksum and expires after 14 days. Normal unsigned/dev CI artifacts also expire after 14 days; approved versioned Releases are separate.
