
import Foundation
import Combine
@MainActor
final class PropertyArViewModel: ObservableObject {
    @Published var overlays: [ArOverlay] = []
    @Published var route: NavigationRoute?
    @Published var isNavigating = false
    let arRepository: ArExperienceRepository
    let directions: DirectionsRepository
    init(arRepository: ArExperienceRepository, directions: DirectionsRepository) {
        self.arRepository=arRepository; self.directions=directions
    }
    func load() {
        Task { overlays = (try? await arRepository.getOverlays()) ?? [] }
    }
    func startNavigation() {
        Task {
            route = try? await directions.getDirections()
            isNavigating = route != nil
        }
    }
}
