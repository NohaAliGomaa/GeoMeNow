
import SwiftUI

struct GeoMeNowAppShell: View {
    let container: AppContainer
    @State private var tab: BottomTab
    @State private var path: [AppScreen] = []

    init(container: AppContainer, initialTab: BottomTab = .home) {
        self.container = container
        _tab = State(initialValue: initialTab)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                Group {
                    switch tab {
                    case .home:
                        HomeRoute(container: container, navigate: push)
                    case .explore:
                        SearchRoute(container: container, navigate: push)
                    case .ar:
                        ArDiscoveryRoute(
                            container: container,
                            onExit: { tab = .home },
                            onNavigate: { push(.navigation("p_riverside_apartment")) },
                            onViewDetails: { push(.property("p_riverside_apartment")) }
                        )
                        .safeAreaPadding(.bottom, 12)
                    case .messages:
                        MessagesRoute(container: container, navigate: push)
                    case .profile:
                        ProfileRoute(container: container, navigate: push)
                    }
                }
                .safeAreaPadding(.bottom, 72)

                GeoMeNowBottomBar(tab: $tab)
            }
            .navigationDestination(for: AppScreen.self) { screen in
                destination(screen)
            }
        }
    }

    private func push(_ screen: AppScreen) {
        path.navigate(to: screen)
    }

    @ViewBuilder
    private func destination(_ screen: AppScreen) -> some View {
        switch screen {
        case .home: HomeRoute(container: container, navigate: push)
        case .explore: SearchRoute(container: container, navigate: push)
        case .ar: ArDiscoveryRoute(container: container, onExit: { pop() }, onNavigate: { push(.navigation("p_riverside_apartment")) }, onViewDetails: { push(.property("p_riverside_apartment")) })
        case .messages: MessagesRoute(container: container, navigate: push)
        case .profile: ProfileRoute(container: container, navigate: push)
        case .property(let id): PropertyDetailsRoute(container: container, propertyID: id, navigate: push)
        case .saved: SavedPropertiesRoute(container: container, navigate: push)
        case .arHistory: ArHistoryRoute()
        case .agentChat(let id): AgentChatRoute(conversationID: id, container: container, navigate: push)
        case .aiChat: AiChatRoute(container: container, navigate: push)
        case .navigation(let id): PropertyNavigationRoute(container: container, propertyID: id, onExit: { pop() })
        case .propertyAR(let id): PropertyArRoute(container: container, propertyID: id, onExit: { pop() }, onNavigate: { push(.navigation(id)) }, onViewDetails: { push(.property(id)) })
        case .schedule(let id): ScheduleRoute(container: container, propertyID: id, onFinish: { path.removeAll() }, onCancel: { pop() })
        case .profileEdit(let kind): ProfileEditRoute(kind: kind)
        case .preferences: PreferencesRoute(container: container)
        case .permissions: PermissionSetupRoute(container: container, onComplete: { pop() }, onLaunchAr: { tab = .ar; path.removeAll() })
        case .cameraAccess: CameraAccessRoute(onNext: { pop() }, onBack: { pop() })
        case .gpsAccess: GPSAccessRoute(onNext: { pop() }, onBack: { pop() })
        case .locationAccess: LocationAccessRoute(onNext: { pop() }, onBack: { pop() })
        case .vpsAccess: VPSAccessRoute(onFinish: { pop() }, onBack: { pop() })
        }
    }

    private func pop() {
        if !path.isEmpty { path.removeLast() }
    }
}

struct GeoMeNowBottomBar: View {
    @Binding var tab: BottomTab
    var body: some View {
        HStack(spacing: 8) {
            tabItem(.home, "house", "tab_home")
            tabItem(.explore, "safari", "tab_explore")
            ZStack {
                Button { tab = .ar } label: {
                    Image(systemName: "camera.viewfinder").font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white).frame(width: 62, height: 62)
                        .background(GeoMeNowTheme.teal500).clipShape(Circle())
                        .shadow(radius: 7, y: 3)
                }
                .accessibilityLabel(Text("tab_ar"))
                .offset(y: -18)
            }.frame(width: 72)
            tabItem(.messages, "bubble.left.and.bubble.right", "tab_messages")
            tabItem(.profile, "person", "tab_profile")
        }
        .frame(height: 68)
        .frame(maxWidth: .infinity)
        .background(.white)
        .shadow(color: .black.opacity(0.1), radius: 10, y: -2)
    }

    @ViewBuilder private func tabItem(_ value: BottomTab, _ icon: String, _ title: String) -> some View {
        Button { tab = value } label: {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 21, weight: tab == value ? .semibold : .regular))
                Text(LocalizedStringKey(title)).font(.system(size: 10, weight: tab == value ? .bold : .regular))
            }
            .foregroundStyle(tab == value ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral400)
            .frame(maxWidth: .infinity)
        }
    }
}
