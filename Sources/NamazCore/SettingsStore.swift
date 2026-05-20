import Foundation

public final class SettingsStore: Sendable {
    public enum Error: Swift.Error {
        case appSupportUnavailable
        case directoryCreateFailed
        case writeFailed
        case noWritableDirectory
    }

    private let appFolderName: String
    private let fileName: String

    public init(appFolderName: String = "NamazReminder", fileName: String = "settings.json") {
        self.appFolderName = appFolderName
        self.fileName = fileName
    }

    public func settingsFileURL() throws -> URL {
        let dir = try resolveDirectory()
        return dir.appendingPathComponent(fileName, isDirectory: false)
    }

    public func load() -> AppSettings {
        do {
            let url = try settingsFileURL()

            guard FileManager.default.fileExists(atPath: url.path) else {
                return AppSettings.defaults()
            }

            let data = try Data(contentsOf: url)
            var settings = try JSONDecoder().decode(AppSettings.self, from: data)
            settings.normalize()
            return settings
        } catch {
            return AppSettings.defaults()
        }
    }

    public func save(_ settings: AppSettings) throws {
        var normalized = settings
        normalized.normalize()

        let url = try settingsFileURL()
        let dir = url.deletingLastPathComponent()

        let data = try JSONEncoder().encode(normalized)

        let tmp = dir.appendingPathComponent(UUID().uuidString, isDirectory: false)
        do {
            try data.write(to: tmp, options: [.atomic])
            if FileManager.default.fileExists(atPath: url.path) {
                _ = try? FileManager.default.removeItem(at: url)
            }
            try FileManager.default.moveItem(at: tmp, to: url)
        } catch {
            _ = try? FileManager.default.removeItem(at: tmp)
            throw Error.writeFailed
        }
    }

    public func resetToDefaults() throws -> AppSettings {
        let settings = AppSettings.defaults()
        try save(settings)
        return settings
    }

    private func ensureDirectory(_ url: URL) throws {
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) {
            if isDir.boolValue { return }
            throw Error.directoryCreateFailed
        }

        do {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        } catch {
            throw Error.directoryCreateFailed
        }
    }

    private func resolveDirectory() throws -> URL {
        for candidate in candidateDirectories() {
            do {
                try ensureDirectory(candidate)
                return candidate
            } catch {
            }
        }
        throw Error.noWritableDirectory
    }

    private func candidateDirectories() -> [URL] {
        var dirs: [URL] = []

        if let override = ProcessInfo.processInfo.environment["NAMAZ_REMINDER_SETTINGS_DIR"], !override.isEmpty {
            dirs.append(URL(fileURLWithPath: override, isDirectory: true))
        }

        if let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            dirs.append(base.appendingPathComponent(appFolderName, isDirectory: true))
        }

        let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        dirs.append(cwd.appendingPathComponent(".namaz-reminder", isDirectory: true))

        return dirs
    }
}
