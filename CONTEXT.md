# namaz-reminder (context)

Personal-use, fully local macOS Namaz reminder project.

Current build targets:
- NamazCore: offline core logic (cities, prayer times, schedules, persisted settings)
- NamazReminderCLI: prints prayer times + schedule preview; can print/reset settings path/state
- NamazReminderMenuBar: menu bar app with settings window, adhan test playback, and an in-app popup reminder (Stop/Snooze/Prayed)

Key files (where to look):
- `Package.swift`: SwiftPM manifest
- `README.md`: how to run + UX behavior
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

Assets:
- Resources/Audio: adhan audio file(s) + attribution (used for local dev playback)

State:
- Settings are stored in a local JSON file (prefers Application Support; falls back to `.namaz-reminder/settings.json` in repo)

Build output:
- Release binaries can be copied into `dist/` for convenient launching.
