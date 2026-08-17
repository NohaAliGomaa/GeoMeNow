
import Foundation

final class MockHomeRepository: HomeRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getHomeFeed() async throws -> HomeFeed { try source.home() }
}

final class MockPropertyRepository: PropertyRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getProperty(id: String) async throws -> Property {
        try source.property(id: id)
    }
    func getNearby() async throws -> [PropertySummary] { try source.nearby() }
}

final class MockSearchRepository: SearchRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func search(query: String) async throws -> [PropertySummary] {
        let all = try source.search()
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return all }
        return all.filter { "\($0.title) \($0.address)".localizedCaseInsensitiveContains(query) }
    }
}

final class MockUserRepository: UserRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getCurrentUser() async throws -> AppUser { try source.user() }
    func getPreferences() async throws -> UserPreferences { try source.preferences() }
    func savePreferences(_ preferences: UserPreferences) async throws -> UserPreferences { try source.savePreferences(preferences) }
    func saveProperty(_ propertyID: String) async throws -> Bool { try source.saveProperty(propertyID) }
    func unsaveProperty(_ propertyID: String) async throws -> Bool { try source.unsaveProperty(propertyID) }
    func getSavedProperties() async throws -> [PropertySummary] { try source.savedProperties() }
}

final class MockMessagingRepository: MessagingRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getConversations() async throws -> [Conversation] { try source.conversations() }
    func getMessages(conversationID: String) async throws -> [ChatMessage] { try source.conversationMessages() }
    func sendMessage(conversationID: String, text: String) async throws -> ChatMessage { try source.postConversationMessage(text) }
}

final class MockAIChatRepository: AIChatRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getMessages() async throws -> [AIChatMessage] { try source.aiMessages() }
    func sendMessage(text: String) async throws -> (AIChatMessage, AIChatMessage) {
        let user = try source.postAIMessage(text)
        return (user, source.aiReply(for: text))
    }
}

final class MockViewingRepository: ViewingRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getUpcoming() async throws -> [ViewingAppointment] { try source.upcoming() }
    func createViewing(propertyID: String, slotStart: String, durationMinutes: Int, type: String, note: String?) async throws -> ViewingAppointment {
        try source.createViewing(propertyID: propertyID, slotStart: slotStart, durationMinutes: durationMinutes, type: type, note: note)
    }
}

final class MockArRepository: ArExperienceRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getOverlays() async throws -> [ArOverlay] { try source.arOverlays() }
}

final class MockDirectionsRepository: DirectionsRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func getDirections() async throws -> NavigationRoute { try source.directions() }
}

enum MockAuthError: LocalizedError {
    case invalidCredentials
    case validation
    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return L10n.string("auth_error_invalid_credentials")
        case .validation: return L10n.string("auth_error_validation")
        }
    }
}

final class MockAuthRepository: AuthRepository {
    let source: MockDataSource
    init(source: MockDataSource) { self.source = source }
    func login(identifier: String, password: String) async throws -> AppUser { try source.login(identifier: identifier, password: password) }
    func register(name: String, email: String, password: String) async throws -> AppUser { try source.register(name: name, email: email, password: password) }
    func oauth(provider: String) async throws -> AppUser { try source.oauth(provider: provider) }
    func forgotPassword(email: String) async throws -> String { try source.forgotPassword(email: email) }
}
