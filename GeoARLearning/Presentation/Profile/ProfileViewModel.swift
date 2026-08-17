import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var user: AppUser?
    @Published var preferences: UserPreferences?
    let repository: UserRepository
    init(repository: UserRepository) { self.repository = repository }
    func load() async {
        async let userTask = repository.getCurrentUser()
        async let preferencesTask = repository.getPreferences()
        user = try? await userTask
        preferences = try? await preferencesTask
    }
}
