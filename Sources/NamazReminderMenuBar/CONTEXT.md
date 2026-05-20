# NamazReminderMenuBar (context)

Minimal SwiftUI menu bar app.

Current behavior:
- Shows today’s prayer times in a MenuBarExtra popover
- Popover includes Refresh, Settings, Quit, and adhan test playback UI
- Settings opens an AppKit window hosting SwiftUI settings view
- Settings persist to local JSON and affect the displayed prayer times
- Local scheduling uses in-process timers and shows an on-screen popup with Stop/Snooze/Prayed at prayer times

Next steps:
- optionally migrate the reminder UI to system notifications once this becomes a proper app bundle (Xcode project)
