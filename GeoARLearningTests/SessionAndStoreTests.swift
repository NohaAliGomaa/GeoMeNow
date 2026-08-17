import XCTest
@testable import GeoMeNow

@MainActor
final class SessionPersistenceTests: XCTestCase {
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "GeoMeNow.SessionTests.\(UUID().uuidString)")
    }

    override func tearDown() {
        if let suite = defaults.persistentDomain(forName: defaults.dictionaryRepresentation().keys.first ?? "") {
            _ = suite
        }
        super.tearDown()
    }

    func testLoginSurvivesRelaunchUntilLogout() {
        let session = GeoMeNowSession(defaults: defaults)
        let user = AppUser(id: "u1", fullName: "Noha Ali", email: "noha@example.com", membershipTier: "premium", memberSince: "2025")
        session.completeOnboarding()
        session.signIn(user: user)
        session.completeSetup()
        session.completePermissions()

        let restored = GeoMeNowSession(defaults: defaults)
        XCTAssertTrue(restored.isOnboarded)
        XCTAssertTrue(restored.isAuthenticated)
        XCTAssertTrue(restored.isSetupComplete)
        XCTAssertTrue(restored.isPermissionsComplete)
        XCTAssertEqual(restored.currentUser?.email, "noha@example.com")

        restored.signOut()
        let afterLogout = GeoMeNowSession(defaults: defaults)
        XCTAssertTrue(afterLogout.isOnboarded)
        XCTAssertFalse(afterLogout.isAuthenticated)
        XCTAssertNil(afterLogout.currentUser)
        XCTAssertTrue(afterLogout.isSetupComplete)
        XCTAssertTrue(afterLogout.isPermissionsComplete)
    }

    func testLanguagePersists() {
        let session = GeoMeNowSession(defaults: defaults)
        session.setLanguage("ar")
        let restored = GeoMeNowSession(defaults: defaults)
        XCTAssertTrue(restored.locale.identifier.hasPrefix("ar"))
    }
}

final class SavedPropertyStoreTests: XCTestCase {
    func testSaveAndUnsave() {
        let defaults = UserDefaults(suiteName: "GeoMeNow.SavedTests.\(UUID().uuidString)")!
        let store = UserDefaultsSavedPropertyStore(defaults: defaults)
        XCTAssertFalse(store.hasStoredValue())
        store.setSaved(true, propertyID: "p1")
        XCTAssertTrue(store.loadIDs().contains("p1"))
        store.setSaved(false, propertyID: "p1")
        XCTAssertFalse(store.loadIDs().contains("p1"))
        XCTAssertTrue(store.hasStoredValue())
    }
}

final class ScheduleDraftStoreTests: XCTestCase {
    func testResetClearsBookingFields() {
        let draft = ScheduleDraftStore()
        draft.selectedSlot = "4:00 PM"
        draft.note = "Parking"
        draft.durationMinutes = 60
        draft.type = "virtual"
        draft.reset(for: "p_marina")
        XCTAssertEqual(draft.propertyID, "p_marina")
        XCTAssertEqual(draft.selectedSlot, "10:00 AM")
        XCTAssertEqual(draft.durationMinutes, 45)
        XCTAssertEqual(draft.type, "in_person")
        XCTAssertTrue(draft.note.isEmpty)
    }
}
