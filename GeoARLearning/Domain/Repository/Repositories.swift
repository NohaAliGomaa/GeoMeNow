
import Foundation

protocol HomeRepository {
    func getHomeFeed() async throws -> HomeFeed
}
protocol PropertyRepository {
    func getProperty(id: String) async throws -> Property
    func getNearby() async throws -> [PropertySummary]
}
protocol SearchRepository {
    func search(query: String) async throws -> [PropertySummary]
}
protocol UserRepository {
    func getCurrentUser() async throws -> AppUser
    func getPreferences() async throws -> UserPreferences
    func savePreferences(_ preferences: UserPreferences) async throws -> UserPreferences
    func saveProperty(_ propertyID: String) async throws -> Bool
    func unsaveProperty(_ propertyID: String) async throws -> Bool
    func getSavedProperties() async throws -> [PropertySummary]
}
protocol MessagingRepository {
    func getConversations() async throws -> [Conversation]
    func getMessages(conversationID: String) async throws -> [ChatMessage]
    func sendMessage(conversationID: String, text: String) async throws -> ChatMessage
}
protocol AIChatRepository {
    func getMessages() async throws -> [AIChatMessage]
    func sendMessage(text: String) async throws -> (AIChatMessage, AIChatMessage)
}
protocol ViewingRepository {
    func getUpcoming() async throws -> [ViewingAppointment]
    func createViewing(propertyID: String, slotStart: String, durationMinutes: Int, type: String, note: String?) async throws -> ViewingAppointment
}
protocol ArExperienceRepository {
    func getOverlays() async throws -> [ArOverlay]
}
protocol DirectionsRepository {
    func getDirections() async throws -> NavigationRoute
}
protocol AuthRepository {
    func login(identifier: String, password: String) async throws -> AppUser
    func register(name: String, email: String, password: String) async throws -> AppUser
    func oauth(provider: String) async throws -> AppUser
    func forgotPassword(email: String) async throws -> String
}
