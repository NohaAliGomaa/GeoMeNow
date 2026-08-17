import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var properties: [PropertySummary] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var selectedType: PropertyType?
    @Published var maxPrice: Double = 10000
    @Published var minBeds = 0
    @Published var minBaths = 0
    @Published var arOnly = false
    @Published var sortAscendingPrice = false
    @Published var savedSearchCount = 0

    private var allProperties: [PropertySummary] = []
    private let repository: SearchRepository
    private let userRepository: UserRepository

    init(repository: SearchRepository, userRepository: UserRepository) {
        self.repository = repository
        self.userRepository = userRepository
    }

    func load() { search() }

    func search() {
        isLoading = true
        error = nil
        Task {
            do {
                allProperties = try await repository.search(query: query)
                applyFilters()
                self.error = nil
            } catch {
                // Keep prior results when a transient mock decode fails.
                if allProperties.isEmpty {
                    self.error = error.localizedDescription
                    properties = []
                }
            }
            isLoading = false
        }
    }

    func applyFilters() {
        properties = SearchFilterEngine.apply(
            properties: allProperties,
            query: query,
            selectedType: selectedType,
            maxPrice: maxPrice,
            minBeds: minBeds,
            minBaths: minBaths,
            arOnly: arOnly,
            sortAscendingPrice: sortAscendingPrice
        )
    }

    func setType(_ type: PropertyType?) { selectedType = type; applyFilters() }

    func toggleSort() {
        sortAscendingPrice.toggle()
        applyFilters()
    }

    func toggleSaved(_ id: String) {
        guard !containerSessionIsGuest() else { return }
        guard let index = properties.firstIndex(where: { $0.id == id }) else { return }
        let wasSaved = properties[index].isSaved
        // Optimistic UI, matching Android behavior. Roll back if the mock call fails.
        properties[index].isSaved = !wasSaved
        if let allIndex = allProperties.firstIndex(where: { $0.id == id }) {
            allProperties[allIndex].isSaved = !wasSaved
        }

        Task {
            do {
                if wasSaved {
                    _ = try await userRepository.unsaveProperty(id)
                } else {
                    _ = try await userRepository.saveProperty(id)
                }
            } catch {
                if let i = properties.firstIndex(where: { $0.id == id }) { properties[i].isSaved = wasSaved }
                if let i = allProperties.firstIndex(where: { $0.id == id }) { allProperties[i].isSaved = wasSaved }
                self.error = error.localizedDescription
            }
        }
    }

    private func containerSessionIsGuest() -> Bool {
        // Guest sessions must not persist favorites into the shared mock store.
        UserDefaults.standard.bool(forKey: "geomenow.is_guest")
    }
}
