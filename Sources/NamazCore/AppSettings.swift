import Foundation

public struct AppSettings: Codable, Hashable, Sendable {
    public struct Audio: Codable, Hashable, Sendable {
        public var adhanEnabled: Bool

        public init(adhanEnabled: Bool) {
            self.adhanEnabled = adhanEnabled
        }
    }

    public var schemaVersion: Int
    public var selectedCityId: String
    public var calculation: PrayerCalculationConfig
    public var reminders: ReminderConfig
    public var audio: Audio

    public init(
        schemaVersion: Int,
        selectedCityId: String,
        calculation: PrayerCalculationConfig,
        reminders: ReminderConfig,
        audio: Audio
    ) {
        self.schemaVersion = schemaVersion
        self.selectedCityId = selectedCityId
        self.calculation = calculation
        self.reminders = reminders
        self.audio = audio
    }
}

public extension AppSettings {
    static let currentSchemaVersion = 2

    static func defaults() -> AppSettings {
        AppSettings(
            schemaVersion: currentSchemaVersion,
            selectedCityId: Defaults.defaultCityId,
            calculation: Defaults.defaultPrayerCalculation,
            reminders: Defaults.defaultReminderConfig,
            audio: .init(adhanEnabled: true)
        )
    }

    mutating func normalize() {
        if schemaVersion < 2 {
            audio.adhanEnabled = true
        }

        if schemaVersion <= 0 {
            schemaVersion = Self.currentSchemaVersion
        }
        schemaVersion = Self.currentSchemaVersion

        if selectedCityId.isEmpty {
            selectedCityId = Defaults.defaultCityId
        }

        reminders.escalationMinutes = reminders.escalationMinutes
            .map { max(1, min(180, $0)) }
            .sorted()

        if reminders.escalationMinutes.count < Defaults.defaultReminderConfig.escalationMinutes.count {
            reminders.escalationMinutes = Defaults.defaultReminderConfig.escalationMinutes
        } else if reminders.escalationMinutes.count > Defaults.defaultReminderConfig.escalationMinutes.count {
            reminders.escalationMinutes = Array(reminders.escalationMinutes.prefix(Defaults.defaultReminderConfig.escalationMinutes.count))
        }

        var boundedOffsets: [Prayer: Int] = [:]
        for p in Prayer.allCases {
            let v = reminders.offsetsMinutes[p] ?? 0
            boundedOffsets[p] = max(-120, min(120, v))
        }
        reminders.offsetsMinutes = boundedOffsets

        reminders.snoozeOptionsMinutes = Defaults.defaultReminderConfig.snoozeOptionsMinutes
    }
}
