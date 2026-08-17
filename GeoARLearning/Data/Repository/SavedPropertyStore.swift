import Foundation

/// Local persistence used while the backend is mocked.  The repository talks to
/// this abstraction instead of directly depending on UserDefaults, so the real
/// API can later replace the persistence implementation without changing UI code.
protocol SavedPropertyStore {
    func loadIDs() -> Set<String>
    func hasStoredValue() -> Bool
    func setSaved(_ saved: Bool, propertyID: String)
    func replaceIDs(_ ids: Set<String>)
}

final class UserDefaultsSavedPropertyStore: SavedPropertyStore {
    private let defaults: UserDefaults
    private let key = "GeoMeNow.savedPropertyIDs.v1"
    private let initializedKey = "GeoMeNow.savedPropertyIDs.initialized"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadIDs() -> Set<String> {
        Set(defaults.stringArray(forKey: key) ?? [])
    }

    func hasStoredValue() -> Bool { defaults.bool(forKey: initializedKey) }

    func setSaved(_ saved: Bool, propertyID: String) {
        var ids = loadIDs()
        if saved { ids.insert(propertyID) } else { ids.remove(propertyID) }
        replaceIDs(ids)
    }

    func replaceIDs(_ ids: Set<String>) {
        defaults.set(Array(ids).sorted(), forKey: key)
        defaults.set(true, forKey: initializedKey)
    }
}
