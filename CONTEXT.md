# namaz-reminder (context)

Personal-use, fully local macOS Namaz reminder project.

Current build targets:
- NamazCore: offline core logic (cities, prayer times, schedules, persisted settings)
- NamazReminderCLI: prints prayer times + schedule preview; can print/reset settings path/state
- NamazReminderMenuBar: menu bar app with settings window, adhan test playback, and an in-app popup reminder (Stop/Snooze/Prayed)

Key files (where to look):
- `Package.swift`: SwiftPM manifest
- `README.md`: how to run + UX behavior
- `scripts/make-app.sh`: creates `dist/NamazReminder.app` (click-to-run app bundle)
- `scripts/CONTEXT.md`: packaging script notes
- `Resources/Audio/adhan.mp3`: local adhan audio file (with `ATTRIBUTION.md`)
- `Sources/NamazCore/AppSettings.swift`: settings model + defaults + schema normalization
- `Sources/NamazCore/SettingsStore.swift`: load/save local JSON settings
- `Sources/NamazCore/PrayerTimesEngine.swift`: prayer time calculation wrapper
- `Sources/NamazCore/SchedulePlanner.swift`: builds daily reminder events (primary/escalations)
- `Sources/NamazReminderCLI/main.swift`: CLI entry point
- `Sources/NamazReminderMenuBar/NamazReminderMenuBarApp.swift`: menu bar entry point + popover
- `Sources/NamazReminderMenuBar/SettingsView.swift`: Settings UI (includes testing tools)
- `Sources/NamazReminderMenuBar/SettingsWindowController.swift`: Settings window (kept on top)
- `Sources/NamazReminderMenuBar/LocalReminderCoordinator.swift`: timer scheduling, snooze, prayed/adhan/reminder tracking
- `Sources/NamazReminderMenuBar/PrayerAlertWindowController.swift`: popup (Stop/Snooze/Prayed)
- `Sources/NamazReminderMenuBar/AdhanAudioPlayer.swift`: adhan playback + path resolution
- `Sources/NamazReminderMenuBar/AppLog.swift`: local log file writer for debugging crashes
- `Sources/NamazReminderMenuBar/CrashCapture.swift`: captures uncaught exceptions to the log (enabled by `NAMAZ_REMINDER_LOG=1`)

Assets:
- Resources/Audio: adhan audio file(s) + attribution (used for local dev playback)

State:
- Settings are stored in a local JSON file (prefers Application Support; falls back to `.namaz-reminder/settings.json` in repo)

Build output:
- Release binaries can be copied into `dist/` for convenient launching.
- A click-to-run `.app` bundle can be assembled locally at `dist/NamazReminder.app` (not committed).

Project guardrails (user-corrected pointers):
- Manual fixed location: no CoreLocation permissions; city list is Bangladesh-only and currently Dhaka-focused.
- Locked defaults: Dhaka (`Asia/Dhaka`), Muslim World League, Hanafi, Standard reminder style, snooze 10/20/30; adhan enabled by default.
- Reminder UX: in-app popup (Stop/Snooze/Prayed) + optional adhan; avoid macOS notification center for now.
- Sleep behavior: if Mac is sleeping, adhan should not play; on wake, rebuild schedule; screensaver/lock is OK.
- Menu UI constraint: prayer list must stay exactly 5 compact lines; avoid multi-row SwiftUI layouts that can wrap/reflow.
- Menu meaning: show reminder trigger time (prayer time + offset) in menu; keep actual prayer times in Settings for reference.
- Settings UX: avoid confusing controls (no “Reschedule” button); keep Settings window in front/on top when opened.
- Repo hygiene: `dist/` binaries stay untracked; `.namaz-reminder/` is local runtime state and must remain ignored.
- Engineering: before writing any new function, search the codebase and reuse/extend an existing function if possible (avoid duplicates).
