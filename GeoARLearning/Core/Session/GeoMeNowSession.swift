import Foundation
import SwiftUI
import Combine

@MainActor
final class GeoMeNowSession: ObservableObject {
    enum Keys {
        static let onboarding = "geomenow.has_completed_onboarding"
        static let authenticated = "geomenow.is_authenticated"
        static let guest = "geomenow.is_guest"
        static let setup = "geomenow.setup_complete"
        static let permissions = "geomenow.permissions_complete"
        static let language = "geomenow.language"
        static let user = "geomenow.current_user"
    }

    private let defaults: UserDefaults

    @Published var isOnboarded = false
    @Published var isAuthenticated = false
    @Published var isGuest = false
    @Published var isSetupComplete = false
    @Published var isPermissionsComplete = false
    @Published var locale: Locale = Locale(identifier: "en")
    @Published var mode: TransactionMode = .rent
    @Published var currentUser: AppUser?
    @Published var preferences: UserPreferences?

    var canAccessMain: Bool { isAuthenticated || isGuest }
    var canSchedule: Bool { isAuthenticated && !isGuest }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        restore()
    }

    func restore() {
        isOnboarded = defaults.bool(forKey: Keys.onboarding)
        isAuthenticated = defaults.bool(forKey: Keys.authenticated)
        isGuest = defaults.bool(forKey: Keys.guest)
        isSetupComplete = defaults.bool(forKey: Keys.setup)
        isPermissionsComplete = defaults.bool(forKey: Keys.permissions)
        let language = defaults.string(forKey: Keys.language) ?? "en"
        locale = Locale(identifier: language)
        if let data = defaults.data(forKey: Keys.user),
           let user = try? JSONDecoder().decode(AppUser.self, from: data) {
            currentUser = user
        } else if !isAuthenticated && !isGuest {
            currentUser = nil
        }
        if isAuthenticated == false && isGuest == false {
            currentUser = nil
        }
    }

    func setLanguage(_ language: String) {
        defaults.set(language, forKey: Keys.language)
        locale = Locale(identifier: language)
    }

    func completeOnboarding() {
        defaults.set(true, forKey: Keys.onboarding)
        isOnboarded = true
    }

    func signIn(user: AppUser) {
        currentUser = user
        isAuthenticated = true
        isGuest = false
        persistUser(user)
        defaults.set(true, forKey: Keys.authenticated)
        defaults.set(false, forKey: Keys.guest)
    }

    func enterGuestMode() {
        isGuest = true
        isAuthenticated = false
        isSetupComplete = true
        isPermissionsComplete = true
        currentUser = AppUser(id: "u_guest", fullName: "Guest", email: "", membershipTier: "guest", memberSince: "", locale: locale.identifier)
        defaults.set(true, forKey: Keys.guest)
        defaults.set(false, forKey: Keys.authenticated)
        defaults.set(true, forKey: Keys.setup)
        defaults.set(true, forKey: Keys.permissions)
        defaults.removeObject(forKey: Keys.user)
    }

    func completeSetup() {
        defaults.set(true, forKey: Keys.setup)
        isSetupComplete = true
    }

    func completePermissions() {
        defaults.set(true, forKey: Keys.permissions)
        isPermissionsComplete = true
    }

    func signOut() {
        isAuthenticated = false
        isGuest = false
        isOnboarded = true
        currentUser = nil
        defaults.set(true, forKey: Keys.onboarding)
        defaults.set(false, forKey: Keys.authenticated)
        defaults.set(false, forKey: Keys.guest)
        defaults.removeObject(forKey: Keys.user)
    }

    private func persistUser(_ user: AppUser) {
        if let data = try? JSONEncoder().encode(user) {
            defaults.set(data, forKey: Keys.user)
        }
    }
}
