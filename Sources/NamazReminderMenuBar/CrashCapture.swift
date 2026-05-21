import Foundation

@MainActor
enum CrashCapture {
    private static var installed = false

    static func install() {
        if !FeatureFlags.loggingEnabled { return }
        if installed { return }
        installed = true

        NSSetUncaughtExceptionHandler { exception in
            Task { @MainActor in
                AppLog.shared.log("crash.uncaught_exception \(exception.name.rawValue) \(exception.reason ?? "-")")
            }
        }
    }
}
