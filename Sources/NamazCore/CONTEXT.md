# NamazCore (context)

Offline core logic:
- Bangladesh city list loader (currently includes Dhaka)
- Prayer time calculation via Adhan (Muslim World League + Hanafi defaults)
- Standard reminder schedule planner (primary + escalations + snooze options)
- Persisted settings model + normalization
- Settings store (local JSON) with safe fallback directory resolution
- Reminder offsets are clamped to -120m..+120m in settings normalization

Key files:
- `Defaults.swift`: locked defaults (Dhaka/MWL/Hanafi/Standard/snooze options)
- `AppSettings.swift`: settings schema + defaults + normalization/migration
- `SettingsStore.swift`: resolves settings.json path and persists it
- `CityStore.swift`: loads `Resources/bd_cities.json` and supports search
- `PrayerTimesEngine.swift`: calculates prayer times for a city/date/config
- `SchedulePlanner.swift`: builds daily reminder events (primary/escalations)
- `Models.swift`: `Prayer`, `City`, `ReminderEvent`

No macOS frameworks should be required by this module.
