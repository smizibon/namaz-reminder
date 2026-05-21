import Foundation
import NamazCore

@MainActor
final class AppViewModel: ObservableObject {
    @Published private(set) var snapshotText: String = "Loading…"
    @Published private(set) var cityLine: String = ""
    @Published private(set) var prayerTimeText: [Prayer: String] = [:]
    @Published private(set) var reminderTimeText: [Prayer: String] = [:]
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
            formatter.dateFormat = "h:mm a"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = tz

            let timeText: [Prayer: String] = Dictionary(
                uniqueKeysWithValues: Prayer.allCases.map { p in
                    (p, prayers.times[p].map(formatter.string) ?? "-")
                }
            )

            let reminderText: [Prayer: String] = Dictionary(
                uniqueKeysWithValues: Prayer.allCases.map { p in
                    guard let base = prayers.times[p] else { return (p, "-") }
                    let offset = settings.reminders.offsetsMinutes[p] ?? 0
                    let dt = base.addingTimeInterval(TimeInterval(offset * 60))
                    return (p, formatter.string(from: dt))
                }
            )

            cityLine = "\(city.name) (\(tz.identifier))"
            prayerTimeText = timeText
            reminderTimeText = reminderText

            let fajr = timeText[.fajr] ?? "-"
            let dhuhr = timeText[.dhuhr] ?? "-"
            let asr = timeText[.asr] ?? "-"
            let maghrib = timeText[.maghrib] ?? "-"
            let isha = timeText[.isha] ?? "-"

            snapshotText = [
                cityLine,
                "Fajr    \(fajr)",
                "Dhuhr   \(dhuhr)",
                "Asr     \(asr)",
                "Maghrib \(maghrib)",
                "Isha    \(isha)"
            ].joined(separator: "\n")
        } catch {
            snapshotText = "Error: \(error)"
            cityLine = ""
            prayerTimeText = [:]
            reminderTimeText = [:]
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
