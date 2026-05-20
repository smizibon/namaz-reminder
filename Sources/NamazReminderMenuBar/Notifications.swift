import Foundation
import UserNotifications

enum Notifications {
    static let categoryId = "NAMAZ_REMINDER_PRAYER"

    enum ActionId {
        static let stopAdhan = "STOP_ADHAN"
        static let prayed = "PRAYED"
        static let snooze10 = "SNOOZE_10"
        static let snooze20 = "SNOOZE_20"
        static let snooze30 = "SNOOZE_30"
    }

    enum UserInfoKey {
        static let prayer = "prayer"
        static let kind = "kind"
        static let scheduledAt = "scheduledAt"
    }

    static func registerCategories() {
        let stop = UNNotificationAction(identifier: ActionId.stopAdhan, title: "Stop adhan", options: [])
        let prayed = UNNotificationAction(identifier: ActionId.prayed, title: "Prayed", options: [])
        let s10 = UNNotificationAction(identifier: ActionId.snooze10, title: "Snooze 10m", options: [])
        let s20 = UNNotificationAction(identifier: ActionId.snooze20, title: "Snooze 20m", options: [])
        let s30 = UNNotificationAction(identifier: ActionId.snooze30, title: "Snooze 30m", options: [])

        let category = UNNotificationCategory(
            identifier: categoryId,
            actions: [stop, s10, s20, s30, prayed],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
}

