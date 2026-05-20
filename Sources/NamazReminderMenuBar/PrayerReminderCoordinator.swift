import AppKit
import Foundation
import NamazCore
import UserNotifications

@MainActor
final class PrayerReminderCoordinator: NSObject, ObservableObject {
    static let shared = PrayerReminderCoordinator()

    private let settingsStore = SettingsStore()
    private let cityStore = try? CityStore()

    private var timers: [String: DispatchSourceTimer] = [:]
    private var prayed: Set<String> = []

    func start() {
        Notifications.registerCategories()
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }

        observeSleepWake()
        rescheduleAll()
    }

    func rescheduleAll() {
        cancelAllTimers()

        let settings = settingsStore.load()
        guard let cityStore else { return }
        let city = (try? cityStore.findById(settings.selectedCityId)) ?? (try? cityStore.findById(Defaults.defaultCityId))
        guard let city else { return }
        guard let tz = TimeZone(identifier: city.timeZoneId) else { return }

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz

        let now = Date()
        let days: [Date] = [
            now,
            cal.date(byAdding: .day, value: 1, to: now) ?? now
        ]

        let horizon = now.addingTimeInterval(60 * 60 * 24)
        scheduleNotificationsAndTimers(days: days, city: city, tz: tz, settings: settings, horizon: horizon)
    }

    func stopAdhan() {
        AdhanAudioPlayer.shared.stop()
    }

    func snooze(minutes: Int, prayer: Prayer) {
        snooze(seconds: TimeInterval(minutes * 60), prayer: prayer)
    }

    func snooze(seconds: TimeInterval, prayer: Prayer) {
        stopAdhan()

        let settings = settingsStore.load()
        let now = Date()
        let id = "snooze.\(prayer.rawValue).\(Int(now.timeIntervalSince1970))"
        let fireAt = now.addingTimeInterval(seconds)

        scheduleNotification(
            id: id,
            title: "\(prayer.rawValue.capitalized) reminder",
            body: "Go and do prayer of \(prayer.rawValue.capitalized)",
            fireDate: fireAt,
            prayer: prayer,
            kind: "snooze",
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1, fireAt.timeIntervalSinceNow), repeats: false)
        )

        if settings.audio.adhanEnabled {
            scheduleAdhanTimer(event: ReminderEvent(id: id + ".audio", prayer: prayer, fireDate: fireAt, kind: .snooze))
        }
    }

    func markPrayed(prayer: Prayer) {
        stopAdhan()
        let key = prayedKey(prayer: prayer, date: Date())
        prayed.insert(key)
    }

    private func scheduleNotificationsAndTimers(
        days: [Date],
        city: City,
        tz: TimeZone,
        settings: AppSettings,
        horizon: Date
    ) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        for day in days {
            guard let pt = try? PrayerTimesEngine.calculate(city: city, date: day, config: settings.calculation) else { continue }
            let events = SchedulePlanner.buildDailyEvents(prayerTimes: pt, reminderConfig: settings.reminders)

            for event in events {
                if event.fireDate > horizon { continue }
                if event.fireDate < Date().addingTimeInterval(-30) { continue }

                let title = "\(event.prayer.rawValue.capitalized) time"
                let body = "Go and do prayer of \(event.prayer.rawValue.capitalized)"

                let comps = Calendar(identifier: .gregorian).dateComponents(in: tz, from: event.fireDate)
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                scheduleNotification(
                    id: event.id,
                    title: title,
                    body: body,
                    fireDate: event.fireDate,
                    prayer: event.prayer,
                    kind: event.kind.rawValue,
                    trigger: trigger
                )

                if event.kind == .primary, settings.audio.adhanEnabled {
                    scheduleAdhanTimer(event: event)
                }
            }
        }
    }

    private func scheduleNotification(
        id: String,
        title: String,
        body: String,
        fireDate: Date,
        prayer: Prayer,
        kind: String,
        trigger: UNNotificationTrigger
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = Notifications.categoryId
        content.userInfo = [
            Notifications.UserInfoKey.prayer: prayer.rawValue,
            Notifications.UserInfoKey.kind: kind,
            Notifications.UserInfoKey.scheduledAt: fireDate.timeIntervalSince1970
        ]

        let req = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    private func scheduleAdhanTimer(event: ReminderEvent) {
        let key = event.id
        let timer = DispatchSource.makeTimerSource(queue: .main)
        let now = Date()
        let delay = max(0, event.fireDate.timeIntervalSince(now))
        timer.schedule(deadline: .now() + delay)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            self.handlePrimaryTrigger(event: event)
        }
        timers[key] = timer
        timer.resume()
    }

    private func handlePrimaryTrigger(event: ReminderEvent) {
        let now = Date()
        let lateness = now.timeIntervalSince(event.fireDate)
        if lateness > 30 {
            return
        }

        let key = prayedKey(prayer: event.prayer, date: now)
        if prayed.contains(key) {
            return
        }

        do {
            try AdhanAudioPlayer.shared.playAdhan()
        } catch {
        }
    }

    private func cancelAllTimers() {
        for (_, t) in timers {
            t.setEventHandler {}
            t.cancel()
        }
        timers.removeAll()
    }

    private func observeSleepWake() {
        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.stopAdhan()
            }
        }
        nc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.rescheduleAll()
            }
        }
    }

    private func prayedKey(prayer: Prayer, date: Date) -> String {
        let dc = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        let y = dc.year ?? 0
        let m = dc.month ?? 0
        let d = dc.day ?? 0
        return "\(prayer.rawValue).\(y)-\(m)-\(d)"
    }
}

extension PrayerReminderCoordinator: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let action = response.actionIdentifier
        let info = response.notification.request.content.userInfo

        guard let rawPrayer = info[Notifications.UserInfoKey.prayer] as? String,
              let prayer = Prayer(rawValue: rawPrayer) else {
            await MainActor.run {
                AdhanAudioPlayer.shared.stop()
            }
            return
        }

        await MainActor.run {
            switch action {
            case Notifications.ActionId.stopAdhan:
                self.stopAdhan()
            case Notifications.ActionId.prayed:
                self.markPrayed(prayer: prayer)
            case Notifications.ActionId.snooze10:
                self.snooze(minutes: 10, prayer: prayer)
            case Notifications.ActionId.snooze20:
                self.snooze(minutes: 20, prayer: prayer)
            case Notifications.ActionId.snooze30:
                self.snooze(minutes: 30, prayer: prayer)
            default:
                break
            }
        }
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
