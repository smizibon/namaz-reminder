import AppKit
import Foundation
import NamazCore

@MainActor
final class LocalReminderCoordinator: ObservableObject {
    static let shared = LocalReminderCoordinator()

    private let settingsStore = SettingsStore()
    private let cityStore = try? CityStore()

    private var timers: [String: DispatchSourceTimer] = [:]
    private var prayed: Set<String> = []
    private var adhanPlayed: Set<String> = []
    private var reminderCounts: [String: Int] = [:]

    @Published private(set) var todayProgress: [Prayer: PrayerProgress] = [:]

    func start() {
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

        for day in days {
            guard let pt = try? PrayerTimesEngine.calculate(city: city, date: day, config: settings.calculation) else { continue }
            let events = SchedulePlanner.buildDailyEvents(prayerTimes: pt, reminderConfig: settings.reminders)
            for event in events {
                if event.fireDate > horizon { continue }
                if event.fireDate < Date().addingTimeInterval(-30) { continue }
                scheduleTimer(event: event, settings: settings)
            }
        }

        refreshPublishedProgress()
    }

    func stopAdhan() {
        AdhanAudioPlayer.shared.stop()
    }

    func snooze(minutes: Int, prayer: Prayer) {
        stopAdhan()
        cancelTimers(for: prayer)

        let settings = settingsStore.load()
        let base = Date().addingTimeInterval(TimeInterval(minutes * 60))

        let primary = ReminderEvent(id: snoozeId(prayer: prayer, suffix: "primary"), prayer: prayer, fireDate: base, kind: .snooze)
        scheduleTimer(event: primary, settings: settings)

        for (idx, m) in settings.reminders.escalationMinutes.enumerated() {
            let kind: ReminderEvent.Kind
            switch idx {
            case 0: kind = .escalation1
            case 1: kind = .escalation2
            default: kind = .escalation3
            }
            let e = ReminderEvent(id: snoozeId(prayer: prayer, suffix: "esc.\(idx+1)"), prayer: prayer, fireDate: base.addingTimeInterval(TimeInterval(m * 60)), kind: kind)
            scheduleTimer(event: e, settings: settings)
        }
    }

    func testPopup(after seconds: TimeInterval, prayer: Prayer = .fajr) {
        let settings = settingsStore.load()
        let event = ReminderEvent(id: "test.\(prayer.rawValue).\(Int(Date().timeIntervalSince1970))", prayer: prayer, fireDate: Date().addingTimeInterval(seconds), kind: .primary)
        scheduleTimer(event: event, settings: settings)
    }

    func markPrayed(prayer: Prayer) {
        stopAdhan()
        prayed.insert(progressKey(prayer: prayer, date: Date()))
        cancelTimers(for: prayer)
        PrayerAlertWindowController.shared.hide()
        refreshPublishedProgress()
    }

    private func scheduleTimer(event: ReminderEvent, settings: AppSettings) {
        let key = event.id
        let timer = DispatchSource.makeTimerSource(queue: .main)
        let delay = max(0, event.fireDate.timeIntervalSinceNow)
        timer.schedule(deadline: .now() + delay)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            self.handleEvent(event, settings: settings)
        }
        timers[key] = timer
        timer.resume()
    }

    private func handleEvent(_ event: ReminderEvent, settings: AppSettings) {
        let now = Date()
        if now.timeIntervalSince(event.fireDate) > 30 {
            return
        }

        if prayed.contains(progressKey(prayer: event.prayer, date: now)) {
            return
        }

        let key = progressKey(prayer: event.prayer, date: now)
        reminderCounts[key, default: 0] += 1

        var audioStatus: String?
        if settings.audio.adhanEnabled && (event.kind == .primary || event.kind == .snooze) {
            do {
                try AdhanAudioPlayer.shared.playAdhan()
                adhanPlayed.insert(key)
                audioStatus = "Adhan: playing"
            } catch {
                audioStatus = "Adhan error: \(error)"
            }
        } else if !settings.audio.adhanEnabled {
            audioStatus = "Adhan: disabled in Settings"
        }

        let snoozeOptions = settings.reminders.snoozeOptionsMinutes
        let prayerName = event.prayer.rawValue.capitalized

        PrayerAlertWindowController.shared.show(
            prayerName: prayerName,
            snoozeOptions: snoozeOptions,
            audioStatus: audioStatus,
            onStop: { [weak self] in self?.stopAdhan() },
            onSnooze: { [weak self] m in self?.snooze(minutes: m, prayer: event.prayer) },
            onPrayed: { [weak self] in self?.markPrayed(prayer: event.prayer) }
        )

        refreshPublishedProgress()
    }

    private func cancelAllTimers() {
        for (_, t) in timers {
            t.setEventHandler {}
            t.cancel()
        }
        timers.removeAll()
    }

    private func cancelTimers(for prayer: Prayer) {
        let p = ".\(prayer.rawValue)."
        let keys = timers.keys.filter { $0.contains(p) || $0.contains("snooze.\(prayer.rawValue).") }
        for k in keys {
            if let t = timers[k] {
                t.setEventHandler {}
                t.cancel()
            }
            timers.removeValue(forKey: k)
        }
    }

    private func observeSleepWake() {
        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in
                self.stopAdhan()
                PrayerAlertWindowController.shared.hide()
            }
        }
        nc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in
                self.rescheduleAll()
            }
        }
    }

    private func progressKey(prayer: Prayer, date: Date) -> String {
        let dc = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        let y = dc.year ?? 0
        let m = dc.month ?? 0
        let d = dc.day ?? 0
        return "\(prayer.rawValue).\(y)-\(m)-\(d)"
    }

    private func snoozeId(prayer: Prayer, suffix: String) -> String {
        "snooze.\(prayer.rawValue).\(suffix).\(Int(Date().timeIntervalSince1970))"
    }

    private func refreshPublishedProgress() {
        let now = Date()
        var next: [Prayer: PrayerProgress] = [:]
        for p in Prayer.allCases {
            let key = progressKey(prayer: p, date: now)
            next[p] = PrayerProgress(
                prayed: prayed.contains(key),
                adhanPlayed: adhanPlayed.contains(key),
                reminderCount: reminderCounts[key, default: 0]
            )
        }
        todayProgress = next
    }
}

struct PrayerProgress: Hashable, Sendable {
    var prayed: Bool
    var adhanPlayed: Bool
    var reminderCount: Int
}
