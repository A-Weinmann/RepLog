# Architecture

```text
app/lib/
  core/      model.dart, storage.dart, scope.dart, remote.dart
  design/    theme.dart, widgets.dart
  screens/   home, catalog, training, analysis, settings, reminders, tutorial, body_preference
  main.dart  Startup + AppScope + MaterialApp
server/
  index.mjs  HTTP API, SQLite, optional vision adapter
  domain/    Snapshot v1 contract and validation
  test/      Node tests and synthetic fixtures
```

## Data

Snapshot v1 is compatible with React v0.1.0 JSON and the existing server. Exercise (ID, type, primary/secondary muscles, photo, illustration, notes, equipment settings), Plan/PlanItem (template), Workout/WorkoutExercise (historical snapshot), SetEntry (kg, repetitions, done, optional RPE). Media as a bounded data URL; original kept separately. Past workouts retain historical names and muscle groups. Calendar date local, timestamps UTC. Only completed sets in completed workout history.

SQLite (sqflite Android; sqflite_common_ffi Windows) in Application Support. Table `state(key,value)` stores snapshot, appearance and absolute timer end time separately. An AppState serializes snapshot changes and publishes them only after commit; the SQLite transaction compares expected and stored snapshots and rejects stale local writes. Single-instance use recommended; multiprocess acceptance and entity migration pending. Import validates schema v1 and references. A corrupted snapshot is not replaced with starter data. First installation: exercise/plan templates, no workouts. Back up outside the device before updates.

## Design

All eight light/dark palettes in `design/theme.dart`. Semantic text/outline colors are derived for contrast against main surfaces. Local variable Manrope from Google Fonts with OFL license. Appearance is loaded before startup; switching does not restart the app. Shared Panel, GlassSurface, ScreenBody, MuscleBody, Metric and EquipmentImage components. No widespread blur filters. Anatomy: generated transparent front/back frosted-glass base and 14 registered alpha-luminance masks in assets/anatomy; theme colors individual muscle regions above neutral shell. Schematic painter remains the fallback; no medical validation. Six original clay starter images under assets/equipment as neutral image + equally sized alpha upholstery mask; Flutter modulates only the mask with the accent. Never alter original photos.

## API (existing)

HTTP and AI transports do not follow redirects, bound response/request sizes and do not expose internal error details. See [security](security.md).

| Method | Path | Purpose |
|---|---|---|
| GET | /api/health | Basic reachability |
| GET | /api/sync | Auth, revision/snapshot/updatedAt |
| PUT | /api/sync | Auth, expectedRevision/snapshot; 409 conflict |
| POST | /api/recognize | Auth, image as data URL, structured suggestion |

HTTPS outside loopback, bearer token in Secure Storage, user confirms upload/restore. CAS prevents intervening server overwrites; no automatic merge. Server optional. Image recognition provides suggestions, not image generation. Isolated Node server runs with Docker/Compose or Node 24 (see [development](development.md)). Default container has no React UI; optionally serve existing static web build separately. No new network dependencies.

## Statistics

Volume = sum of kg × repetitions (completed sets). Bodyweight without additional weight has zero volume. Machines are not directly comparable. Record = maximum logged load. Duration = absolute start/end difference including rests. Muscle statistics = count of completed sets by primary classification, potentially counted in multiple groups. No physiological muscle activation measurement. Rest = absolute end time, stored locally with active workout ID so it remains correct after backgrounding/restart. Set completion and new rest end time are written together in a SQLite transaction; starting, completing or discarding a different session clears the old rest in the same transaction.

## Native runners

Flutter template in app/ is generated with Flutter 3.50.4 (determined and pinned in CI); `tool/prepare_platforms.dart` sets Android application ID, label, internet permission, backup policy and launcher from existing asset. Runners are deliberately generated; do not edit platform files manually in the build folder. Distribute the complete Windows release directory. Signed Android releases require the existing personal key.

## Catalog and plan imports (v0.2.1)

- `exercise_catalog.dart`: versioned generic standard catalog, stable IDs; new releases supplement existing entries transactionally with SQLite marker `catalog_version`. Never overwrite archived or personalized data. Older backups can be supplemented via Manage library → Add missing standard exercises (localized labels may differ).
- Optional metadata `primaryDetails`, `secondaryDetails`, `equipmentDetail`, `aliases`, `activity` preserves Snapshot v1 compatibility. Muscle rank: 0 primary, 1 secondary, 2 parent category only. Do not equate related muscle groups indiscriminately.
- Plan item `setTargets` (optional, exactly `sets` entries `{weight,reps}`) takes precedence over history when a workout starts; without the field, the history-based default is unchanged. Active ordering uses entry IDs, not exercise IDs.
- Private import files: `{format:'replog-catalog',version:1,exercises:[...],plans:[...]}` with all references resolvable; validated, additive ID mapping, identical reimported plans skipped. No historical workouts or private plans in source code.

## Flexible active workout

- Scrollable, independently expandable exercise entries use stable WorkoutExercise IDs; plan order stays unchanged while working out. Separate reorder screen remains available.
- Changes to `restSeconds` affect only the current WorkoutExercise snapshot. Plan template unchanged. ±15 seconds modifies only the currently running global countdown. No snapshot version change; timer metadata remains local in the existing SQLite table.
- Workout duration is calculated live from `startedAt` and saved in the same way on completion. Rest and background time count; no automatic gym check-in. Native rest alarm described below.

## Local reminders and Android notifications (development status)

- `reminders.dart`: separate versioned SQLite configuration with UUID, title, local hour/minute, ISO weekdays 1–7, enabled, sound; rest-end notification and sound configured separately. CAS write protection, not included in training snapshot v1, no server sync or JSON backup of these settings. Invalid entries not overwritten.
- `notification_bridge.dart`: Android MethodChannel; SQLite configuration passed to native AlarmManager adapter after successful commit. Native private preferences hold only the scheduler's required times. No external services.
- `tool/android/`: Kotlin sources copied to generated Android runner by `prepare_platforms.dart`. A BroadcastReceiver schedules next selected weekday in local device time and reschedules following delivery/reboot/time change. Standard notification sound or silent, separate Android channels for reminders and rests. POST_NOTIFICATIONS (API 33+) and optional SCHEDULE_EXACT_ALARM (API 31+); without exact alarm permission, best-effort inexact delivery. OS, Doze, user channels and DND may delay or mute notifications; force stop blocks alarms until next app use.
- Rest alarm uses stored absolute end time; changes, skipping and workout completion update/cancel the alarm. Active workout screen also checks expiry in foreground; native checking prevents duplicate notifications. Windows stores preferences but does not yet trigger OS alarms.

## Brand identity / launcher icons

- `design/brand.dart`: scalable RepLog CustomPainter from central palette tokens; only Tint surface and monochrome Ink outline of the actual Manrope R (wght 800). Shared outline in `design/brand_geometry.dart`, wordmark Manrope ExtraBold. Same geometry in start navigation, profile and theme preview; light/dark follows active design.
- `tool/brand_icons.dart` reads eight light palettes from `theme.dart` and generates Android vector/adaptive icons (centered foreground mark) during runner setup. Eight activity aliases; selected color system set via MethodChannel after theme change is saved. Android 13+: atomic alias activation; on older versions activate new alias first, then deactivate old. `DONT_KILL_APP`; launcher cache or pinned shortcuts may react with delay or require repinning. App ID unchanged. Notifications open real MainActivity, not a possibly disabled alias. Windows retains dynamic in-app logo, not dynamic launcher icon.

New Appearance IDs `iceblue` and `graphite` are additive persistent theme keys. Old IDs unchanged. Regenerating runners also updates previously generated six launcher aliases to eight.

## Frosted glass / floating UI

- `GlassSurface` draws a radius-bounded BackdropFilter (sigma 14/24), translucent unified palette fill with subtle highlight edge and transparent Material layer for touch feedback. Off/high system contrast does not construct the filter. `Design.readableSurfaces` accounts for worst-case black/white compositing for text and outlines.
- `Scaffold.extendBody` lets mobile start navigation and workout dock overlay actual scrolling content. `ScreenBody` consumes lower MediaQuery padding supplied by Scaffold at the list end rather than the viewport boundary. Fixed CTA areas on other screens retain SafeArea. Compact material preview in Appearance uses the same GlassSurface.

## Exercise tutorials / local body representation

- `core/tutorial_catalog.dart`: immutable 166 standard-ID-linked tutorials; `matchTutorial` requires matching known ID/name/equipment type or an unambiguous known name match so renamed custom exercises do not display incorrect instructions. No changes to Snapshot v1, no personal data.
- `design/tutorial_poses.dart`: 131 reusable pairs of normalized 2D joint coordinates, consistent view within each pair; `design/tutorial_figure.dart`: semantically modulated volumetric frosted-glass paths with ordinal muscle role, separate clay equipment drawing, neutral/female/male geometry and optional front/back overview. `screens/tutorial.dart` displays both states and zoom, instructions and legend. No additional network or runtime dependencies.
- `core/body_model.dart` + `AppState.bodyModel`: separate SQLite key `body_model`, validated against female/male/neutral, read before first display and changed only after successful commit. Missing value: optional selection onboarding; Skip stores neutral. Profile → Body representation. Not part of training snapshot, sync or analytics.
- Scope and outstanding expert review: [exercises.md](exercises.md).

## iOS development runner / UI quality

- Generated iPhone runner (bundle ID de.adrian.replog); Swift bridges in tool/ios/AppDelegate.swift, reproducible Dart/Python setup, no manually maintained generated runner. Local UserNotifications, calendar trigger and absolute rest end point, max. 63 routine slots plus rest. iOS icon changes only explicitly through profile; eight opaque 1024px assets from Manrope outline. Reduce Transparency via EventChannel.
- Local SQLite in Application Support; iOS backup exclusion and directory file protection configured. No new cloud, tracking or background entitlements. Privacy/plugin audit pending before publication.
- Shared UI tokens, OKLab color steps, adaptive outlines, concentric corners, tonal elevation; [UI specification](design.md) and [iOS build](release.md).
