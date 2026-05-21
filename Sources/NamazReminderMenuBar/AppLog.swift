import Foundation
import NamazCore

@MainActor
final class AppLog {
    static let shared = AppLog()

    private let store = SettingsStore(appFolderName: "NamazReminder", fileName: "app.log")
    private var cachedURL: URL?

    func start() {
        if !FeatureFlags.loggingEnabled { return }
        do {
            let url = try store.settingsFileURL()
            cachedURL = url
            rotateIfNeeded(url: url)
            ensureFileExists(url: url)
            log("log.start \(url.path)")
        } catch {
        }
    }

    func log(_ message: String) {
        if !FeatureFlags.loggingEnabled { return }
        let line = "\(timestamp()) \(message)\n"
        guard let data = line.data(using: .utf8) else { return }
        do {
            let url = try logFileURL()
            ensureFileExists(url: url)
            let handle = try FileHandle(forWritingTo: url)
            try handle.seekToEnd()
            try handle.write(contentsOf: data)
            try handle.close()
        } catch {
        }
    }

    func logFilePath() -> String? {
        if !FeatureFlags.loggingEnabled { return nil }
        return try? logFileURL().path
    }

    private func logFileURL() throws -> URL {
        if let cachedURL { return cachedURL }
        let url = try store.settingsFileURL()
        cachedURL = url
        return url
    }

    private func ensureFileExists(url: URL) {
        if FileManager.default.fileExists(atPath: url.path) { return }
        _ = FileManager.default.createFile(atPath: url.path, contents: nil)
    }

    private func rotateIfNeeded(url: URL) {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attrs[.size] as? NSNumber else { return }
        if size.intValue < 1_000_000 { return }

        let rotated = url.deletingLastPathComponent()
            .appendingPathComponent("app.previous.log", isDirectory: false)

        _ = try? FileManager.default.removeItem(at: rotated)
        _ = try? FileManager.default.moveItem(at: url, to: rotated)
    }

    private func timestamp() -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f.string(from: Date())
    }
}
