import Foundation
import NamazCore

let args = Set(CommandLine.arguments.dropFirst())
let settingsStore = SettingsStore()

if args.contains("--print-settings-path") {
    let url = try settingsStore.settingsFileURL()
    print(url.path)
    exit(0)
}

let settings: AppSettings
if args.contains("--reset-settings") {
    settings = try settingsStore.resetToDefaults()
} else {
    settings = settingsStore.load()
}

let cityStore = try CityStore()
let city: City
if let selected = try? cityStore.findById(settings.selectedCityId) {
    city = selected
} else {
    city = try cityStore.findById(Defaults.defaultCityId)
}
let tz = try cityStore.timeZone(for: city)

var cal = Calendar(identifier: .gregorian)
cal.timeZone = tz

let now = Date()
let prayers = try PrayerTimesEngine.calculate(
    city: city,
    date: now,
    config: settings.calculation,
    calendar: cal
)

let formatter = DateFormatter()
formatter.timeStyle = .short
formatter.dateStyle = .none
formatter.timeZone = tz

print("City: \(city.name), \(city.countryCode) (\(tz.identifier))")
for p in Prayer.allCases {
    if let t = prayers.times[p] {
        print("\(p.rawValue.capitalized): \(formatter.string(from: t))")
    }
}

let events = SchedulePlanner.buildDailyEvents(prayerTimes: prayers, reminderConfig: settings.reminders)
print("")
print("Standard schedule preview (primary + escalations):")
for e in events.prefix(10) {
    print("- \(e.prayer.rawValue.capitalized) \(e.kind.rawValue): \(formatter.string(from: e.fireDate))")
}
