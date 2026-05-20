import Foundation

public final class CityStore: Sendable {
    public enum Error: Swift.Error {
        case resourceMissing
        case decodeFailed
        case cityNotFound
        case invalidTimeZone
    }

    private let cities: [City]

    public init() throws {
        guard let url = Bundle.module.url(forResource: "bd_cities", withExtension: "json") else {
            throw Error.resourceMissing
        }

        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode([City].self, from: data)
        self.cities = decoded
    }

    public func allCities() -> [City] {
        cities
    }

    public func findById(_ id: String) throws -> City {
        guard let city = cities.first(where: { $0.id == id }) else {
            throw Error.cityNotFound
        }
        return city
    }

    public func timeZone(for city: City) throws -> TimeZone {
        guard let tz = TimeZone(identifier: city.timeZoneId) else {
            throw Error.invalidTimeZone
        }
        return tz
    }

    public func search(_ query: String) -> [City] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return cities }

        return cities.sorted { a, b in
            let aName = a.name.lowercased()
            let bName = b.name.lowercased()
            let aStarts = aName.hasPrefix(q)
            let bStarts = bName.hasPrefix(q)
            if aStarts != bStarts { return aStarts && !bStarts }
            return aName < bName
        }.filter { city in
            city.name.lowercased().contains(q) || city.division.lowercased().contains(q)
        }
    }
}

