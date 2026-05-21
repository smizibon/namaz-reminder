import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController {
    static let shared = SettingsWindowController()

    private var window: NSWindow?

    func show(viewModel: AppViewModel) {
        AppLog.shared.log("settings.show begin")
        let hostingView = NSHostingView(rootView: SettingsView(viewModel: viewModel))

        NSApp.activate(ignoringOtherApps: true)

        let window: NSWindow
        if let existing = self.window {
            window = existing
        } else {
            let w = NSWindow()
            w.title = "Settings"
            w.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            w.setContentSize(NSSize(width: 560, height: 600))
            w.contentMinSize = NSSize(width: 520, height: 520)
            w.level = .floating
            w.collectionBehavior = [.moveToActiveSpace]
            w.center()
            self.window = w
            window = w
        }

        window.contentView = hostingView
        hostingView.frame = window.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        AppLog.shared.log("settings.show end")
    }
}
