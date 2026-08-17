import Foundation
import Combine

@MainActor
final class PropertyDetailsViewModel: ObservableObject {
    @Published var property: Property?
    @Published var isLoading = true
    @Published var error: String?
    private let repository: PropertyRepository
    private let userRepository: UserRepository

    init(repository: PropertyRepository, userRepository: UserRepository) {
        self.repository = repository
        self.userRepository = userRepository
    }

    func load(id: String) {
        isLoading = true
        Task {
            do {
                property = try await repository.getProperty(id: id)
                error = nil
            } catch {
                self.error = error.localizedDescription
            }
            isLoading = false
        }
    }

    func toggleSaved() {
        guard let property else { return }
        let wasSaved = property.isSaved
        self.property = propertyWithSaved(property, saved: !wasSaved)
        Task {
            do {
                if wasSaved {
                    _ = try await userRepository.unsaveProperty(property.id)
                } else {
                    _ = try await userRepository.saveProperty(property.id)
                }
            } catch {
                if let current = self.property { self.property = propertyWithSaved(current, saved: wasSaved) }
                self.error = error.localizedDescription
            }
        }
    }

    private func propertyWithSaved(_ value: Property, saved: Bool) -> Property {
        var copy = value
        copy.isSaved = saved
        return copy
    }
}
