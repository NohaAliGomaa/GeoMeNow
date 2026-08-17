import XCTest
@testable import GeoMeNow

@MainActor
final class ViewModelTests: XCTestCase {
    private func containerDefaults() -> MockDataSource {
        MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))
    }

    func testHomeViewModelLoadsFeedAndProperties() async {
        let source = containerDefaults()
        let vm = HomeViewModel(home: MockHomeRepository(source: source), properties: MockPropertyRepository(source: source))
        vm.load()
        let loaded = await waitUntil { vm.feed != nil || vm.error != nil }
        XCTAssertTrue(loaded)
        XCTAssertNotNil(vm.feed)
        XCTAssertFalse(vm.properties.isEmpty)
        XCTAssertNil(vm.error)
    }

    func testPropertyDetailsLoadsListing() async {
        let source = containerDefaults()
        let vm = PropertyDetailsViewModel(repository: MockPropertyRepository(source: source), userRepository: MockUserRepository(source: source))
        vm.load(id: "p_riverside_apartment")
        let loaded = await waitUntil { vm.property != nil || vm.error != nil }
        XCTAssertTrue(loaded)
        XCTAssertEqual(vm.property?.id, "p_riverside_apartment")
    }

    func testSearchViewModelAppliesTypeFilter() async {
        let source = containerDefaults()
        let vm = SearchViewModel(repository: MockSearchRepository(source: source), userRepository: MockUserRepository(source: source))
        vm.load()
        _ = await waitUntil { !vm.properties.isEmpty || vm.error != nil }
        vm.setType(.apartment)
        XCTAssertTrue(vm.properties.allSatisfy { $0.propertyType == .apartment })
    }

    private func waitUntil(timeout: TimeInterval = 3, _ condition: @escaping () -> Bool) async -> Bool {
        let start = Date()
        while Date().timeIntervalSince(start) < timeout {
            if condition() { return true }
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        return condition()
    }
}
