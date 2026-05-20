import Adhan
import Foundation

public enum PrayerTimesEngine {
    public enum Error: Swift.Error {
        case invalidTimeZone
        case prayerTimesUnavailable
    }

    public static func calculate(
        city: City,
        date: Date,
        config: PrayerCalculationConfig,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) throws -> PrayerTimesResult {
        guard let timeZone = TimeZone(identifier: city.timeZoneId) else {
            throw Error.invalidTimeZone
        }

        var cal = calendar
        cal.timeZone = timeZone

        let dateComponents = cal.dateComponents([.year, .month, .day], from: date)
        let coordinates = Coordinates(latitude: city.latitude, longitude: city.longitude)

        var params: CalculationParameters
        switch config.method {
        case .muslimWorldLeague:
            params = CalculationMethod.muslimWorldLeague.params
        }

        switch config.madhab {
        case .hanafi:
            params.madhab = .hanafi
        }

        guard let pt = PrayerTimes(coordinates: coordinates, date: dateComponents, calculationParameters: params) else {
            throw Error.prayerTimesUnavailable
        }

        let times: [Prayer: Date] = [
            .fajr: pt.fajr,
            .dhuhr: pt.dhuhr,
            .asr: pt.asr,
            .maghrib: pt.maghrib,
            .isha: pt.isha
        ]

        return PrayerTimesResult(date: dateComponents, timeZone: timeZone, times: times)
    }
}

