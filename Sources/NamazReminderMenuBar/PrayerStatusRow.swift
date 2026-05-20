import NamazCore
import SwiftUI

struct PrayerStatusRow: View {
    var prayer: Prayer
    var timeText: String
    var progress: PrayerProgress

    var body: some View {
        Text(lineText)
        .foregroundStyle(.primary)
        .lineLimit(1)
        .truncationMode(.tail)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var lineText: String {
        let adhan = progress.adhanPlayed ? "A✓" : "A·"
        let reminder = String(format: "R%02d", progress.reminderCount)
        let left = rightPad("\(adhan) \(reminder)", 6)
        let name = rightPad(prayer.rawValue.capitalized, 7)
        let time = leftPad(timeText, 8)
        let prayed = progress.prayed ? "P✓" : "P·"
        return "\(left) │ \(name) │ \(time) │ \(prayed)"
    }

    private func rightPad(_ s: String, _ width: Int) -> String {
        if s.count >= width { return String(s.prefix(width)) }
        return s + String(repeating: " ", count: width - s.count)
    }

    private func leftPad(_ s: String, _ width: Int) -> String {
        if s.count >= width { return String(s.suffix(width)) }
        return String(repeating: " ", count: width - s.count) + s
    }
}
