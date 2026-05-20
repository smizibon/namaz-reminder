import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController {
    static let shared = SettingsWindowController()

    private var window: NSWindow?

    func show(viewModel: AppViewModel) {
        let hostingView = NSHostingView(rootView: SettingsView(viewModel: viewModel))

        if let window {
            window.contentView = hostingView
            hostingView.frame = window.contentView?.bounds ?? .zero
            hostingView.autoresizingMask = [.width, .height]
            window.makeKeyAndOrderFront(nil)
        } else {
            let window = NSWindow()
            window.title = "Settings"
            window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            window.setContentSize(NSSize(width: 560, height: 600))
            window.contentMinSize = NSSize(width: 520, height: 520)
            window.contentView = hostingView
            hostingView.frame = window.contentView?.bounds ?? .zero
            hostingView.autoresizingMask = [.width, .height]
            window.center()
            window.makeKeyAndOrderFront(nil)
            self.window = window
        }

        NSApp.activate(ignoringOtherApps: true)
    }
}
