import XCTest
@testable import GeoMeNow

final class RepositoryTests: XCTestCase {
    func testMockSearchFiltersByQuery() async throws {
        let source = MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))
        let repository = MockSearchRepository(source: source)
        let all = try await repository.search(query: "")
        XCTAssertFalse(all.isEmpty)
        let filtered = try await repository.search(query: all[0].title)
        XCTAssertTrue(filtered.allSatisfy { $0.title.localizedCaseInsensitiveContains(all[0].title) })
    }

    func testCreateViewingKeepsUserChoices() throws {
        let source = MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))
        let appointment = try source.createViewing(
            propertyID: "p_riverside_apartment",
            slotStart: "2026-07-22T10:00:00Z",
            durationMinutes: 45,
            type: "in_person",
            note: "Parking"
        )
        XCTAssertEqual(appointment.slotStart, "2026-07-22T10:00:00Z")
        XCTAssertEqual(appointment.durationMinutes, 45)
        XCTAssertEqual(appointment.type, "in_person")
        XCTAssertEqual(appointment.note, "Parking")
        XCTAssertEqual(appointment.status, "requested")
    }

    func testAuthRejectsInvalidPassword() {
        let source = MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))
        XCTAssertThrowsError(try source.login(identifier: "noha@example.com", password: "wrong"))
    }
}

@MainActor
final class ScheduleViewModelTests: XCTestCase {
    func testCannotConfirmWithoutSlot() {
        let draft = ScheduleDraftStore()
        let vm = ScheduleViewModel(
            propertyID: "p1",
            propertyRepository: MockPropertyRepository(source: MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))),
            viewingRepository: MockViewingRepository(source: MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))),
            draft: draft
        )
        XCTAssertFalse(vm.canConfirm)
        vm.selectedSlot = "10:00 AM"
        XCTAssertFalse(vm.canConfirm)
    }

    func testAppendChipRespectsLimit() {
        let draft = ScheduleDraftStore()
        let source = MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))
        let vm = ScheduleViewModel(
            propertyID: "p1",
            propertyRepository: MockPropertyRepository(source: source),
            viewingRepository: MockViewingRepository(source: source),
            draft: draft
        )
        vm.appendChip(String(repeating: "a", count: 400))
        XCTAssertEqual(vm.note.count, 300)
        vm.note = "Hello"
        vm.appendChip("Parking")
        XCTAssertTrue(vm.note.contains("Parking"))
    }

    func testDurationHintKeys() {
        let draft = ScheduleDraftStore()
        let source = MockDataSource(savedStore: UserDefaultsSavedPropertyStore(defaults: UserDefaults(suiteName: UUID().uuidString)!))
        let vm = ScheduleViewModel(
            propertyID: "p1",
            propertyRepository: MockPropertyRepository(source: source),
            viewingRepository: MockViewingRepository(source: source),
            draft: draft
        )
        vm.durationMinutes = 30
        XCTAssertEqual(vm.durationHintKey, "schedule_duration_hint_30")
        vm.durationMinutes = 60
        XCTAssertEqual(vm.durationHintKey, "schedule_duration_hint_60")
    }
}
