import Foundation

enum FeatureFlags {
    static var testingUIEnabled: Bool {
        let v = ProcessInfo.processInfo.environment["NAMAZ_REMINDER_TEST_UI"] ?? ""
        return v == "1" || v.lowercased() == "true" || v.lowercased() == "yes" || v.lowercased() == "on"
    }

    static var loggingEnabled: Bool {
        let v = ProcessInfo.processInfo.environment["NAMAZ_REMINDER_LOG"] ?? ""
        return v == "1" || v.lowercased() == "true" || v.lowercased() == "yes" || v.lowercased() == "on"
    }
}
