import Foundation

public struct PrayerCalculationConfig: Codable, Hashable, Sendable {
    public enum Method: String, CaseIterable, Codable, Sendable {
        case muslimWorldLeague
    }

    public enum Madhab: String, CaseIterable, Codable, Sendable {
        case hanafi
    }

    public var method: Method
    public var madhab: Madhab

    public init(method: Method, madhab: Madhab) {
        self.method = method
        self.madhab = madhab
    }
}

