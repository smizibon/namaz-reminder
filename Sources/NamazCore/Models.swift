import Foundation

public enum Prayer: String, CaseIterable, Codable, Sendable {
    case fajr
    case dhuhr
    case asr
    case maghrib
    case isha
}

public struct City: Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    public var division: String
    public var countryCode: String
    public var latitude: Double
    public var longitude: Double
    public var timeZoneId: String

    public init(
        id: String,
        name: String,
        division: String,
        countryCode: String,
        latitude: Double,
        longitude: Double,
        timeZoneId: String
    ) {
        self.id = id
        self.name = name
        self.division = division
        self.countryCode = countryCode
        self.latitude = latitude
        self.longitude = longitude
        self.timeZoneId = timeZoneId
    }
}

public struct PrayerTimesResult: Sendable {
    public var date: DateComponents
    public var timeZone: TimeZone
    public var times: [Prayer: Date]

    public init(date: DateComponents, timeZone: TimeZone, times: [Prayer: Date]) {
        self.date = date
        self.timeZone = timeZone
        self.times = times
    }
}

public struct ReminderEvent: Codable, Hashable, Sendable {
    public var id: String
    public var prayer: Prayer
    public var fireDate: Date
    public var kind: Kind

    public enum Kind: String, Codable, Sendable {
        case primary
        case escalation1
        case escalation2
        case escalation3
        case snooze
    }

    public init(id: String, prayer: Prayer, fireDate: Date, kind: Kind) {
        self.id = id
        self.prayer = prayer
        self.fireDate = fireDate
        self.kind = kind
    }
}

