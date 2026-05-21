import NamazCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: AppViewModel

    @State private var cityQuery: String = ""
    @State private var testPrayer: Prayer = .fajr
    private let cityStore = try? CityStore()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("zibon-v2")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if FeatureFlags.testingUIEnabled {
                    GroupBox("Testing") {
                        VStack(alignment: .leading, spacing: 10) {
                            Picker("Prayer", selection: $testPrayer) {
                                ForEach(Prayer.allCases, id: \.self) { p in
                                    Text(p.rawValue.capitalized).tag(p)
                                }
                            }

                            HStack {
                                Button("Test popup now") {
                                    AppLog.shared.log("settings.test_popup_now")
                                    LocalReminderCoordinator.shared.testPopup(after: 0, prayer: testPrayer)
                                }
                                Button("Test popup in 10s") {
                                    AppLog.shared.log("settings.test_popup_10s")
                                    LocalReminderCoordinator.shared.testPopup(after: 10, prayer: testPrayer)
                                }
                            }

                            HStack {
                                Button("Play adhan") {
                                    viewModel.playAdhan()
                                }
                                Button("Stop adhan") {
                                    viewModel.stopAdhan()
                                }
                            }

                            HStack {
                                Button("Mark prayed") {
                                    LocalReminderCoordinator.shared.markPrayed(prayer: testPrayer)
                                }
                            }
                        }
                        .padding(.top, 4)
                    }
                }
                GroupBox("Location") {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Search city", text: $cityQuery)

                        if let cityStore {
                            let results = cityStore.search(cityQuery)
                            ScrollView {
                                LazyVStack(alignment: .leading, spacing: 6) {
                                    ForEach(results, id: \.id) { city in
                                        Button {
                                            viewModel.updateSettings { s in
                                                s.selectedCityId = city.id
                                            }
                                        } label: {
                                            HStack(spacing: 8) {
                                                Text("\(city.name) • \(city.division)")
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                if viewModel.settings.selectedCityId == city.id {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .frame(height: 160)
                        } else {
                            Text("City list unavailable")
                        }

                        if let cityStore, let city = try? cityStore.findById(viewModel.settings.selectedCityId) {
                            Text("Lat \(city.latitude), Lon \(city.longitude)")
                            Text(city.timeZoneId)
                        }
                    }
                    .padding(.top, 4)
                }

                GroupBox("Calculation") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Method")
                                .frame(width: 80, alignment: .leading)
                            Picker("", selection: methodBinding()) {
                                ForEach(PrayerCalculationConfig.Method.allCases, id: \.self) { m in
                                    Text(label(for: m)).tag(m)
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Madhab")
                                .frame(width: 80, alignment: .leading)
                            Picker("", selection: madhabBinding()) {
                                ForEach(PrayerCalculationConfig.Madhab.allCases, id: \.self) { m in
                                    Text(label(for: m)).tag(m)
                                }
                            }
                            .labelsHidden()
                        }
                    }
                    .padding(.top, 4)
                }

                GroupBox("Reminders") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Reminder time is what the menu shows and when the popup/adhan triggers. It is calculated as: Prayer time + Offset.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                            GridRow {
                                Text("Prayer")
                                Text("Prayer time")
                                Text("Offset")
                                Text("Value")
                                Text("Reminder time")
                            }
                            .font(.headline)

                            ForEach(Prayer.allCases, id: \.self) { prayer in
                                let offset = viewModel.settings.reminders.offsetsMinutes[prayer] ?? 0
                                GridRow {
                                    Text(prayer.rawValue.capitalized)
                                        .frame(width: 70, alignment: .leading)

                                    Text(viewModel.prayerTimeText[prayer] ?? "-")
                                        .font(.system(.body, design: .monospaced))
                                        .monospacedDigit()
                                        .frame(width: 90, alignment: .leading)

                                    HStack(spacing: 6) {
                                        Button("−5") {
                                            bumpOffset(prayer: prayer, delta: -5)
                                        }
                                        Button("+5") {
                                            bumpOffset(prayer: prayer, delta: 5)
                                        }
                                    }
                                    .controlSize(.small)
                                    .frame(width: 70, alignment: .leading)

                                    Text(String(format: "%+dm", offset))
                                        .font(.system(.body, design: .monospaced))
                                        .monospacedDigit()
                                        .frame(width: 60, alignment: .trailing)

                                    Text(viewModel.reminderTimeText[prayer] ?? "-")
                                        .font(.system(.body, design: .monospaced))
                                        .monospacedDigit()
                                        .frame(width: 100, alignment: .leading)
                                }
                            }
                        }

                        Divider()

                        Text("Escalations are follow-up reminders after the first reminder if you did not mark Prayed. Example: +10m, +20m, +35m after the reminder time.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Stepper("Escalation #1: \(viewModel.settings.reminders.escalationMinutes[safe: 0] ?? 10)m", value: escalationBinding(index: 0), in: 1...180)
                        Stepper("Escalation #2: \(viewModel.settings.reminders.escalationMinutes[safe: 1] ?? 20)m", value: escalationBinding(index: 1), in: 1...180)
                        Stepper("Escalation #3: \(viewModel.settings.reminders.escalationMinutes[safe: 2] ?? 35)m", value: escalationBinding(index: 2), in: 1...180)

                        Divider()
                        Text("Snooze: 10m / 20m / 30m")
                    }
                    .padding(.top, 4)
                }

                GroupBox("Audio") {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle("Enable adhan sound", isOn: adhanEnabledBinding())
                        HStack {
                            Button("Play adhan") {
                                viewModel.playAdhan()
                            }
                            Button("Stop") {
                                viewModel.stopAdhan()
                            }
                        }
                        if let err = viewModel.lastAudioError {
                            Text(err)
                        }
                    }
                    .padding(.top, 4)
                }

                HStack {
                    Spacer()
                    Button("Reset to defaults") {
                        viewModel.updateSettings { s in
                            s = AppSettings.defaults()
                        }
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .frame(minWidth: 560, minHeight: 600)
        .onAppear {
            AppLog.shared.log("settings.view appear")
        }
        .onDisappear {
            AppLog.shared.log("settings.view disappear")
        }
    }

    private func selectedCityBinding() -> Binding<String?> {
        Binding<String?>(
            get: { viewModel.settings.selectedCityId },
            set: { newValue in
                guard let newValue else { return }
                viewModel.updateSettings { s in
                    s.selectedCityId = newValue
                }
            }
        )
    }

    private func methodBinding() -> Binding<PrayerCalculationConfig.Method> {
        Binding(
            get: { viewModel.settings.calculation.method },
            set: { newValue in
                viewModel.updateSettings { s in
                    s.calculation.method = newValue
                }
            }
        )
    }

    private func madhabBinding() -> Binding<PrayerCalculationConfig.Madhab> {
        Binding(
            get: { viewModel.settings.calculation.madhab },
            set: { newValue in
                viewModel.updateSettings { s in
                    s.calculation.madhab = newValue
                }
            }
        )
    }

    private func offsetBinding(prayer: Prayer) -> Binding<Int> {
        Binding(
            get: { viewModel.settings.reminders.offsetsMinutes[prayer] ?? 0 },
            set: { newValue in
                viewModel.updateSettings { s in
                    s.reminders.offsetsMinutes[prayer] = newValue
                }
            }
        )
    }

    private func bumpOffset(prayer: Prayer, delta: Int) {
        let current = viewModel.settings.reminders.offsetsMinutes[prayer] ?? 0
        let next = max(-120, min(120, current + delta))
        offsetBinding(prayer: prayer).wrappedValue = next
    }

    private func escalationBinding(index: Int) -> Binding<Int> {
        Binding(
            get: { viewModel.settings.reminders.escalationMinutes[safe: index] ?? Defaults.defaultReminderConfig.escalationMinutes[index] },
            set: { newValue in
                viewModel.updateSettings { s in
                    var list = s.reminders.escalationMinutes
                    while list.count < 3 {
                        list.append(Defaults.defaultReminderConfig.escalationMinutes[list.count])
                    }
                    list[index] = newValue
                    s.reminders.escalationMinutes = list
                }
            }
        )
    }

    private func adhanEnabledBinding() -> Binding<Bool> {
        Binding(
            get: { viewModel.settings.audio.adhanEnabled },
            set: { newValue in
                viewModel.updateSettings { s in
                    s.audio.adhanEnabled = newValue
                }
            }
        )
    }

    private func label(for method: PrayerCalculationConfig.Method) -> String {
        switch method {
        case .muslimWorldLeague:
            "Muslim World League"
        }
    }

    private func label(for madhab: PrayerCalculationConfig.Madhab) -> String {
        switch madhab {
        case .hanafi:
            "Hanafi"
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard index >= 0, index < count else { return nil }
        return self[index]
    }
}
