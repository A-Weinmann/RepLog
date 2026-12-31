# Navigation and settings

## Approved information architecture

RepLog has three primary destinations, with the same destination order on mobile and desktop:

- **Today (Heute):** quick access to the next workout, the current training summary and recent activity.
- **Training:** plans, exercise library, workout selection and active workout flows.
- **Analysis (Analyse):** Overview (Übersicht), Calendar (Kalender) and Progress (Fortschritt).

The profile (Ich) destination is removed. The gear in the primary app bar opens a standalone Settings (Einstellungen) route on every destination. Back navigation returns to the previous destination and its current state. Desktop uses the existing adaptive navigation rail; mobile retains the existing glass navigation bar.

Analysis owns the single calendar. Calendar shortcuts on Today and Training select its Calendar subsection, rather than opening a separate calendar route. The selected month and day persist while moving between destinations, sections and settings; the Overview and Progress sections share the selected analysis period. Destination state is retained during the current app session, not persisted as new user data.

Settings groups the existing preferences:

- **Personalization:** appearance, body representation, reminders.
- **Data and integrations:** backup and restore, optional server/AI connection.
- **General:** privacy, about RepLog, third-party licenses.

For the existing body representation and backup instructions in the architecture and development guides, replace the former Profile entry point with Settings via the gear.

## Scope of this change

Existing local snapshots, SQLite storage, training plans, completed workouts, preference values, themes and synchronization behavior are unchanged. Analysis uses stored workout data and existing calculations; the calendar includes month totals and historical workout details. No account, personal profile collection, new permission or integration is introduced.

Later work may add training frequency by weekday and month, activity categories, calendar integration and optional personal profile fields only when a specific need is established. This change establishes the navigation architecture for those additions and partially addresses issue #11; it does not implement those features.

## Verification

The navigation widget test uses a synthetic workout in an in-memory database, checks three destinations, shared calendar state and shortcuts, settings/back navigation, shared analysis filters, and desktop rail adaptation. Existing CI checks must pass before merging. Flutter and Dart were unavailable in the editing environment, so local runtime verification was not performed.

RepLog remains a pre-alpha development project; CI build artifacts are for testing, not supported consumer releases.
