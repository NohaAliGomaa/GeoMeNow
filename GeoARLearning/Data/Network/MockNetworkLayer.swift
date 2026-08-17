import Foundation

enum MockNetworkError: Error, LocalizedError {
    case missingFixture(String)
    case invalidResponse(String)

    var errorDescription: String? {
        switch self {
        case .missingFixture(let key):
            return String(
                format: NSLocalizedString("mock_error_fixture_missing", comment: "Missing mock fixture"),
                key
            )
        case .invalidResponse(let key):
            return String(
                format: NSLocalizedString("mock_error_invalid_response", comment: "Invalid mock response"),
                key
            )
        }
    }
}

enum MockScenario {
    case normal
    case loading
    case empty
    case error
}

final class MockNetworkLayer {
    private let bundle: Bundle
    private let delayNanoseconds: UInt64

    init(
        bundle: Bundle = .main,
        delayMilliseconds: UInt64 = 250
    ) {
        self.bundle = bundle
        self.delayNanoseconds = delayMilliseconds * 1_000_000
    }

    // Convenience aliases used by repositories. The complete endpoint contract
    // lives in MockFixtureCatalog and is shared with the local Node mock server.
    private let convenienceFixtures: [String: String] = [
        "home/feed": "home/feed.success",
        "properties/search": "properties/search.success.page1",
        "properties/detail": "properties/detail.success",
        "properties/nearby": "properties/nearby.success",
        "properties/nearby-pois": "properties/nearby-pois.success",
        "properties/related": "properties/related.success.page1",
        "properties/viewing-availability": "properties/viewing-availability.success",
        "me": "me/get.success",
        "me/preferences": "me/preferences.get.success",
        "me/saved-properties": "me/saved-properties.success.page1",
        "me/ar-history": "me/ar-history.success.page1",
        "conversations": "conversations/list.success.page1",
        "viewings/upcoming": "viewings/upcoming.success",
        "ar/properties": "ar/properties.success",
        "ar/readiness": "ar/readiness.success",
        "routing/directions": "routing/directions.success",
        "routing/estimate": "routing/estimate.success",
        "auth/login": "auth/login.success",
        "auth/register": "auth/register.success",
        "notifications": "notifications/list.success.page1",
        "searches/recent": "searches/recent.success",
        "searches/saved": "searches/saved.success"
    ]

    func requestFixture<T: Decodable>(_ fixture: String, as type: T.Type) throws -> T {
        let url = try fixtureURL(fixture)
        do { return try JSONDecoder().decode(T.self, from: Data(contentsOf: url)) }
        catch { throw MockNetworkError.invalidResponse(fixture) }
    }

    func request<T: Decodable>(
        _ endpoint: String,
        as type: T.Type,
        scenario: MockScenario = .normal
    ) throws -> T {
        if scenario == .loading {
            // The synchronous mock layer exposes a deterministic delay so the
            // UI can exercise loading skeletons/spinners without a real backend.
            Thread.sleep(forTimeInterval: Double(delayNanoseconds) / 1_000_000_000)
        }

        let fixture = resolveFixture(for: endpoint, scenario: scenario)
        let url = try fixtureURL(fixture)
        let data = try Data(contentsOf: url)

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw MockNetworkError.invalidResponse(fixture)
        }
    }

    private func resolveFixture(for endpoint: String, scenario: MockScenario) -> String {
        // Longest-prefix first. Dictionary order is unstable, so a short key like
        // "me" must not steal routes such as "me/saved-properties".
        let normalized = endpoint.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let convenienceMatch = convenienceFixtures
            .filter { normalized == $0.key || normalized.hasPrefix($0.key + "/") || normalized.hasPrefix($0.key + "?") }
            .max(by: { $0.key.count < $1.key.count })?
            .value
        let catalogMatch = MockFixtureCatalog.endpointToFixture
            .filter { endpointMatches($0.key, normalized) }
            .max(by: { $0.key.count < $1.key.count })?
            .value
        let base = convenienceMatch ?? catalogMatch ?? normalized

        switch scenario {
        case .normal, .loading:
            return base
        case .empty:
            return alternateFixture(base, suffix: ".empty")
        case .error:
            return alternateFixture(base, suffix: ".error")
        }
    }

    private func endpointMatches(_ contract: String, _ endpoint: String) -> Bool {
        let parts = contract.split(separator: " ", maxSplits: 1, omittingEmptySubsequences: true)
        let path = parts.count == 2 ? String(parts[1]) : contract
        return endpoint.hasPrefix(path.trimmingCharacters(in: CharacterSet(charactersIn: "/")))
    }

    private func alternateFixture(_ fixture: String, suffix: String) -> String {
        if fixture.hasSuffix(suffix) { return fixture }
        let candidates = [
            fixture + suffix,
            fixture.replacingOccurrences(of: ".success.page1", with: "") + suffix,
            fixture.replacingOccurrences(of: ".success.page2", with: "") + suffix,
            fixture.replacingOccurrences(of: ".success", with: "") + suffix
        ]
        return candidates.first(where: fixtureExists) ?? fixture
    }

    private func fixtureExists(_ fixture: String) -> Bool {
        let resourceName = fixture.replacingOccurrences(of: "/", with: "__")
        return bundle.url(forResource: resourceName, withExtension: "json") != nil
            || FileManager.default.fileExists(
                atPath: bundle.bundleURL
                    .appendingPathComponent("Resources/Mock")
                    .appendingPathComponent(fixture + ".json").path
            )
    }

    private func fixtureURL(_ fixture: String) throws -> URL {
        let resourceName = fixture.replacingOccurrences(of: "/", with: "__")
        if let url = bundle.url(forResource: resourceName, withExtension: "json") {
            return url
        }

        let nested = bundle.bundleURL
            .appendingPathComponent("Resources/Mock")
            .appendingPathComponent(fixture + ".json")

        if FileManager.default.fileExists(atPath: nested.path) {
            return nested
        }

        throw MockNetworkError.missingFixture(resourceName + ".json")
    }
}
