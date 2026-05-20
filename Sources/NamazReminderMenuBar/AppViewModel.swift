import Foundation
import NamazCore

@MainActor
final class AppViewModel: ObservableObject {
    @Published private(set) var snapshotText: String = "Loading…"
    @Published private(set) var settings: AppSettings
    @Published var lastAudioError: String?

    private let settingsStore: SettingsStore
    private let cityStore: CityStore?

    init(settingsStore: SettingsStore = SettingsStore()) {
        self.settingsStore = settingsStore
        self.settings = settingsStore.load()
        self.cityStore = try? CityStore()
        recomputeSnapshot()
    }

    func reload() {
        settings = settingsStore.load()
        recomputeSnapshot()
    }

    func updateSettings(_ mutate: (inout AppSettings) -> Void) {
        var next = settings
        mutate(&next)
        next.normalize()
        settings = next

        do {
            try settingsStore.save(next)
        } catch {
        }

        LocalReminderCoordinator.shared.rescheduleAll()
        recomputeSnapshot()
    }

    func recomputeSnapshot() {
        guard let cityStore else {
            snapshotText = "Error: CityStore unavailable"
            return
        }

        do {
            let city: City
            if let selected = try? cityStore.findById(settings.selectedCityId) {
                city = selected
            } else {
                city = try cityStore.findById(Defaults.defaultCityId)
            }
            let tz = try cityStore.timeZone(for: city)

            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = tz

            let prayers = try PrayerTimesEngine.calculate(
                city: city,
                date: Date(),
                config: settings.calculation,
                calendar: cal
            )

            let formatter = DateFormatter()
            formatter.timeStyle = .short
            formatter.dateStyle = .none
            formatter.timeZone = tz

            let fajr = prayers.times[.fajr].map(formatter.string) ?? "-"
            let dhuhr = prayers.times[.dhuhr].map(formatter.string) ?? "-"
            let asr = prayers.times[.asr].map(formatter.string) ?? "-"
            let maghrib = prayers.times[.maghrib].map(formatter.string) ?? "-"
            let isha = prayers.times[.isha].map(formatter.string) ?? "-"

            snapshotText = [
                "\(city.name) (\(tz.identifier))",
                "Fajr    \(fajr)",
                "Dhuhr   \(dhuhr)",
                "Asr     \(asr)",
                "Maghrib \(maghrib)",
                "Isha    \(isha)"
            ].joined(separator: "\n")
        } catch {
            snapshotText = "Error: \(error)"
        }
    }

    func playAdhan() {
        do {
            lastAudioError = nil
            try AdhanAudioPlayer.shared.playAdhan()
        } catch {
            lastAudioError = "\(error)"
        }
    }

    func stopAdhan() {
        AdhanAudioPlayer.shared.stop()
    }
}
