import Foundation

public enum Defaults {
    public static let defaultCityId = "bd-dhaka"

    public static let defaultTimeZoneId = "Asia/Dhaka"

    public static let defaultPrayerCalculation = PrayerCalculationConfig(
        method: .muslimWorldLeague,
        madhab: .hanafi
    )

    public static let defaultReminderConfig = ReminderConfig(
        offsetsMinutes: [
            .fajr: 0,
            .dhuhr: 0,
            .asr: 0,
            .maghrib: 0,
            .isha: 0
        ],
        escalationMinutes: [10, 20, 35],
        snoozeOptionsMinutes: [10, 20, 30]
    )
}

