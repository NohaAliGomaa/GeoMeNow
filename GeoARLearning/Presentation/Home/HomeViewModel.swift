
import Foundation
import Combine
@MainActor
final class HomeViewModel: ObservableObject {
    @Published var feed: HomeFeed?
    @Published var properties: [PropertySummary] = []
    @Published var query = ""
    @Published var selectedCategory = 0
    @Published var isLoading = false
    @Published var error: String?
    let home: HomeRepository
    let propertiesRepo: PropertyRepository
    init(home: HomeRepository, properties: PropertyRepository) { self.home=home; self.propertiesRepo=properties }

    func load() {
        isLoading = true
        error = nil
        Task {
            async let feedTask = home.getHomeFeed()
            async let nearbyTask = propertiesRepo.getNearby()

            do {
                feed = try await feedTask
            } catch {
                self.error = error.localizedDescription
            }

            do {
                properties = try await nearbyTask
            } catch {
                if self.error == nil { self.error = error.localizedDescription }
            }

            if feed != nil || !properties.isEmpty {
                self.error = nil
            }
            isLoading = false
        }
    }
}
