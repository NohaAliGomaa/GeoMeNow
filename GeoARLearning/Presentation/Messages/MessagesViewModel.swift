import Foundation
import Combine
import SwiftUI

@MainActor
final class MessagesViewModel: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var upcoming: [ViewingAppointment] = []
    @Published var messages: [ChatMessage] = []
    @Published var searchQuery = ""
    @Published var isLoading = false
    @Published var error: String?
    let repository: MessagingRepository
    let viewingRepository: ViewingRepository
    init(repository: MessagingRepository, viewingRepository: ViewingRepository) {
        self.repository = repository
        self.viewingRepository = viewingRepository
    }

    var filteredConversations: [Conversation] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return conversations }
        return conversations.filter {
            $0.agent.name.lowercased().contains(query) ||
            $0.property.title.lowercased().contains(query) ||
            $0.lastMessage.preview.lowercased().contains(query)
        }
    }

    var unreadTotal: Int { conversations.reduce(0) { $0 + $1.lastMessage.unreadCount } }

    func load() {
        isLoading = true
        Task {
            do {
                conversations = try await repository.getConversations()
                upcoming = (try? await viewingRepository.getUpcoming()) ?? []
                self.error = nil
            } catch {
                self.error = error.localizedDescription
            }
            isLoading = false
        }
    }

    func loadMessages(conversationID: String) {
        Task { messages = (try? await repository.getMessages(conversationID: conversationID)) ?? [] }
    }

    func send(conversationID: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let local = ChatMessage(
            id: UUID().uuidString,
            conversationID: conversationID,
            sender: "user",
            type: "text",
            text: trimmed,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
        messages.append(local)
        Task {
            _ = try? await repository.sendMessage(conversationID: conversationID, text: trimmed)
        }
    }
}

@MainActor
final class AIChatViewModel: ObservableObject {
    @Published var messages: [AIChatMessage] = []
    @Published var isSending = false
    @Published var error: String?
    let repository: AIChatRepository
    init(repository: AIChatRepository) { self.repository = repository }
    func load() { Task { do { messages = try await repository.getMessages(); self.error = nil } catch { self.error = error.localizedDescription } } }
    func send(_ text: String) {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        isSending = true
        Task {
            do {
                let (user, assistant) = try await repository.sendMessage(text: value)
                messages.append(user)
                try? await Task.sleep(nanoseconds: 300_000_000)
                messages.append(assistant)
                // avoid shadowing the catch `error` by assigning to the property explicitly
                self.error = nil
            } catch { self.error = error.localizedDescription }
            isSending = false
        }
    }
}
