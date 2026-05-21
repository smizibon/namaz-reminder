import NamazCore
import AppKit
import SwiftUI

@main
struct NamazReminderMenuBarApp: App {
    @StateObject private var viewModel = AppViewModel()
    @StateObject private var reminderCoordinator = LocalReminderCoordinator.shared
    private let buildLabel = "zibon-v2"

    init() {
        AppLog.shared.start()
        CrashCapture.install()
        AppLog.shared.log("app.start \(buildLabel)")
        Task { @MainActor in
            LocalReminderCoordinator.shared.start()
        }
    }

    var body: some Scene {
        MenuBarExtra("Namaz", systemImage: "moon.stars") {
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Prayer.allCases, id: \.self) { prayer in
                        PrayerStatusRow(
                            prayer: prayer,
                            timeText: viewModel.reminderTimeText[prayer] ?? "-",
                            progress: reminderCoordinator.todayProgress[prayer] ?? PrayerProgress(prayed: false, adhanPlayed: false, reminderCount: 0)
                        )
                        .font(.system(.body, design: .monospaced))
                    }
                }
                Divider()
                HStack {
                    Button("Play adhan") {
                        viewModel.playAdhan()
                    }
                    Button("Stop") {
                        viewModel.stopAdhan()
                    }
                }
                if let err = viewModel.lastAudioError {
                    Text(err)
                }
                if FeatureFlags.testingUIEnabled {
                    Button("Test popup in 10s") {
                        LocalReminderCoordinator.shared.testPopup(after: 10, prayer: .fajr)
                    }
                }
                Button("Refresh") {
                    viewModel.reload()
                }
                Button("Settings…") {
                    SettingsWindowController.shared.show(viewModel: viewModel)
                }
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(12)
            .frame(minWidth: 260, alignment: .leading)
        }
    }
}
