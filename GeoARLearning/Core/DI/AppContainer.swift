
import Foundation

final class ScheduleDraftStore {
    var propertyID: String = ""
    var date = Date()
    var selectedSlot = "10:00 AM"
    var durationMinutes = 45
    var type = "in_person"
    var note = ""

    func reset(for propertyID: String) {
        self.propertyID = propertyID
        date = Date()
        selectedSlot = "10:00 AM"
        durationMinutes = 45
        type = "in_person"
        note = ""
    }
}

final class AppContainer {
    let mockDataSource: MockDataSource
    let homeRepository: HomeRepository
    let propertyRepository: PropertyRepository
    let searchRepository: SearchRepository
    let userRepository: UserRepository
    let messagingRepository: MessagingRepository
    let aiChatRepository: AIChatRepository
    let viewingRepository: ViewingRepository
    let arRepository: ArExperienceRepository
    let directionsRepository: DirectionsRepository
    let authRepository: AuthRepository
    let scheduleDraft = ScheduleDraftStore()

    init() {
        let mock = MockDataSource()
        self.mockDataSource = mock
        self.homeRepository = MockHomeRepository(source: mock)
        self.propertyRepository = MockPropertyRepository(source: mock)
        self.searchRepository = MockSearchRepository(source: mock)
        self.userRepository = MockUserRepository(source: mock)
        self.messagingRepository = MockMessagingRepository(source: mock)
        self.aiChatRepository = MockAIChatRepository(source: mock)
        self.viewingRepository = MockViewingRepository(source: mock)
        self.arRepository = MockArRepository(source: mock)
        self.directionsRepository = MockDirectionsRepository(source: mock)
        self.authRepository = MockAuthRepository(source: mock)
    }
}
