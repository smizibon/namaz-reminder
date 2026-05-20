# NamazCore (context)

Offline core logic:
- Bangladesh city list loader (currently includes Dhaka)
- Prayer time calculation via Adhan (Muslim World League + Hanafi defaults)
- Standard reminder schedule planner (primary + escalations + snooze options)
- Persisted settings model + normalization
- Settings store (local JSON) with safe fallback directory resolution

No macOS frameworks should be required by this module.
