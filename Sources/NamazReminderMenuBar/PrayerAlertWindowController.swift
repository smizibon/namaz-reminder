import AppKit
import SwiftUI

@MainActor
final class PrayerAlertWindowController {
    static let shared = PrayerAlertWindowController()

    private var window: NSPanel?

    func show(prayerName: String, snoozeOptions: [Int], audioStatus: String?, onStop: @escaping () -> Void, onSnooze: @escaping (Int) -> Void, onPrayed: @escaping () -> Void) {
        let content = PrayerAlertView(
            prayerName: prayerName,
            snoozeOptions: snoozeOptions,
            audioStatus: audioStatus,
            onStop: onStop,
            onSnooze: onSnooze,
            onPrayed: onPrayed,
            onClose: { [weak self] in
                self?.hide()
            }
        )

        let hosting = NSHostingView(rootView: content)

        if let window {
            window.contentView = hosting
            hosting.frame = window.contentView?.bounds ?? .zero
            hosting.autoresizingMask = [.width, .height]
            window.makeKeyAndOrderFront(nil)
        } else {
            let panel = NSPanel()
            panel.title = "Namaz Reminder"
            panel.styleMask = [.titled, .closable]
            panel.level = .floating
            panel.isReleasedWhenClosed = false
            panel.hidesOnDeactivate = false
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            panel.setContentSize(NSSize(width: 420, height: 220))
            panel.contentView = hosting
            hosting.frame = panel.contentView?.bounds ?? .zero
            hosting.autoresizingMask = [.width, .height]
            panel.center()
            panel.makeKeyAndOrderFront(nil)
            window = panel
            self.window = panel
        }

        NSApp.activate(ignoringOtherApps: true)
    }

    func hide() {
        window?.orderOut(nil)
    }
}

private struct PrayerAlertView: View {
    var prayerName: String
    var snoozeOptions: [Int]
    var audioStatus: String?
    var onStop: () -> Void
    var onSnooze: (Int) -> Void
    var onPrayed: () -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Go and do prayer of \(prayerName)")
                .font(.title3)
            if let audioStatus {
                Text(audioStatus)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 10) {
                Button("Stop adhan") {
                    onStop()
                    onClose()
                }
                Button("Prayed") {
                    onPrayed()
                    onClose()
                }
            }
            HStack(spacing: 10) {
                ForEach(snoozeOptions, id: \.self) { m in
                    Button("Snooze \(m)m") {
                        onSnooze(m)
                        onClose()
                    }
                }
            }
            HStack {
                Spacer()
                Button("Close") {
                    onClose()
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
