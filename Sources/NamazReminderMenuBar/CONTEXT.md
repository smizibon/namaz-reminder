# NamazReminderMenuBar (context)

Minimal SwiftUI menu bar app.

Current behavior:
- Menu popover shows 5 compact prayer lines with status markers (adhan/reminders/prayed)
- Menu time shown is the reminder trigger time (prayer time + offset) to focus on reminding
- Settings opens an AppKit window hosting SwiftUI settings view (kept on top)
- Settings persist to local JSON and affect the displayed prayer times
- Local scheduling uses in-process timers and shows an on-screen popup with Stop/Snooze/Prayed at prayer times
- Offset adjustment uses ±5 minute buttons with a -120m..+120m range
- Testing UI is hidden by default and can be enabled with `NAMAZ_REMINDER_TEST_UI=1`
- App crash/debug logs are disabled by default and can be enabled with `NAMAZ_REMINDER_LOG=1` (Settings open is logged)

Key files:
- `NamazReminderMenuBarApp.swift`: MenuBarExtra entry + popover layout
- `PrayerStatusRow.swift`: one-line compact row rendering for each prayer
- `AppViewModel.swift`: loads settings, calculates prayer times, exposes formatted times for UI
- `SettingsView.swift`: Settings UI; reminder offsets table shows prayer time + offset + calculated reminder time; includes Testing tools
- `SettingsWindowController.swift`: AppKit window creation + foreground/floating behavior
- `LocalReminderCoordinator.swift`: timer scheduling, snooze, prayed tracking, reminder count, adhan-played tracking
- `PrayerAlertWindowController.swift`: popup window shown at reminder time
- `AdhanAudioPlayer.swift`: AVAudioPlayer wrapper + adhan path resolution
- `FeatureFlags.swift`: feature flags (currently: testing UI)
- `AppLog.swift`: app log writer
- `CrashCapture.swift`: writes uncaught exceptions to the log (only when logging is enabled)

Next steps:
- optionally migrate the reminder UI to system notifications once this becomes a proper app bundle (Xcode project)
