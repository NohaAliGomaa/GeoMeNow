
import Foundation

final class MockDataSource {
    private let network = MockNetworkLayer()
    private let savedStore: SavedPropertyStore
    private var preferencesCache: UserPreferences?
    private var savedPropertyIDs: Set<String>?

    init(savedStore: SavedPropertyStore = UserDefaultsSavedPropertyStore()) {
        self.savedStore = savedStore
    }
    func home() throws -> HomeFeed { try network.request("home/feed", as: MockEnvelope<HomeFeed>.self).data }
    func search() throws -> [PropertySummary] {
        let items = try network.request("properties/search", as: MockEnvelope<[PropertySummary]>.self).data
        let ids = try currentSavedIDs()
        return items.map { item in var copy = item; copy.isSaved = ids.contains(item.id); return copy }
    }
    func property(id: String = "p_riverside_apartment") throws -> Property {
        let template = try network.request("properties/detail", as: MockEnvelope<Property>.self).data
        if id == template.id {
            var value = template
            value.isSaved = try currentSavedIDs().contains(value.id)
            return value
        }

        let candidates = try allPropertySummaries()
        guard let summary = candidates.first(where: { $0.id == id }) else { return template }
        var value = Property(template: template, summary: summary)
        value.isSaved = try currentSavedIDs().contains(value.id)
        return value
    }
    func nearby() throws -> [PropertySummary] {
        let payload = try network.request("properties/nearby", as: MockEnvelope<NearbyPayload>.self).data
        let ids = try currentSavedIDs()
        return payload.properties.map { item in var copy = item; copy.isSaved = ids.contains(item.id); return copy }
    }
    func user() throws -> AppUser { try network.request("me", as: MockEnvelope<AppUser>.self).data }
    func conversations() throws -> [Conversation] { try network.request("conversations", as: MockEnvelope<[Conversation]>.self).data }
    func conversationMessages() throws -> [ChatMessage] { try network.requestFixture("conversations/messages.success.page1", as: MockEnvelope<[ChatMessage]>.self).data }
    func postConversationMessage(_ text: String) throws -> ChatMessage {
        // Fixture shape is a ChatMessage envelope (not AI post payload). Keep a
        // local echo so composer always works even if the fixture drifts.
        if let posted = try? network.requestFixture("conversations/messages.post.success", as: MockEnvelope<ChatMessage>.self).data {
            return ChatMessage(
                id: UUID().uuidString,
                conversationID: posted.conversationID,
                sender: "user",
                type: "text",
                text: text,
                createdAt: ISO8601DateFormatter().string(from: Date())
            )
        }
        return ChatMessage(
            id: UUID().uuidString,
            conversationID: "c_lumina",
            sender: "user",
            type: "text",
            text: text,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
    }
    func aiMessages() throws -> [AIChatMessage] { try network.requestFixture("ai/geochat.messages.get.success", as: MockEnvelope<[AIChatMessage]>.self).data }
    func postAIMessage(_ text: String) throws -> AIChatMessage {
        _ = try? network.requestFixture("ai/geochat.messages.post.success", as: MockEnvelope<AIMessagePostPayload>.self)
        return AIChatMessage(id: UUID().uuidString, sender: "user", text: text, createdAt: ISO8601DateFormatter().string(from: Date()))
    }
    func aiReply(for text: String) -> AIChatMessage {
        let lower = text.lowercased()
        let replyKey: String
        if matchesAny(lower, ["budget", "ميزان", "تعديل الميزانية", "price", "سعر"]) {
            replyKey = "ai_reply_budget"
        } else if matchesAny(lower, ["schedule", "جدولة", "viewing", "معاينة", "tour"]) {
            replyKey = "ai_reply_schedule"
        } else if matchesAny(lower, ["map", "خريط", "area", "منطقة", "nearby", "قريب"]) {
            replyKey = "ai_reply_map"
        } else if matchesAny(lower, ["ar", "واقع", "augmented", "scan"]) {
            replyKey = "ai_reply_ar"
        } else if matchesAny(lower, ["hello", "hi", "hey", "مرحبا", "السلام", "اهلا", "أهلا"]) {
            replyKey = "ai_reply_hello"
        } else if matchesAny(lower, ["bed", "غرف", "bath", "حمام"]) {
            replyKey = "ai_reply_beds"
        } else {
            replyKey = "ai_reply_default"
        }
        return AIChatMessage(
            id: UUID().uuidString,
            sender: "assistant",
            text: L10n.string(replyKey),
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
    }

    private func matchesAny(_ text: String, _ tokens: [String]) -> Bool {
        tokens.contains { text.contains($0.lowercased()) || text.contains($0) }
    }
    func upcoming() throws -> [ViewingAppointment] { try network.request("viewings/upcoming", as: MockEnvelope<[ViewingFixture]>.self).data.map(\.appointment) }
    func createViewing(propertyID: String, slotStart: String, durationMinutes: Int, type: String, note: String?) throws -> ViewingAppointment {
        let envelope = try network.requestFixture("viewings/create.success", as: MockEnvelope<ViewingAppointment>.self)
        // The Android mock returns a deterministic appointment payload. Keep the response
        // shape identical while applying the user's selected booking values for the demo.
        let base = envelope.data
        return ViewingAppointment(
            id: base.id,
            property: base.property,
            slotStart: slotStart,
            durationMinutes: durationMinutes,
            type: type,
            status: "requested",
            note: note ?? base.note,
            agent: base.agent
        )
    }
    func arOverlays() throws -> [ArOverlay] { try network.request("ar/properties", as: MockEnvelope<ArPayload>.self).data.overlays }
    func directions() throws -> NavigationRoute { try network.request("routing/directions", as: MockEnvelope<NavigationRoute>.self).data }
    func login(identifier: String, password: String) throws -> AppUser {
        let data: Data
        do {
            let url = try fixtureURL("auth/login.success")
            data = try Data(contentsOf: url)
        } catch {
            data = Data(#"{"data":{"user":{"id":"u_noha_ali","full_name":"Noha Ali","email":"nohagomaa@gmail.com","avatar_url":null,"membership":{"tier":"premium","member_since":"2025-01-12"},"locale":"en-US"}},"_mock_credentials":{"email":"nohagomaa@gmail.com","password":"test@123","full_name":"Noha Ali"}}"#.utf8)
        }
        let envelope = try JSONDecoder().decode(MockLoginEnvelope.self, from: data)
        let identifier = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let matchesEmail = envelope.mockCredentials.email.caseInsensitiveCompare(identifier) == .orderedSame
        let matchesName = envelope.mockCredentials.fullName.caseInsensitiveCompare(identifier) == .orderedSame
        guard (matchesEmail || matchesName), envelope.mockCredentials.password == password else {
            throw MockAuthError.invalidCredentials
        }
        return envelope.data.user
    }

    func oauth(provider: String) throws -> AppUser {
        let fixture = provider.lowercased() == "apple" ? "auth/oauth.apple.success" : "auth/oauth.google.success"
        struct OAuthEnvelope: Decodable { let data: OAuthData }
        struct OAuthData: Decodable { let user: AppUser }
        return try network.requestFixture(fixture, as: OAuthEnvelope.self).data.user
    }

    func forgotPassword(email: String) throws -> String {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.contains("@") else { throw MockAuthError.validation }
        struct Envelope: Decodable {
            let data: Payload
            struct Payload: Decodable { let message: String }
        }
        return try JSONDecoder().decode(Envelope.self, from: Data(contentsOf: try fixtureURL("auth/password.forgot.success"))).data.message
    }

    func register(name: String, email: String, password: String) throws -> AppUser {
        let url = try fixtureURL("auth/register.success")
        let envelope = try JSONDecoder().decode(MockRegisterEnvelope.self, from: Data(contentsOf: url))
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              email.contains("@"), password.count >= 6 else {
            throw MockAuthError.validation
        }
        return AppUser(id: envelope.data.user.id,
                       fullName: name,
                       email: email,
                       avatarURL: envelope.data.user.avatarURL,
                       membershipTier: "premium",
                       memberSince: envelope.data.user.memberSince,
                       locale: "en-US")
    }

    func preferences() throws -> UserPreferences {
        if let preferencesCache { return preferencesCache }
        let value = try network.request("me/preferences", as: MockEnvelope<UserPreferences>.self).data
        preferencesCache = value
        return value
    }

    func savePreferences(_ value: UserPreferences) throws -> UserPreferences {
        // Mirrors PUT /me/preferences from the Android mock layer and keeps the
        // response in-memory for subsequent screens during this app session.
        preferencesCache = value
        return value
    }

    func saveProperty(_ propertyID: String) throws -> Bool {
        let response = try network.requestFixture("me/saved-properties.put.success", as: MockEnvelope<SaveResult>.self).data
        var ids = try currentSavedIDs(); ids.insert(propertyID); savedPropertyIDs = ids
        savedStore.replaceIDs(ids)
        return response.saved
    }

    func unsaveProperty(_ propertyID: String) throws -> Bool {
        _ = try network.requestFixture("me/saved-properties.delete.success", as: EmptyEnvelope.self)
        var ids = try currentSavedIDs(); ids.remove(propertyID); savedPropertyIDs = ids
        savedStore.replaceIDs(ids)
        return true
    }

    func savedProperties() throws -> [PropertySummary] {
        let ids = try currentSavedIDs()
        return try allPropertySummaries()
            .filter { ids.contains($0.id) }
            .map { item in var copy = item; copy.isSaved = true; return copy }
    }

    private func allPropertySummaries() throws -> [PropertySummary] {
        let page1 = try network.request("properties/search", as: MockEnvelope<[PropertySummary]>.self).data
        let page2 = try network.requestFixture("properties__search.success.page2", as: MockEnvelope<[PropertySummary]>.self).data
        let nearby = try network.request("properties/nearby", as: MockEnvelope<NearbyPayload>.self).data.properties
        var byID: [String: PropertySummary] = [:]
        for item in page1 + page2 + nearby { byID[item.id] = item }
        return Array(byID.values)
    }

    private func currentSavedIDs() throws -> Set<String> {
        if let savedPropertyIDs { return savedPropertyIDs }
        let persisted = savedStore.loadIDs()
        if savedStore.hasStoredValue() {
            savedPropertyIDs = persisted
            return persisted
        }
        let fixtureIDs = (try? network.request("me/saved-properties", as: MockEnvelope<[PropertySummary]>.self).data.map(\.id)) ?? []
        let ids = Set(fixtureIDs)
        savedStore.replaceIDs(ids)
        savedPropertyIDs = ids
        return ids
    }

    func permissions() throws -> PermissionStatus {
        // The Android fixture is a 204/null payload. The iOS UI derives the live
        // state from AVFoundation/CoreLocation and uses this fixture as the
        // successful registration acknowledgement.
        return PermissionStatus(camera: "unknown", location: "unknown", notifications: "unknown", visualPositioning: "ready", arEngine: "ready")
    }

    private func fixtureURL(_ fixture: String) throws -> URL {
        let name = fixture.replacingOccurrences(of: "/", with: "__")
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            throw MockNetworkError.missingFixture(name + ".json")
        }
        return url
    }

    private struct MockLoginEnvelope: Decodable {
        let data: LoginData
        let mockCredentials: Credentials
        enum CodingKeys: String, CodingKey { case data; case mockCredentials = "_mock_credentials" }
        struct LoginData: Decodable { let user: AppUser }
        struct Credentials: Decodable {
            let email: String; let password: String; let fullName: String
            enum CodingKeys: String, CodingKey { case email, password; case fullName = "full_name" }
        }
    }
    private struct MockRegisterEnvelope: Decodable {
        let data: RegisterData
        struct RegisterData: Decodable { let user: RegisterUser }
        struct RegisterUser: Decodable {
            let id: String
            let fullName: String
            let email: String
            let avatarURL: String?
            var memberSince: String { "2025-01-12" }
            enum CodingKeys: String, CodingKey { case id; case fullName = "full_name"; case email; case avatarURL = "avatar_url" }
        }
    }

    private struct NearbyPayload: Codable { let properties: [PropertySummary] }
    private struct SaveResult: Codable { let saved: Bool }
    private struct EmptyEnvelope: Codable { let data: EmptyValue? }
    private struct EmptyValue: Codable {}
    private struct AIMessagePostPayload: Codable {
        let userMessage: PostedMessage
        enum CodingKeys: String, CodingKey { case userMessage = "user_message" }
        struct PostedMessage: Codable { let id: String; let sender: String; let text: String; let createdAt: String; enum CodingKeys: String, CodingKey { case id,sender,text; case createdAt = "created_at" } }
    }
    private struct ViewingFixture: Codable {
        let appointment: ViewingAppointment
    }
    private struct ArPayload: Codable {
        let detectedCount: Int
        let radiusM: Int
        let overlays: [ArOverlay]
        enum CodingKeys: String, CodingKey {
            case detectedCount = "detected_count"
            case radiusM = "radius_m"
            case overlays
        }
    }
}


private extension Property {
    init(template: Property, summary: PropertySummary) {
        self.id = summary.id
        self.title = summary.title
        self.address = summary.address
        self.lat = summary.lat
        self.lng = summary.lng
        self.distanceM = summary.distanceM
        self.price = summary.price
        self.beds = summary.beds
        self.baths = summary.baths
        self.sqft = summary.sqft
        self.floor = summary.floor
        self.isSaved = summary.isSaved
        self.verified = summary.badges.contains { $0.localizedCaseInsensitiveContains("verified") } || template.verified
        self.arReady = summary.badges.contains { $0.localizedCaseInsensitiveContains("ar") }
        self.priceVsAvgPercent = template.priceVsAvgPercent
        self.description = template.description
        self.amenities = template.amenities
        self.buildingAmenities = template.buildingAmenities
        self.media = template.media
        self.ai = template.ai
        self.agent = template.agent
        self.badges = summary.badges
    }
}
