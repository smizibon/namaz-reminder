import AVFoundation
import Foundation

@MainActor
final class AdhanAudioPlayer: NSObject {
    static let shared = AdhanAudioPlayer()

    private var player: AVAudioPlayer?

    func playAdhan() throws {
        guard let url = resolveAdhanURL() else {
            throw Error.fileNotFound
        }

        let p = try AVAudioPlayer(contentsOf: url)
        p.delegate = self
        p.prepareToPlay()
        p.play()
        player = p
    }

    func stop() {
        player?.stop()
        player = nil
    }

    private func resolveAdhanURL() -> URL? {
        if let override = ProcessInfo.processInfo.environment["NAMAZ_REMINDER_ADHAN_PATH"], !override.isEmpty {
            let url = URL(fileURLWithPath: override, isDirectory: false)
            if FileManager.default.fileExists(atPath: url.path) { return url }
        }

        if let exe = Bundle.main.executableURL?.deletingLastPathComponent() {
            let besideExe = exe
                .appendingPathComponent("Resources", isDirectory: true)
                .appendingPathComponent("Audio", isDirectory: true)
                .appendingPathComponent("adhan.mp3", isDirectory: false)
            if FileManager.default.fileExists(atPath: besideExe.path) { return besideExe }

            let parent = exe.deletingLastPathComponent()
                .appendingPathComponent("Resources", isDirectory: true)
                .appendingPathComponent("Audio", isDirectory: true)
                .appendingPathComponent("adhan.mp3", isDirectory: false)
            if FileManager.default.fileExists(atPath: parent.path) { return parent }
        }

        let cwd = FileManager.default.currentDirectoryPath
        let local = URL(fileURLWithPath: cwd, isDirectory: true)
            .appendingPathComponent("Resources", isDirectory: true)
            .appendingPathComponent("Audio", isDirectory: true)
            .appendingPathComponent("adhan.mp3", isDirectory: false)
        if FileManager.default.fileExists(atPath: local.path) { return local }

        if let bundled = Bundle.main.url(forResource: "adhan", withExtension: "mp3") {
            return bundled
        }

        return nil
    }
}

extension AdhanAudioPlayer: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.player = nil
        }
    }
}

extension AdhanAudioPlayer {
    enum Error: Swift.Error {
        case fileNotFound
    }
}
