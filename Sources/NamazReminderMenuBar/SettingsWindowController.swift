import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController {
    static let shared = SettingsWindowController()

    private var window: NSWindow?

    func show(viewModel: AppViewModel) {
        AppLog.shared.log("settings.show begin")
        Task { @MainActor in
            await Task.yield()
            self.showNow(viewModel: viewModel)
        }
    }

    private func showNow(viewModel: AppViewModel) {
        AppLog.shared.log("settings.showNow begin")
        defer { AppLog.shared.log("settings.showNow end") }

        let hostingView = NSHostingView(rootView: SettingsView(viewModel: viewModel))
        AppLog.shared.log("settings.hostingView created")

        let window: NSWindow
        if let existing = self.window {
            window = existing
            AppLog.shared.log("settings.window reuse")
        } else {
            let w = NSWindow()
            w.title = "Settings"
            w.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            w.setContentSize(NSSize(width: 560, height: 600))
            w.contentMinSize = NSSize(width: 520, height: 520)
            w.isReleasedWhenClosed = false
            w.level = .floating
            w.collectionBehavior = [.moveToActiveSpace]
            w.center()
            self.window = w
            window = w
            AppLog.shared.log("settings.window created")
        }

        window.contentView = hostingView
        hostingView.frame = window.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]
        AppLog.shared.log("settings.window content set")

        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        AppLog.shared.log("settings.window ordered front")
    }
}
