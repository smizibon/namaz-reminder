# namaz-reminder (context)

Personal-use, fully local macOS Namaz reminder project.

Current build targets:
- NamazCore: offline core logic (cities, prayer times, schedules, persisted settings)
- NamazReminderCLI: prints prayer times + schedule preview; can print/reset settings path/state
- NamazReminderMenuBar: menu bar app with settings window, adhan test playback, and an in-app popup reminder (Stop/Snooze/Prayed)

Assets:
- Resources/Audio: adhan audio file(s) + attribution (used for local dev playback)

State:
- Settings are stored in a local JSON file (prefers Application Support; falls back to `.namaz-reminder/settings.json` in repo)

Build output:
- Release binaries can be copied into `dist/` for convenient launching.
