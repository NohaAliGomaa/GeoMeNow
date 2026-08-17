
import SwiftUI

@main
struct GeoARLearningApp: App {
    @StateObject private var session = GeoMeNowSession()
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            GeoMeNowRootView(container: container)
                .environmentObject(session)
                .tint(GeoMeNowTheme.teal500)
        }
    }
}
