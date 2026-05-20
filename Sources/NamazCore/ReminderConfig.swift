import Foundation

public struct ReminderConfig: Codable, Hashable, Sendable {
    public var offsetsMinutes: [Prayer: Int]
    public var escalationMinutes: [Int]
    public var snoozeOptionsMinutes: [Int]

    public init(offsetsMinutes: [Prayer: Int], escalationMinutes: [Int], snoozeOptionsMinutes: [Int]) {
        self.offsetsMinutes = offsetsMinutes
        self.escalationMinutes = escalationMinutes
        self.snoozeOptionsMinutes = snoozeOptionsMinutes
    }
}

