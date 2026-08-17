import XCTest
import CoreLocation
@testable import GeoMeNow

final class GeoFormattersTests: XCTestCase {
    func testPriceLabelIncludesPeriodWhenPresent() {
        let label = GeoFormatters.priceLabel(Money(amount: 2400, currency: "USD", period: "mo"), locale: Locale(identifier: "en_US"))
        XCTAssertTrue(label.contains("2,400") || label.contains("2400"))
        XCTAssertTrue(label.hasSuffix("/mo"))
    }

    func testDistanceSwitchesToKilometers() {
        XCTAssertEqual(GeoFormatters.distanceMeters(318), "318 m")
        XCTAssertEqual(GeoFormatters.distanceMeters(2400), "2.4 km")
    }

    func testHeadingWrapsTo360() {
        XCTAssertEqual(GeoFormatters.headingDegrees(241), "241°")
        XCTAssertEqual(GeoFormatters.headingDegrees(721), "1°")
    }

    func testAccuracyFallback() {
        XCTAssertEqual(GeoFormatters.accuracyLabel(-1), "±5.9 m")
        XCTAssertEqual(GeoFormatters.accuracyLabel(5.9), "±5.9 m")
    }

    func testWalkMinutesHasMinimumOfOne() {
        XCTAssertEqual(GeoFormatters.walkMinutes(durationS: 10), 1)
        XCTAssertEqual(GeoFormatters.walkMinutes(durationS: 180), 3)
    }

    func testETAClockFormatsArrival() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let eta = GeoFormatters.etaClock(fromNow: 60, now: now, calendar: calendar)
        XCTAssertFalse(eta.isEmpty)
        XCTAssertEqual(eta.count, 5)
    }
}

final class ViewingSlotParserTests: XCTestCase {
    func testParsesAfternoonSlot() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let day = calendar.date(from: DateComponents(year: 2026, month: 7, day: 22))!
        let date = ViewingSlotParser.date(from: "4:00 PM", on: day, calendar: calendar)
        XCTAssertEqual(calendar.component(.hour, from: date), 16)
        XCTAssertEqual(calendar.component(.minute, from: date), 0)
    }

    func testParsesMorningSlotAndISO() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let day = calendar.date(from: DateComponents(year: 2026, month: 7, day: 22))!
        let iso = ViewingSlotParser.iso8601(from: "10:00 AM", on: day, calendar: calendar)
        XCTAssertTrue(iso.contains("2026-07-22"))
    }

    func testMidnightFrom12AM() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let day = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        let date = ViewingSlotParser.date(from: "12:00 AM", on: day, calendar: calendar)
        XCTAssertEqual(calendar.component(.hour, from: date), 0)
    }
}

final class MapRouteBuilderTests: XCTestCase {
    func testRouteHasOriginAndDestination() {
        let origin = CLLocationCoordinate2D(latitude: 29.58, longitude: 31.09)
        let destination = CLLocationCoordinate2D(latitude: 29.60, longitude: 31.10)
        let coords = MapRouteBuilder.coordinates(from: origin, to: destination)
        XCTAssertEqual(coords.count, 6)
        XCTAssertEqual(coords.first?.latitude, origin.latitude)
        XCTAssertEqual(coords.last?.longitude, destination.longitude)
    }

    func testMidpointAveragesCoordinates() {
        let mid = MapRouteBuilder.midpoint(
            CLLocationCoordinate2D(latitude: 0, longitude: 0),
            CLLocationCoordinate2D(latitude: 10, longitude: 20)
        )
        XCTAssertEqual(mid.latitude, 5, accuracy: 0.0001)
        XCTAssertEqual(mid.longitude, 10, accuracy: 0.0001)
    }
}
