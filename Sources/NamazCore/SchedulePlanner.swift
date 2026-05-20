import Foundation

public enum SchedulePlanner {
    public static func buildDailyEvents(
        prayerTimes: PrayerTimesResult,
        reminderConfig: ReminderConfig
    ) -> [ReminderEvent] {
        var events: [ReminderEvent] = []

        for prayer in Prayer.allCases {
            guard let baseTime = prayerTimes.times[prayer] else { continue }
            let offset = reminderConfig.offsetsMinutes[prayer] ?? 0
            let primary = baseTime.addingTimeInterval(TimeInterval(offset * 60))

            let primaryId = "reminder.\(prayer.rawValue).primary.\(dateKey(prayerTimes.date))"
            events.append(ReminderEvent(id: primaryId, prayer: prayer, fireDate: primary, kind: .primary))

            for (idx, minutes) in reminderConfig.escalationMinutes.enumerated() {
                let kind: ReminderEvent.Kind
                switch idx {
                case 0: kind = .escalation1
                case 1: kind = .escalation2
                default: kind = .escalation3
                }

                let id = "reminder.\(prayer.rawValue).escalation.\(idx + 1).\(dateKey(prayerTimes.date))"
                let fire = primary.addingTimeInterval(TimeInterval(minutes * 60))
                events.append(ReminderEvent(id: id, prayer: prayer, fireDate: fire, kind: kind))
            }
        }

        return events.sorted { $0.fireDate < $1.fireDate }
    }

    private static func dateKey(_ dc: DateComponents) -> String {
        let y = dc.year ?? 0
        let m = dc.month ?? 0
        let d = dc.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }
}

