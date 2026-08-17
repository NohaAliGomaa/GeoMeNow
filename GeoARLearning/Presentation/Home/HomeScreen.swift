import SwiftUI
import MapKit

struct HomeRoute: View {
    let container: AppContainer
    let navigate: (AppScreen) -> Void
    @StateObject private var vm: HomeViewModel
    @State private var search = ""
    @State private var categoryIndex = 1 // Rent matches Figma default
    init(container: AppContainer, navigate: @escaping (AppScreen) -> Void) {
        self.container = container; self.navigate = navigate
        _vm = StateObject(wrappedValue: HomeViewModel(home: container.homeRepository, properties: container.propertyRepository))
    }
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HomeFigmaHeader(greeting: vm.feed?.greeting)
                HomeSearch(query: $search) { navigate(.explore) }
                HomeCategoryTabs(selectedIndex: $categoryIndex)
                if let error = vm.error, vm.feed == nil && vm.properties.isEmpty {
                    ErrorCard(message: error) { vm.load() }
                }
                if let feed = vm.feed {
                    HomeARCard(card: feed.arLaunch) { navigate(.ar) }
                    HomeAICard(card: feed.aiCard) { navigate(.aiChat) }
                    if !feed.preferenceChips.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(feed.preferenceChips) { chip in
                                    HStack(spacing: 6) {
                                        if chip.matched { Image(systemName: "checkmark.circle.fill").foregroundStyle(GeoMeNowTheme.teal500) }
                                        Text(chip.label).font(.system(size: 12, weight: .semibold))
                                    }
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(GeoMeNowTheme.neutral100, in: Capsule())
                                }
                            }
                        }
                    }
                }
                HomeMapSection(properties: vm.properties) { navigate(.property($0.id)) }
                SectionHeader(title: "home_continue_exploring", actionTitle: "home_ar_history") { navigate(.arHistory) }
                ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 12) { ForEach(vm.properties.prefix(3)) { p in HomeContinueCard(property: p) { navigate(.property(p.id)) } } } }
                SectionHeader(title: "home_nearby_properties", actionTitle: "home_view_all") { navigate(.explore) }
                ForEach(vm.properties.prefix(4)) { p in
                    HomeNearbyCard(
                        property: p,
                        onOpen: { navigate(.property(p.id)) },
                        onAR: { navigate(.propertyAR(p.id)) }
                    )
                }
            }.padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .scrollBounceBehavior(.basedOnSize, axes: .vertical)
        .background(Color.white)
        .task { if vm.feed == nil || vm.properties.isEmpty { vm.load() } }
        .refreshable { vm.load() }
    }
}

private struct HomeFigmaHeader: View {
    let greeting: HomeGreeting?
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                if let image = bundledImage(named: "geomenow_logo") { Image(uiImage: image).resizable().scaledToFit().frame(width: 116, height: 50) }
                Spacer()
                HStack(spacing: 6) { Circle().fill(Color.green).frame(width: 7, height: 7); Text("home_gps_active").font(.system(size: 11, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal700) }
                    .padding(.horizontal, 10).padding(.vertical, 7).background(GeoMeNowTheme.teal50, in: Capsule())
            }
            Text(L10n.format("home_greeting", L10n.string(timeOfDayKey), (greeting?.displayName ?? "Alex").uppercased()))
                .font(.system(size: 10, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
            Text("home_title").font(.system(size: 25, weight: .heavy)).foregroundStyle(GeoMeNowTheme.neutral900)
        }
    }

    private var timeOfDayKey: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "home_time_morning" }
        if hour < 17 { return "home_time_afternoon" }
        return "home_time_evening"
    }
}

private struct HomeSearch: View {
    @Binding var query: String; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(GeoMeNowTheme.teal500)
                if query.isEmpty {
                    Text("home_search_placeholder").foregroundStyle(GeoMeNowTheme.neutral500)
                } else {
                    Text(query).foregroundStyle(GeoMeNowTheme.neutral900)
                }
                Spacer()
                Image(systemName: "slider.horizontal.3").foregroundStyle(.white).frame(width: 42, height: 42).background(GeoMeNowTheme.teal500, in: RoundedRectangle(cornerRadius: 11))
            }
            .padding(.leading, 14).padding(.vertical, 5).padding(.trailing, 5)
            .background(.white, in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(GeoMeNowTheme.neutral200))
        }
        .buttonStyle(.plain)
    }
}

private struct HomeARCard: View {
    let card: HomeArLaunchCard; let action: () -> Void
    var body: some View { VStack(alignment: .leading, spacing: 10) { HStack { Text(L10n.format("home_ar_mode_count", card.nearbyCount)).font(.system(size: 9, weight: .bold)); Spacer(); Image(systemName: "location.viewfinder") }.foregroundStyle(.white.opacity(0.9)); Text("home_ar_title").font(.system(size: 22, weight: .heavy)).foregroundStyle(.white); Text("home_ar_body").font(.system(size: 11)).foregroundStyle(.white.opacity(0.85)); Button(action: action) { HStack { Text("home_launch_ar").fontWeight(.bold); Spacer(); Image(systemName: "arrow.right") } }.foregroundStyle(GeoMeNowTheme.teal700).padding(.horizontal, 13).frame(height: 38).background(.white, in: Capsule()) }.padding(16).background(GeoMeNowTheme.teal700, in: RoundedRectangle(cornerRadius: 18)) }
}

private struct HomeCategoryTabs: View {
    @Binding var selectedIndex: Int
    private let keys = ["home_category_buy", "home_category_rent", "home_category_commercial", "home_category_new_projects"]
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(keys.indices, id: \.self) { index in
                    Button { selectedIndex = index } label: {
                        Text(L10n.string(keys[index]))
                            .font(.system(size: 13, weight: selectedIndex == index ? .bold : .medium))
                            .foregroundStyle(selectedIndex == index ? GeoMeNowTheme.teal700 : GeoMeNowTheme.neutral500)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                }
            }
            GeometryReader { proxy in
                Capsule()
                    .fill(GeoMeNowTheme.teal500)
                    .frame(width: proxy.size.width / 4, height: 3)
                    .offset(x: proxy.size.width / 4 * CGFloat(selectedIndex))
            }
            .frame(height: 3)
        }
    }
}

private struct HomeAICard: View {
    let card: HomeAiCard
    let action: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "brain.head.profile").foregroundStyle(.white)
                Text(L10n.string("home_ai_title")).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                Text(L10n.string("home_smart")).font(.caption.bold()).foregroundStyle(.white).padding(5).background(.white.opacity(0.15), in: Capsule())
                Spacer()
                Circle().fill(.green).frame(width: 8, height: 8)
            }
            Text(L10n.string("home_ai_subtitle")).font(.caption).foregroundStyle(.white.opacity(0.85))
            Text(card.headline)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white)
                .padding(12)
                .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))
            Button(action: action) {
                HStack {
                    Image(systemName: "wand.and.stars")
                    Text(L10n.string("home_ai_cta")).font(.system(size: 13, weight: .bold))
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .frame(height: 42)
                .background(Color.purple.opacity(0.85), in: Capsule())
            }
        }
        .padding(15)
        .background(
            LinearGradient(colors: [Color(red: 0.25, green: 0.05, blue: 0.55), Color(red: 0.42, green: 0.10, blue: 0.72)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 18)
        )
    }
}

private struct HomeMapSection: View {
    let properties: [PropertySummary]
    let action: (PropertySummary) -> Void
    @State private var position: MapCameraPosition

    private let center = CLLocationCoordinate2D(latitude: 29.5822, longitude: 31.0892)

    init(properties: [PropertySummary], action: @escaping (PropertySummary) -> Void) {
        self.properties = properties
        self.action = action
        _position = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 29.5822, longitude: 31.0892),
            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
        )))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("home_nearby_properties").font(.system(size: 16, weight: .bold))
                Spacer()
                Label("home_live_map", systemImage: "location.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GeoMeNowTheme.teal700)
            }

            Map(position: $position, interactionModes: [.pan, .zoom, .rotate]) {
                UserAnnotation()
                ForEach(properties.prefix(6)) { property in
                    Annotation(property.title, coordinate: CLLocationCoordinate2D(latitude: property.lat, longitude: property.lng)) {
                        Button { action(property) } label: {
                            VStack(spacing: 2) {
                                Image(systemName: "house.fill")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(GeoMeNowTheme.teal700, in: Circle())
                                Text(priceLabel(property.price))
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(GeoMeNowTheme.neutral900)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(.white, in: Capsule())
                                    .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                            }
                        }
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(alignment: .bottomTrailing) {
                Text("Apple Maps")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
                    .padding(6)
                    .background(.thinMaterial, in: Capsule())
                    .padding(8)
            }
        }
    }
}

private struct HomeContinueCard: View {
    let property: PropertySummary; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 7) {
                ZStack(alignment: .bottomLeading) {
                    PropertyImage(propertyID: property.id).frame(width: 160, height: 92).clipShape(RoundedRectangle(cornerRadius: 12))
                    Text("home_viewed_in_ar").font(.system(size: 8, weight: .bold)).foregroundStyle(.white).padding(.horizontal, 7).padding(.vertical, 5).background(GeoMeNowTheme.teal700, in: Capsule()).padding(6)
                }
                Text(property.title).font(.system(size: 13, weight: .bold)).lineLimit(1)
                Text(priceLabel(property.price)).font(.system(size: 13, weight: .heavy)).foregroundStyle(GeoMeNowTheme.teal700)
                Text(L10n.format("home_bd_ba_sqft", property.beds, property.baths, property.sqft)).font(.system(size: 9)).foregroundStyle(GeoMeNowTheme.neutral500)
            }
            .frame(width: 160, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeNearbyCard: View {
    let property: PropertySummary
    let onOpen: () -> Void
    let onAR: () -> Void
    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 10) {
                PropertyImage(propertyID: property.id).frame(width: 58, height: 58).clipShape(RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 3) {
                    Text(property.title).font(.system(size: 13, weight: .bold)).lineLimit(1)
                    Text("\(String(format: "%.1f", property.distanceM / 1000)) km • \(property.propertyType.rawValue.capitalized)").font(.caption).foregroundStyle(GeoMeNowTheme.neutral500)
                    Text(priceLabel(property.price)).font(.system(size: 13, weight: .heavy)).foregroundStyle(GeoMeNowTheme.teal700)
                }
                Spacer()
                Button(action: onAR) {
                    Text(L10n.string("home_ar")).font(.caption.bold()).foregroundStyle(.white).frame(width: 34, height: 28).background(GeoMeNowTheme.teal500, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(10)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.neutral200))
        }
        .buttonStyle(.plain)
    }
}

