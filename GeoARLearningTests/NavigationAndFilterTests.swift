import XCTest
@testable import GeoMeNow

final class NavigationFlatteningTests: XCTestCase {
    func testSchedulePushesOnceOnProperty() {
        var path: [AppScreen] = [.property("p1")]
        path.navigate(to: .schedule("p1"))
        XCTAssertEqual(path, [.property("p1"), .schedule("p1")])
    }

    func testFlowScreensReplaceEachOther() {
        var path: [AppScreen] = [.property("p1"), .schedule("p1")]
        path.navigate(to: .navigation("p1"))
        XCTAssertEqual(path, [.property("p1"), .navigation("p1")])
    }

    func testPropertyPushesOnEmptyPath() {
        var path: [AppScreen] = []
        path.navigate(to: .property("p1"))
        XCTAssertEqual(path, [.property("p1")])
    }

    func testMessagesDoesNotReplaceProperty() {
        var path: [AppScreen] = [.property("p1")]
        path.navigate(to: .agentChat("c1"))
        XCTAssertEqual(path, [.property("p1"), .agentChat("c1")])
    }
}

final class SearchAndSavedFilterTests: XCTestCase {
    private func sample() -> [PropertySummary] {
        [
            PropertySummary(id: "1", title: "Riverside Apartment", address: "Water St", lat: 0, lng: 0, price: Money(amount: 2400, currency: "USD"), beds: 2, baths: 1, propertyType: .apartment, badges: ["ar_ready"]),
            PropertySummary(id: "2", title: "Marina Tower", address: "Harbor Blvd", lat: 0, lng: 0, price: Money(amount: 8500, currency: "AED"), beds: 3, baths: 4, propertyType: .penthouse, badges: ["new"]),
            PropertySummary(id: "3", title: "Garden Loft", address: "Park Ave", lat: 0, lng: 0, price: Money(amount: 1800, currency: "USD"), beds: 1, baths: 1, propertyType: .loft, badges: [])
        ]
    }

    func testQueryFiltersTitle() {
        let result = SearchFilterEngine.apply(properties: sample(), query: "marina")
        XCTAssertEqual(result.map(\.id), ["2"])
    }

    func testAROnlyAndPriceCap() {
        let result = SearchFilterEngine.apply(properties: sample(), query: "", maxPrice: 3000, arOnly: true)
        XCTAssertEqual(result.map(\.id), ["1"])
    }

    func testSortAscendingPrice() {
        let result = SearchFilterEngine.apply(properties: sample(), query: "", sortAscendingPrice: true)
        XCTAssertEqual(result.map(\.price.amount), [1800, 2400, 8500])
    }

    func testSavedFilterMatchesAddress() {
        let result = SavedPropertyFilter.apply(properties: sample(), query: "harbor")
        XCTAssertEqual(result.map(\.id), ["2"])
    }

    func testEmptySavedQueryReturnsAll() {
        XCTAssertEqual(SavedPropertyFilter.apply(properties: sample(), query: "  ").count, 3)
    }
}

final class L10nTests: XCTestCase {
    func testMissingKeyFallsBackToKeyName() {
        XCTAssertEqual(L10n.string("definitely_missing_key_xyz"), "definitely_missing_key_xyz")
    }

    func testAndroidStringSpecifiersConvertToFoundation() {
        XCTAssertEqual(L10n.iosFormat("GOOD %1$s, %2$s 👋"), "GOOD %1$@, %2$@ 👋")
        XCTAssertEqual(L10n.iosFormat("%1$s · %2$d min · %3$s"), "%1$@ · %2$d min · %3$@")
    }
}

final class ModelCodingTests: XCTestCase {
    func testAppUserRoundTrip() throws {
        let user = AppUser(id: "u1", fullName: "Noha", email: "n@x.com", membershipTier: "premium", memberSince: "2025", locale: "ar")
        let data = try JSONEncoder().encode(user)
        let decoded = try JSONDecoder().decode(AppUser.self, from: data)
        XCTAssertEqual(decoded.fullName, "Noha")
        XCTAssertEqual(decoded.membershipTier, "premium")
        XCTAssertEqual(decoded.locale, "ar")
    }

    func testPropertySummaryCodingKeys() throws {
        let json = """
        {"id":"p1","title":"Riverside Apartment","address":"Water St","lat":29.5,"lng":31.0,"distance_m":318,"price":{"amount":2400,"currency":"USD","period":"mo"},"beds":2,"baths":1,"sqft":860,"property_type":"apartment","badges":["ar_ready"],"ai_match_percent":94,"is_saved":true}
        """.data(using: .utf8)!
        let property = try JSONDecoder().decode(PropertySummary.self, from: json)
        XCTAssertEqual(property.distanceM, 318)
        XCTAssertEqual(property.aiMatchPercent, 94)
        XCTAssertTrue(property.isSaved)
    }
}
