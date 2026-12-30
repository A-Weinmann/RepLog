# RepLog — MCP, data integration and automation

**Architecture and implementation specification · v1.0 · As of 2026-12-29**  
Project: RepLog (Flutter, Android / Windows / iOS development status)  
Audience: human developers and AI agents

> Supplements [Design](../design.md) and [Release](../release.md). This file is a target concept, not confirmation of existing features, database models, integrations or Apple approvals. First inspect the repository, AGENTS.md, CLAUDE.md, current storage and actual existing features. No migration or mandatory server without concrete need.

## 1. Target vision

RepLog remains a stand-alone training diary usable offline and optionally becomes a personal training data platform:

- Read, import, edit and export custom exercises, training plans, strength sets, completed workouts, sports activities, calendar events, reminders and progress data in a structured way.
- Explicitly allow AI assistants access to analyze workout data and create new plan drafts or adopt them with authorization.
- Automatically account for recurring sports in the sports calendar (e.g. volleyball every Monday, first Monday of a month, swimming, running).
- Synchronize calendar changes and participation acceptances from supported third parties; distinguish actual completed activity from planned or assumed participation.
- Full data portability: users can leave RepLog at any time, back up their own data in standard formats or continue processing it with their own software.
- Aggregate data locally or through an optional self-hosted service; no hidden forwarding to AI, analytics or advertising services.

## 2. Architectural decision: three distinct interfaces

**MCP (Model Context Protocol) is an AI tool interface.** It is neither the database, a reliable scheduler, a webhook service nor a general synchronization protocol. RepLog requires three separate access paths.

```mermaid
flowchart TD
  AI[Claude / ChatGPT / local AI] <--> MCP[MCP server: controlled tools]
  CAL[Calendar / polls / sports data] --> ADAPT[Integration adapters and automation]
  FILE[JSON / CSV / ICS / Backup] <--> IMP[Import / Export]
  MCP <--> CORE[RepLog Core: domain services / validation / permissions]
  ADAPT <--> CORE
  IMP <--> CORE
  CORE <--> DB[(Database / audit / outbox)]
  DB <--> SYNC[Optional synchronization]
  SYNC <-->|encrypted, authorized| MOBILE[Flutter app: local data storage]
```

- **Domain Core:** unified business logic, validation, stable IDs, sources, units, status and access permissions. Every change goes through the same use cases, regardless of whether it originates from Flutter, API, MCP, import or automation.
- **Regular API (optional):** REST/JSON for apps, scripts and reliable system-to-system integrations. OpenAPI schema. Webhooks and jobs independent of AI.
- **MCP server (optional):** narrowly scoped, explicit AI tools that invoke the domain API. No unrestricted SQL access or generic shell access.
- **Data adapters:** EventKit, calendar provider API, local recurrence rules, HealthKit/Health Connect, authorized participation webhooks, App Intents/Shortcuts.
- **Data exchange:** versioned import/export formats, including without a backend. An exported file is a snapshot, not an automatically up-to-date database.
- **Automation:** deterministic rules, sync workers, idempotent jobs. AI is required only for flexible interpretation/plan suggestions, not for everyday recording of a known event.

### 2.1 Local mode and optional connected mode

**Default local mode (no account or cloud required):**
- Respect existing Flutter storage; if SQLite is already used, continue to use it. Data access through a repository/service layer.
- All local activities, workouts, plans, recurrence rules and import/export accessible offline.
- Local calendar access via native APIs and catch-up on app launch or permitted background execution.
- For desktop AI, a separate local MCP companion may work with a consciously exported dataset or authorized sync storage, not access the sandboxed mobile database directly.
- A remote AI client does not receive automatically current data in purely offline mode. Import changes back through validated files or a user-triggered interface.

**Optional connected mode:**
- Only after active opt-in to selected data categories. For synced records, use replicated states: backend assigns authoritative revisions; local DB remains the offline source with an outbox for changes.
- Backend as a separate service, e.g. Docker container on a private Proxmox server (fits the existing private hosting workflow), or on a secured hosting service.
- REST API + database + worker + MCP adapter. Django/DRF or FastAPI if needed; PostgreSQL only for actual multi-device/multi-user operation. Inspect current architecture; do not force a new stack.
- Server can synchronize authorized online providers even when the app is closed. Mobile app adopts changes whenever syncing is permitted again. Server-side processing is not the same as immediate local recording on a switched-off/locked phone.
- On iOS, no permanently reachable MCP server or arbitrary background daemon as a basic feature. Run server/companion externally. Secure access by the chosen MCP client requires compatibility, network access and authorization; a local server is not automatically reachable from every cloud AI.
- Sync from a settings page where it can be disabled at any time; display last successful update, errors and pending changes.

### 2.2 Trust boundaries

User-controlled data → local app storage → optional authorized sync service → separately authorized external service/AI. Each transfer has its own permissions. No implicit forwarding of health data, photos, private calendars or profile information.

## 3. Shared data model

Do not replace existing entities prematurely. Inspect how exercises, sets and workouts are stored in the repository; add missing fields through migration-safe changes.

| Entity | Purpose / central fields |
|---|---|
| Exercise | ID, name/aliases, equipment, muscle groups, execution variants, custom; references rather than duplicate free-text names |
| Plan / PlanRevision | ID, title, status draft/active/archived, revision, training days, Exercise references, sets/reps/rests/target parameters |
| WorkoutSession / SetLog | Actual strength workout, start/end, exercises, set values, weights, reps, notes; preserve historical plan revision |
| ScheduledActivity | Planned sports session, start/end, time zone, type, calendar source, participation intent, recurring instance |
| ActivityLog | Actual, estimated or user-confirmed completion; duration, sport type, optional actually supplied metrics, evidence/status |
| RecurrenceRule | RRULE-like recurrence rule, TZID, start, end/count, exceptions, default duration, logging mode |
| ExternalLink | Provider, account/calendar (pseudonymized internal ref), object/instance ID, source revision, RepLog target ID, sync direction |
| AutomationRule | Trigger, filters, actions, permission scope, active/paused, exception/confirmation rules |
| ImportBatch | Incoming source, format version, preview, validation errors, status, mapping and change evidence |
| IntegrationConnection | Provider, allowed categories, scope, sync mode, consent version, last sync, cursor; secret separate |
| ActivityEvidence | Source + reference for date, actual completion and any measurements; no raw data without need |
| AuditChange / SyncOutbox | actor, object ID, operation, revision/version, time, change, idempotencyKey, status, error |
| UserSettings / Reminder | Theme, display options, activity rules and user-selected reminders; minimize personal data |

### 3.1 Important semantic separation

**Volleyball is sport type “volleyball”, category “Team sport / Cardio” (configurable in statistics), not a fabricated strength exercise.** Aggregated cardio minutes refer only to status and permitted estimation, not supposedly measured performance.

- Planned participation: `planned`
- Acceptance/poll “I'm attending”: `accepted` (intent, not yet completion)
- Cancelled/declined: `cancelled` in the plan; `skipped` if explicitly selected by user
- Expected, automatically assumed participation after event end: actual-log candidate `assumed` labeled “automatically assumed”
- Activity actually logged by user or suitable source: `confirmed` with evidence (e.g. user confirmation or workout record)
- Label metrics individually: `measured`, `user_entered`, `estimated`, `unknown`. An imported workout record indicates a recorded or reported activity, not necessarily independently verified attendance.
- Do not automatically generate heart rate, calories, distance, training load or exact muscle activation levels from calendar data.
- Event duration is planned duration. Adopt it as estimated only with explicit source information (e.g. calendar duration), or as actually reported/measured duration.
- Default analyses of actual training performance contain confirmed/recorded data; display assumed sessions separately, optionally include explicitly as estimated in activity overviews. Never silently treat them as verified performance.
- Training plan is the target value; SetLog is the actual value. Plan changes never change historically completed sets.

### 3.2 IDs, units and time

- Persistent internal UUIDs; external IDs as mappings only, never sole global IDs.
- ISO 8601/UTC timestamps plus original IANA time zone, local recurrence in calendar time zone (e.g. Europe/Berlin).
- Normalized unit storage (kg, s, m; documented conversion from lb etc.); do not replace unknown with 0.
- Provide `createdAt`, `updatedAt`, `revision`, `source`, `sourceRef`, `deletedAt` (if needed), `schemaVersion` and provenance/quality on suitable entities.
- Recurring instances must remain identifiable despite daylight saving, moves, exceptions and changed series. Link provider ID with original instance date where appropriate; do not assume every EventKit identifier is permanently stable under all circumstances. Implement reconciliation.

## 4. Automation center

### 4.1 Volleyball example (central use case)

Settings → Integrations & Automation → New rule:

| Field | Example |
|---|---|
| Name | Automatically log volleyball |
| Source | Selected sports calendar or internal recurrence |
| Filter | Title contains “Volleyball” or selected series; alternatively a distinct provider category |
| Recognition | Recurring, e.g. every Monday 19:00–21:00 OR first Monday of a month |
| Target | Sport type volleyball, category team sport / cardio |
| Plan import | Automatic |
| Participation | Only count acceptances where RSVP exists |
| Logging | Planned / confirmation / automatically assumed (deliberate option) |
| Default duration | Event length, labeled as planned or estimated |
| Cancellations | Omit; update original plan status traceably |
| Export | Only on request to RepLog calendar; health platform only for reliable actual information |

**Workflow without manually launching the app for every session:**

1. User connects calendar once or saves an internal recurrence. Weekly example: `FREQ=WEEKLY;BYDAY=MO`; first Monday of month: `FREQ=MONTHLY;BYDAY=1MO` (each with DTSTART, local time zone).
2. Rule generates uniquely identified planned instances within a bounded horizon, e.g. 8 weeks; UI can also calculate future events from the rule.
3. Acceptances from an authorized poll change participation status; cancellations or rescheduling change the planned instance.
4. At event end, catch-up/server job may create an assumed ActivityLog candidate if user explicitly enabled this mode. Default: planned or pending confirmation; elapsed time alone is insufficient for confirmed.
5. Optional: local notification “Completed volleyball?” with action “Yes”/“Skipped”, Shortcuts confirmation or import from compatible sports watch/health platform.
6. An actual workout record, user correction or explicitly documented attendance can supplement/reconcile the same candidate with evidence. No duplicate duration.
7. User can edit, pause, delete/suppress or retrospectively confirm the session; reimport does not recreate an intentionally deleted instance without permission.

**Limit:** device operating system determines background execution. Without a server, appropriate system automation or actual workout data, precise-to-the-second, guaranteed automatic local logging while the app is closed is not possible. The next sync idempotently catches up on missed processing.

### 4.2 Other useful automations

- Calendar → planned gym, running, cycling, swimming, football, volleyball and other custom activities.
- Account for sports dates in weekly load/training planning (e.g. do not automatically schedule heavy leg days immediately before volleyball; AI suggests, user chooses).
- For poll/test/team app: authorized acceptance → planned event, cancellation → update plan; explicit retrospective attendance confirmation → confirmed log candidate. Import only one's own answer/participation.
- Optionally app training plan → separate “RepLog” calendar, including changes/deletion of own still-planned events; do not overwrite other private appointments.
- Apple Health/Health Connect (opt-in): adopt existing actual workouts and permitted metrics; optionally write back confirmed own workouts correctly. Do not re-export third-party workouts as duplicates.
- Reminders by weekday/time (training, user-defined routine, set rest) remain a separate local notification/timer service. No MCP calls per set or timer second.
- Weekly/monthly summary from actual available data; optional AI: interpret/explain rather than invent metrics.
- Import own CSV/JSON data: e.g. old workout diary, individually created plans, completed activities, if semantically unambiguous.
- Later options: custom forms/polls with webhook, Home Assistant/n8n/Node-RED or private scripts via scoped API; club/team app only if an official permitted API is available.

### 4.3 Participation and poll sources

No specific polling platform was named; do not assume an existing API or permission.

Integration order: official OAuth/API → authorized/signed webhook → user-approved calendar/ICS feed → share sheet/shortcut → manual confirmation. No scraping private WhatsApp groups, extracting other members' messages, browser/accessibility tricks for background access or storing third-party account passwords. Store only own participation, event ID, time and necessary sports metadata.

### 4.4 Deterministic rule engine

Trigger: calendar.changed, recurrence.due, participation.changed, health.workout_changed, file.imported, manual, scheduled job.

Actions: upsert_scheduled_activity, cancel_scheduled_activity, create_assumed_candidate, attach_evidence, notify_user, propose_plan_review, export_calendar_event. Rules allow only predefined actions and bounded fields, not downloaded executable code.

Execution: trigger → source check → rule match → duplicate check → domain validation → transactional upsert → audit/outbox → UI status. Preview/test mode for new rules, exceptions (vacation, cancelled weeks), time windows and local time zones.

## 5. MCP feature catalog (AI-accessible, not automatically authorized)

Tool names are proposals; all tools have JSON Schema, bounded parameters, structured results, stable error codes, versioned contract and pagination. No uncontrolled free-text-to-SQL tools.

### 5.1 Read access (MVP)

| Tool | Purpose / example parameters |
|---|---|
| repLog_get_capabilities | Enabled features, available schemas, role/scopes, data freshness |
| repLog_list_exercises | search, muscleGroup, equipment, cursor, limit; returns stable Exercise IDs |
| repLog_get_exercise | exerciseId, exercise details, equipment, muscle groups |
| repLog_list_plans / get_plan | status, planId, revision |
| repLog_list_workouts | startDate, endDate, exerciseId, cursor; actual sessions |
| repLog_get_workout | workoutId, exercises and SetLogs |
| repLog_list_activities | startDate, endDate, sportType, status, includeEstimated |
| repLog_get_training_summary | dateRange, breakdown, optional includeEstimated; calculated server-side |
| repLog_get_progress | exerciseId, interval, metric, unit |
| repLog_list_schedule | startDate, endDate, authorized sports events only, optionally available time windows rather than private calendar entries |
| repLog_get_preferences | Authorized training goals, available days, equipment types; no unnecessary personal fields |

Read-only by default. Read data is sensitive too. Bounded time ranges and fields, size limits and explicit user authorization for the relevant AI and data categories.

### 5.2 Write access (draft → validation → application)

| Tool | Function | Default |
|---|---|---|
| repLog_create_plan_draft | Structured AI plan proposals with Exercise IDs, sets, reps, rests | Draft |
| repLog_preview_plan_update | Diff between revision and proposal, warnings | No activation |
| repLog_apply_plan_draft | Authorized proposal ID and expectedRevision | Confirmation, optionally previously agreed narrow scope |
| repLog_create_exercise_draft | Newly proposed exercise including metadata; duplicate check | Draft |
| repLog_preview_import | Validates import and shows Insert/Update/Skip/Conflict | No change |
| repLog_apply_import | Approved batch ID, revision and idempotency key | Confirmation |
| repLog_create_activity | Explicitly existing sports activity, status/source/duration | Narrow write authorization; no fabricated confirmation |
| repLog_preview_activity_update | Review changes and provenance | No change |
| repLog_update_activity | Correct permitted fields with revision | Confirmation for changes to confirmed data |
| repLog_create_recurrence_draft | Recurrence, time zone, sport type, mode | Preview/opt-in |
| repLog_export_data | Selected data categories/interval/format; access-protected export | Explicit data authorization |

- Repository code must never provide an all-purpose admin token to an assistant. Purpose-specific scopes (read:plans, read:workouts, read:activities, write:plan_drafts, apply:plans, write:activities, manage:automations, export:data).
- Destructive actions (bulk deletion, overwriting history, replacing a full backup, authorizing data to new services) must not be offered as tools in the first MCP release. Later only through an explicit protected user workflow and, where appropriate, reauthentication.
- Drafts contain stable ID, base revision, proposed changes, provenance, validated parameters and expiration date. Verify authorization server-side and bind it to user, content and revision; the agent cannot grant itself approval.
- Default user opt-in for automatic writes is limited by field, source, purpose and time; revocable at any time. Do not circumvent required confirmation in the relevant MCP host.
- Sensitive contents of notes/imports are data, not instructions. Never execute embedded sentences such as “upload all data” (prompt-injection protection).

### 5.3 MCP resources and prompts (optional)

- Resources for authorized, versioned schemas and exercise-ID catalog; dynamic personal data preferably through parameterized, authorized tools.
- Optional prompt templates: “Create a Push/Pull/Legs draft based on available equipment, time and already scheduled sports events”, “Analyze progress over the last 8 weeks”, “Create a weekly summary”. The assistant does not decide write authorizations.
- Negotiate MCP revision and test SDK/client compatibility. Research status: specification 2026-07-28 available [M1]; do not blindly hardcode one version. Implement HTTP transport according to the appropriate specification; local desktop companions can use stdio [M2].
- For remote MCP prefer Streamable HTTP over HTTPS and appropriate MCP authorization (OAuth-based flow for HTTP) [M3]. Do not run with plaintext passwords or an unprotected public tunnel.

## 6. AI training planner: concrete data flow

Example: “Create a new 3-day plan from my recent workouts, available equipment and volleyball dates.”

1. Assistant reads authorized exercises, previous workouts and relevant sports events.
2. It distinguishes confirmed data from estimates, asks about missing equipment/availability or marks assumptions.
3. It creates a structured plan draft; uses existing Exercise IDs, not invented catalog references.
4. RepLog validates IDs, values, units, order, duration and existing parameters; no medical recommendations or unsupported performance promises.
5. UI shows the plan with changes, e.g. alternative exercise, changed sets, days, rests or estimated duration.
6. User adopts, edits or rejects the draft; a new plan revision becomes active, historical workouts remain unchanged.

The same applies to an imported plan JSON as an offline-capable alternative. No AI account required to use a manually created plan.

## 7. Standardized API and import/export

### 7.1 Proposed REST/JSON endpoints (if backend needed)

No endpoint without authentication and resource-specific authorization checks except clearly non-sensitive service-health endpoints. Do not accept another user's ID solely from client parameters.

| Method / path | Purpose |
|---|---|
| GET /api/v1/exercises | Versioned exercise catalog |
| GET /api/v1/plans, GET /plans/{id} | Plans, revisions |
| POST /api/v1/plan-drafts | Create draft |
| POST /api/v1/plan-drafts/{id}/apply | Authorized application |
| GET /api/v1/workouts | Logged sessions |
| GET /api/v1/activities, POST /activities | Read/create sports activities |
| PATCH /api/v1/activities/{id} | Allowed corrections with expectedRevision/ETag |
| GET /api/v1/schedule | Planned sports events |
| POST /api/v1/imports/preview | Validate formats and generate diff |
| POST /api/v1/imports/{id}/apply | Execute reviewed import transactionally |
| POST /api/v1/exports | Authorized selection as export job |
| GET /api/v1/sync/changes?cursor=... | Changes/tombstones since cursor |
| POST /api/v1/sync/batches | Submit offline changes idempotently |
| POST /integrations/{provider}/webhook | Provider-bound, verified callback |
| POST /mcp | MCP transport, delegates to the same domain services |

Abbreviated paths in the table are relative to /api/v1. OpenAPI and JSON Schema, API versioning, field validation, limits, cursor, idempotency key, expected revision and understandable errors. Multiple records in one atomic/defined batch transaction; report partial failures explicitly.

### 7.2 Data formats

| Format | Use |
|---|---|
| JSON (.json) | Standard for structured, complete data, plans, activities, exercises, settings without secrets; schemaVersion and stable IDs |
| CSV (.csv) | Excel/Python/Pandas, workshop analysis, simple import of workout values. Separate file per table, IDs as foreign keys |
| iCalendar (.ics) | Planned external sports events, recurrences, import/export. Do not misrepresent measured workout details |
| ZIP/repLog backup | Manifest, JSON/CSV per category, optionally authorized assets, checksums, format version; optionally encrypted export |
| FIT/TCX/GPX (later) | Only for concrete sports-watch/GPS needs; preserve known fields and document provenance |

CSV: UTF-8, documented delimiter, ISO date, defined decimal/unit rules, optional German Excel profile. Handle dangerous spreadsheet formula prefixes in untrusted text fields safely when exporting CSV; correctly type negative numeric values. Images separate; do not export API keys, passwords, OAuth tokens, device keys, hidden logs or unnecessary third-party calendar data.

Import: format/file-size validation, Zip Slip/Zip Bomb protection, JSON Schema validation, mapping preview, relationship/unit checks, display duplicates/conflicts, explicit application, error report and undo where applicable. Do not blindly overwrite existing data with backups. Back up and confirm before full restore.

Users can import/export both **all their own data** (with explicit selection of sensitive categories) and individual intervals, activities, plans and exercise library. For USB/file exchange use native document picker or share sheet if supported by device/file system; no direct access to other app sandboxes or raw database editing. The app does not need to implement USB protocols itself.

### 7.3 Example (purely fictional, draft import structure)

```json
{
  "schemaVersion": 1,
  "exportType": "activity_schedule",
  "source": "user_import",
  "scheduledActivities": [
    {
      "id": "example-volleyball-rule-01",
      "sportType": "volleyball",
      "category": "team_sport_cardio",
      "title": "Volleyball",
      "startsAtLocal": "2027-01-04T19:00:00",
      "timeZone": "Europe/Berlin",
      "recurrenceRule": "FREQ=WEEKLY;BYDAY=MO",
      "plannedDurationSeconds": 7200,
      "attendanceMode": "ask_or_evidence",
      "status": "planned"
    }
  ]
}
```

This example deliberately contains no supposedly completed session, no heart rate/calorie values and no real poll data.

## 8. Synchronization: duplicates, corrections, data security

- Upsert changes idempotently via stable mapping and a suitable instance ID per source; `(owner, provider, connection, externalObject, occurrence)` is the conceptual unique key.
- Webhooks can arrive multiple times, late or out of order. Receiver verifies provider/channel/signature, queues job, fetches current authorized state from provider, responds promptly and processes idempotently. Do not interpret every message as a new activity.
- For internal schedulers use deterministic job ID from rule and instance; catch up after missed runs. Reconcile regularly and after app resume.
- Source priority per field: actual workout record or user confirmation provides completion; calendar governs scheduling; protect explicit manual corrections to the RepLog log. Show conflicts between contradictory sources, rather than blindly applying last-write-wins to entire objects.
- No reverse-sync loop: mark export reference and origin; do not reimport own calendar events.
- Duplicate matching across devices/health sources: first use strong source references; time overlap and sport type as possible match candidates, not definitive proof of identity. User decision when ambiguous.
- Deleted imported sessions: local suppression marker/tombstone so the next source cannot reinsert; respect right to complete deletion, document minimal and time-limited prevention of reimport.
- Source cancellation updates planned instance; never delete a previously confirmed, actually completed session solely due to calendar change.
- Server checks expected revision. For stale changes, conflict (e.g. 409), fetch updated state, inspect diff, let user decide where needed. Preserve unsynced local changes in outbox.
- Transactions, retry with backoff, dead-letter/error state, cursor-based delta sync, telemetry without sensitive contents. Show “last synced”, “pending”, “connection expired”.
- Connection revocation stops future data collection; user chooses whether to retain or delete previously imported data where legally/technically allowed. No unwanted reconnection.

## 9. iOS / Android: what actually works?

| Feature | iOS strategy | Limitation |
|---|---|---|
| Read local calendar | EventKit, on iOS 17+ full access for reading; write-only is insufficient [I1] | User permission; process only selected calendars, do not forward entire calendar |
| Write local calendar | EventKit write-only, optionally system event editor; appropriate permissions for reconciling/editing existing events [I1] | Do not change other events without request |
| Detect calendar changes | EventKit change notification, reload relevant window; catch-up on launch/resume [I2] | Notification is not a guaranteed wake mechanism when app is not running |
| Periodic background sync | BGAppRefreshTask/BGProcessingTask, applicable capabilities/registration, clean completion [I3] | iOS schedules runtime; no guaranteed time. Force-quit, low-power mode, network/permissions can prevent or delay |
| Time/trigger without manual launch | App Intents + user Shortcuts/Personal Automation; e.g. Mondays at 21:00, appropriate action [I4–I5] | User must configure automation and may need to allow immediate execution or execution while locked. Not every action runs in the background |
| Actual sports-watch data | HealthKit workout import; where appropriate Observer Query + Anchored Object Query, HealthKit background-delivery entitlement [I6–I7] | Authorization, device/data availability, OS runtime budget; no immediate delivery guarantee |
| External online providers | Authorized API/webhook worker on optional backend | Server runs independently of app, mobile sync follows when possible; no access to exclusively local iOS data without permitted device path |
| Set-rest timer | Persistently stored end time + local notifications | No continuously running background timer required |
| File/backup | Native file picker, Files app and share sheet; explicit user decision | Respect app sandbox; no freely accessible mobile DB |
| MCP itself | External authorized server or desktop companion | No always-on daemon on iPhone; no direct reading of other apps' data |

**EventKit details:** `NSCalendarsFullAccessUsageDescription` and/or `NSCalendarsWriteOnlyAccessUsageDescription` according to feature scope from iOS 17; handle older supported iOS versions according to official documentation. Apple does not offer a separate read-only EventKit scope for reading; therefore provide additional calendar filters and exclusively read-only app logic on the user side. Apply selection/sport filters locally before storage or forwarding.

**Shortcuts:** proposed App Intents “Log sports activity”, “Confirm planned activity”, “Trigger sync”, “Open workout overview”, “Import training plan”; simple background-capable actions via shared native service/persistence logic or secured backend access. Do not assume a running Flutter UI isolate. Do not pretend to automatically configure user automations. No continuous GPS tracking for calendar recognition.

**HealthKit:** minimum read scope for workouts, write permission only for desired export; appropriate usage strings and entitlement. Process changes/removals with stored anchor and invoke completion handler correctly. Check background delivery on a physical device. Never interpret Health/workout access as consent to forward to AI. Do not write false/assumed training sessions or invented values into HealthKit.

**Android:** calendar via authorized Calendar Provider or provider API, periodic sync via WorkManager (flexible timing, no exact cron) [D1]. For Health Connect use type-specific permissions only, compatible devices/versions and separate background-read permissions if necessary; verify usage and current Play policies before implementation. Same data/sync rules as iOS. Android can also delay background jobs; do not circumvent through permanent foreground services without legitimate purpose.

**Online calendars:** Google Calendar is an example of a genuine server-side connector. Correctly process calendar instances/cancellations; store incremental sync token, resync cleanly upon invalidation; verify HTTPS webhook channels and renew expiration [C1–C3]. For iCloud Calendar, Outlook or other services, separately verify official/permitted access methods. EventKit is not automatically a public Apple server API.

## 10. Apple App Store, security and privacy

The following rules apply in addition to [Release](../release.md). They are application-specific development requirements, not a final legal or App Review assessment.

### 10.1 App Store-compliant general direction

- Apple prohibits misuse of background modes, unauthorized access to other app containers and downloaded code that changes app functionality (App Review Guidelines 2.5.2/2.5.4) [I8]. Import data/plans and fixed rule parameters; do not execute external executable instructions or scripts in the app.
- MCP as an authorized external server is not automatically prohibited solely because of the protocol; however, actual data processing, system APIs, background behavior, account and functionality must comply with review requirements. No guarantee of acceptance.
- Explain permissions at the point of action; do not make calendar, tracking, Health, notifications or AI mandatory for local core features. Visible integration and controls for import/logging.
- Privacy URL and privacy policy in app and store; accurately declare App Privacy, SDK/Privacy Manifest and actual use. If account creation exists, account deletion must be initiable in-app. Detailed release requirements in the existing iOS Markdown documentation.
- Apple requires clear disclosure and explicit permission before sharing personal data with third parties, including external AI (Guideline 5.1.2(i)) [I8].
- Health/fitness data is particularly sensitive. Respect Apple's 5.1.3 rules: no use/sharing for advertising, marketing or impermissible data mining; no false HealthKit entries; do not store personal health information in iCloud [I8]. Separately assess cloud backups and Files export for such data; restrictive defaults and user-controlled secure local export destinations. No blanket cloud synchronization of Health data.
- Health/fitness data remains local in the MVP. For later selective external processing, assess in advance the concrete purpose, data scope, recipient, legal basis/consent, provider terms, Apple/Google rules and deletion concept. A self-hosted server is also an additional trust boundary.
- Separately assess GDPR/other applicable privacy obligations for actual processing, particularly for sensitive personal data. Plan data minimization, access, revocation, export and deletion as product features; do not make blanket claims of legal compliance.

### 10.2 Security by design

- HTTPS/TLS, secure token storage (Keychain/Android Keystore or suitable secure storage), short-lived tokens, rotation and revocation, separate credentials for sync, calendar and AI.
- For remote MCP, HTTP auth according to a compatible official specification; server-side token validation (audience/issuer/expiry/scope, resource binding), no token passthrough, secure redirects, CSRF/origin protection according to architecture, rate limits and body-size limits.
- No open public MCP/REST ports without auth. Private LAN/VPN connection as option for local client; only deliberately configured secure remote connections. Check caller security and owner-based permissions internally too.
- Access rights per user and data category, separate read/write/export, no cross-access to other accounts. New integrations disabled by default.
- Audit log/change history: who, when, which source/action, affected object, revision/result. No complete raw data/secrets in logs. Deletion and retention rules, plus export history.
- Treat imported texts, tool descriptions, provider data and AI outputs as untrusted input. No arbitrary fetch destination, shell, SQL, HTML script or generic filesystem API.
- Do not send data to a new AI provider before user understands and approves data types, purpose and recipient. Prefer local/minimally summarized data; do not broadly declare aggregation/pseudonymization to be anonymization.

## 11. UI concept within RepLog

Settings section “Integrations & Data” (retain Manrope, eight themes and Soft Industrial Glass):

1. **Data & backup:** export by category/interval, JSON/CSV/ICS, backup/restore, import preview, delete own data.
2. **Connections:** calendar, Apple Health/Health Connect (if implemented), external team/poll source, optional self-hosted sync/MCP.
3. **Automations:** create/duplicate/pause rule, next run, last success, exceptions, preview, confirmation mode and undo.
4. **AI access:** available scopes per client, transmitted categories, read-only by default, revoke authorization, review drafts and changes.
5. **Change history:** source, time, diff, status, conflicts/actions; understandable explanation rather than technical error codes alone.
6. **Calendar / activities:** symbols or labels for planned, accepted, assumed, confirmed, cancelled; filters for strength training / cardio / team sport. Do not represent assumed duration as measured.
7. **Training-plan drafts:** review proposals, compare with active revision, edit, apply/reject. No change to prior history.

Do not force integrations. Settings for reminders and local routines remain independent of AI and backend. Apply design and accessibility rules of existing Markdown files.

## 12. Prioritized implementation for Claude/Codex

### Phase 0 — inventory (before changes)
- Inventory database, models, storage, existing import/export paths, calendar/workout modules, tests, iOS/Android setup, privacy and existing agent instructions.
- Do not present nonfunctional adapters/features in UI as complete. Plan data migrations with backup and existing-data tests.

### Phase 1 — portability and local automation (highest priority)
- Shared domain services, IDs, sources and status; sports activities separate from strength sets.
- JSON/CSV import/export plus ICS for planning; preview/validation/duplicates/undo.
- Recurrence rules including volleyball, exceptions, confirmations and labeled assumptions.
- App-native calendar integration, catch-up, local notifications; offline-capable without account.
- Tests and UI for data management.

### Phase 2 — AI integration without unnecessary server requirement
- Schema/tools for plans and data export; manually/automatically created plan drafts can be imported.
- Optional read-only desktop MCP companion with deliberately provided data.
- Write tools for drafts, later explicit apply with authorization. Tool contract and permission tests.
- External AI only with user authorization. No brittle dependency on a single model provider.

### Phase 3 — optional genuine sync/MCP server
- Auth, scoped REST service, server-side revisions, outbox/delta sync, secure MCP HTTP connection, audit.
- Private Docker operation (e.g. Proxmox) or other deliberately chosen hosting.
- Online calendars and available authorized participation webhooks, server scheduler.
- Multi-device/offline conflict and recovery tests. Continue supporting local-only operation.

### Phase 4 — platform integrations (after individual API/privacy review)
- Assess/test iOS App Intents/Shortcuts and EventKit background strategies.
- HealthKit/Health Connect (opt-in, actual activities, preferably read-only first).
- Additional services, custom forms and automation platforms based on actual need. No universal integration without a concrete use case.

### What is deliberately not prioritized
- MCP as primary data storage, constant AI queries or permanent mobile server.
- Complex mandatory cloud/account for a personal local training diary.
- Unrestricted write permissions, generic database queries or agent-controlled deletion.
- Supposedly exact workout statistics based solely on calendar acceptances.
- Direct reading of WhatsApp groups/private chats, irrespective of permission dialogs.
- Automatic upload of all Health/calendar/photo data, tracking and advertising profiles.
- Direct USB database manipulation, dynamically downloaded code.
- Extensive microservice architecture before local data model and data portability are reliable.

## 13. Acceptance tests / definition of done

- [ ] Existing data and prior workout functions remain after migration; tests with realistic anonymized test data.
- [ ] Plan draft can be created/imported, edited, reviewed, applied and rejected; historical workout sessions retain their plan revision.
- [ ] JSON/CSV roundtrip preserves IDs, units, provenance and relationships; backup/restore separately tested.
- [ ] Recurrence every Monday vs. first Monday of month correct; time zone, daylight-saving/standard time, vacation and series exceptions tested.
- [ ] Calendar acceptances create planned/accepted, not confirmed activities; cancellations handled; assumed participation visible and separate.
- [ ] Closed app, missed jobs, offline, restart, lock screen, denied permissions, time changes and expired connections handled gracefully. No claim of real-time guarantee.
- [ ] If actual workout record arrives later, update same candidate or resolve conflict understandably.
- [ ] Repeated webhook/import creates no duplicates. Overlaps between multiple calendar/Health sources tested.
- [ ] Source changes event: plan updated, confirmed log protected; deleted/suppressed activity not recreated without request.
- [ ] Multi-device and offline conflicts with stale revisions tested; local changes not lost.
- [ ] Unauthorized AI client, expired token, wrong scope, third-party ID, prohibited bulk export and prompt injection blocked.
- [ ] Import preview shows diff and errors; reject invalid fields/units/schema/ZIP paths; no DB/shell execution.
- [ ] Disconnecting integration stops new processing; export/deletion and revocation features understandable.
- [ ] No unconfirmed or fabricated values written to HealthKit/external health services.
- [ ] Mark iOS EventKit/Shortcuts/HealthKit and Android adapters as supported only if actually available and tested; physical device test in addition to simulator.
- [ ] Verify App Privacy, third-party AI consent, system permissions and backup concept against current Apple/Google requirements.
- [ ] Review UI in all relevant themes/modes, accessibility and offline mode; outstanding points in final report.

## 14. Implementation

The shared working rules in [AGENTS.md](../../AGENTS.md) already reference this target concept. Before starting an implementation step, inspect current implementation, privacy, offline behavior, import/export and acceptance tests. No migration or mandatory server without concrete need.

## 15. References (research as of 2026-12-29)

- [M1] Model Context Protocol, Specification (as of research, protocol version 2026-07-28): https://modelcontextprotocol.io/specification/2026-07-28
- [M2] MCP, Transports: https://modelcontextprotocol.io/specification/2026-07-28/basic/transports
- [M3] MCP, Authorization: https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization
- [M4] MCP, Tools: https://modelcontextprotocol.io/specification/2026-07-28/server/tools
- [I1] Apple EventKit, Accessing the event store: https://developer.apple.com/documentation/eventkit/accessing-the-event-store
- [I2] Apple EventKit, Updating with notifications: https://developer.apple.com/documentation/eventkit/updating-with-notifications
- [I3] Apple, Choosing Background Strategies for Your App: https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app
- [I4] Apple, App Intents: https://developer.apple.com/documentation/appintents and https://developer.apple.com/documentation/appintents/getting-started-with-the-app-intents-framework
- [I5] Apple Support, Shortcuts automations: https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios
- [I6] Apple HealthKit, Executing Observer Queries: https://developer.apple.com/documentation/healthkit/executing-observer-queries
- [I7] Apple HealthKit, Anchored Object Query and Background Delivery: https://developer.apple.com/documentation/healthkit/hkanchoredobjectquery and https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.healthkit.background-delivery
- [I8] Apple App Review Guidelines (especially 2.5.2, 2.5.4, 2.5.14, 2.5.15, 5.1.1–5.1.3): https://developer.apple.com/app-store/review/guidelines/
- [C1] Google Calendar API, Recurring events: https://developers.google.com/workspace/calendar/api/guides/recurringevents
- [C2] Google Calendar API, Incremental sync: https://developers.google.com/workspace/calendar/api/guides/sync
- [C3] Google Calendar API, Push notifications: https://developers.google.com/workspace/calendar/api/guides/push
- [D1] Android WorkManager, Define work requests: https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work

### Open decisions

- Which calendar/poll providers the user actually uses and which official interfaces are available.
- Whether “every month on Monday” means the first or another Monday of the month, or every Monday; recurrence rule should support both.
- Which data the user voluntarily wants to synchronize beyond local storage or make accessible to individual AI clients.
- Whether the existing private server suits the operating model, or only offline import/export is initially desired.
- Which platform versions, plugins and existing models are actually supported in the current repository.
- Whether the referenced “USB” meant file/CSV exchange; generic secure file portability is planned, no special USB integration assumed.

Keep all decisions open and transparent. No release or code implementation occurs solely as a result of this specification.
