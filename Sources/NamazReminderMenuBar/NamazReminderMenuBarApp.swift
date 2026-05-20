import NamazCore
import AppKit
import SwiftUI

@main
struct NamazReminderMenuBarApp: App {
    @StateObject private var viewModel = AppViewModel()
    private let buildLabel = "ui-v2"

    init() {
        Task { @MainActor in
            LocalReminderCoordinator.shared.start()
        }
    }

    var body: some Scene {
        MenuBarExtra("Namaz", systemImage: "moon.stars") {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.snapshotText)
                    .font(.system(.body, design: .monospaced))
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
                Button("Test popup in 10s") {
                    LocalReminderCoordinator.shared.testPopup(after: 10, prayer: .fajr)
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
                Text(buildLabel)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
        }
    }
}
