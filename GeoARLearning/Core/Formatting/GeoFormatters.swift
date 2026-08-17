import Foundation
import CoreLocation

enum GeoFormatters {
    static func priceLabel(_ money: Money, locale: Locale = .current) -> String {
        let number = NumberFormatter()
        number.numberStyle = .currency
        number.currencyCode = money.currency
        number.locale = locale
        let amount = number.string(from: NSNumber(value: money.amount)) ?? "\(money.amount)"
        return money.period.map { "\(amount)/\($0)" } ?? amount
    }

    static func distanceMeters(_ meters: Double) -> String {
        if meters >= 1000 {
            return String(format: "%.1f km", meters / 1000)
        }
        return "\(Int(meters.rounded())) m"
    }

    static func miles(fromMeters meters: Double) -> String {
        String(format: "%.1f mi", meters / 1609.34)
    }

    static func headingDegrees(_ heading: CLLocationDirection) -> String {
        "\(Int(heading.rounded()) % 360)°"
    }

    static func speedLabel(_ speed: CLLocationSpeed) -> String {
        String(format: "%.1f m/s", max(0, speed))
    }

    static func accuracyLabel(_ accuracy: CLLocationAccuracy) -> String {
        let value = accuracy > 0 ? accuracy : 5.9
        return String(format: "±%.1f m", value)
    }

    static func etaClock(fromNow seconds: TimeInterval, now: Date = Date(), calendar: Calendar = .current) -> String {
        let arrival = now.addingTimeInterval(seconds)
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: arrival)
    }

    static func walkMinutes(durationS: Double) -> Int {
        max(1, Int((durationS / 60).rounded()))
    }
}

enum ViewingSlotParser {
    static func date(from slot: String, on day: Date, calendar: Calendar = .current) -> Date {
        let cleaned = slot
            .replacingOccurrences(of: " AM", with: "")
            .replacingOccurrences(of: " PM", with: "")
            .replacingOccurrences(of: " صباحًا", with: "")
            .replacingOccurrences(of: " مساءً", with: "")
        let parts = cleaned.split(separator: ":")
        var hour = Int(parts.first ?? "10") ?? 10
        let minute = Int(parts.dropFirst().first ?? "0") ?? 0
        if slot.contains("PM") || slot.contains("مساء"), hour < 12 { hour += 12 }
        if (slot.contains("AM") || slot.contains("صباح")), hour == 12 { hour = 0 }
        var comps = calendar.dateComponents([.year, .month, .day], from: day)
        comps.hour = hour
        comps.minute = minute
        comps.second = 0
        return calendar.date(from: comps) ?? day
    }

    static func iso8601(from slot: String, on day: Date, calendar: Calendar = .current) -> String {
        ISO8601DateFormatter().string(from: date(from: slot, on: day, calendar: calendar))
    }
}

enum MapRouteBuilder {
    static func coordinates(from origin: CLLocationCoordinate2D, to destination: CLLocationCoordinate2D) -> [CLLocationCoordinate2D] {
        let latStep = destination.latitude - origin.latitude
        let lngStep = destination.longitude - origin.longitude
        return [
            origin,
            CLLocationCoordinate2D(latitude: origin.latitude + latStep * 0.28, longitude: origin.longitude + lngStep * 0.05),
            CLLocationCoordinate2D(latitude: origin.latitude + latStep * 0.54, longitude: origin.longitude + lngStep * 0.14),
            CLLocationCoordinate2D(latitude: origin.latitude + latStep * 0.72, longitude: origin.longitude + lngStep * 0.52),
            CLLocationCoordinate2D(latitude: origin.latitude + latStep * 0.88, longitude: origin.longitude + lngStep * 0.80),
            destination
        ]
    }

    static func midpoint(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: (a.latitude + b.latitude) / 2, longitude: (a.longitude + b.longitude) / 2)
    }
}

func priceLabel(_ money: Money) -> String {
    GeoFormatters.priceLabel(money)
}

enum SearchFilterEngine {
    static func apply(
        properties: [PropertySummary],
        query: String,
        selectedType: PropertyType? = nil,
        maxPrice: Double = .greatestFiniteMagnitude,
        minBeds: Int = 0,
        minBaths: Int = 0,
        arOnly: Bool = false,
        sortAscendingPrice: Bool = false
    ) -> [PropertySummary] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var filtered = properties.filter { property in
            let searchable = "\(property.title) \(property.address) \(property.propertyType.rawValue) \(property.badges.joined(separator: " "))"
            let matchesQuery = normalized.isEmpty || searchable.localizedCaseInsensitiveContains(normalized)
            let matchesType = selectedType == nil || property.propertyType == selectedType
            let matchesPrice = property.price.amount <= maxPrice
            let matchesBeds = property.beds >= minBeds
            let matchesBaths = property.baths >= minBaths
            let matchesAR = !arOnly || property.badges.contains { $0.localizedCaseInsensitiveContains("ar") }
            return matchesQuery && matchesType && matchesPrice && matchesBeds && matchesBaths && matchesAR
        }
        if sortAscendingPrice {
            filtered.sort { $0.price.amount < $1.price.amount }
        }
        return filtered
    }
}

enum SavedPropertyFilter {
    static func apply(properties: [PropertySummary], query: String) -> [PropertySummary] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return properties }
        return properties.filter { "\($0.title) \($0.address)".localizedCaseInsensitiveContains(trimmed) }
    }
}
