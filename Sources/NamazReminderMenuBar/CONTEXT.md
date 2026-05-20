# NamazReminderMenuBar (context)

Minimal SwiftUI menu bar app.

Current behavior:
- Menu popover shows 5 compact prayer lines with status markers (adhan/reminders/prayed)
- Settings opens an AppKit window hosting SwiftUI settings view (kept on top)
- Settings persist to local JSON and affect the displayed prayer times
- Local scheduling uses in-process timers and shows an on-screen popup with Stop/Snooze/Prayed at prayer times

Key files:
- `NamazReminderMenuBarApp.swift`: MenuBarExtra entry + popover layout
- `PrayerStatusRow.swift`: one-line compact row rendering for each prayer
- `AppViewModel.swift`: loads settings, calculates prayer times, exposes formatted times for UI
- `SettingsView.swift`: Settings UI + Testing section (test popup, play/stop adhan, mark prayed)
- `SettingsWindowController.swift`: AppKit window creation + foreground/floating behavior
- `LocalReminderCoordinator.swift`: timer scheduling, snooze, prayed tracking, reminder count, adhan-played tracking
- `PrayerAlertWindowController.swift`: popup window shown at reminder time
- `AdhanAudioPlayer.swift`: AVAudioPlayer wrapper + adhan path resolution

Next steps:
- optionally migrate the reminder UI to system notifications once this becomes a proper app bundle (Xcode project)
