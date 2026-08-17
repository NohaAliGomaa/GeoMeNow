import SwiftUI

struct SavedPropertiesRoute: View {
    let container: AppContainer
    var navigate: (AppScreen) -> Void = { _ in }
    @EnvironmentObject private var session: GeoMeNowSession
    @Environment(\.dismiss) private var dismiss
    @State private var properties: [PropertySummary] = []
    @State private var query = ""
    @State private var isLoading = true

    var filtered: [PropertySummary] {
        SavedPropertyFilter.apply(properties: properties, query: query)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline.weight(.bold))
                        .frame(width: 40, height: 40)
                        .background(Color.white, in: Circle())
                        .overlay(Circle().stroke(GeoMeNowTheme.neutral200))
                }
                Text("saved_title").font(.system(size: 20, weight: .heavy))
                    .frame(maxWidth: .infinity)
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            GeoSearchField(text: $query, placeholder: "saved_search_placeholder")
                .padding(.horizontal, 16)

            Text(L10n.format("profile_saved_properties_count", filtered.count))
                .font(.subheadline)
                .foregroundStyle(GeoMeNowTheme.neutral500)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    if isLoading {
                        ProgressView().frame(maxWidth: .infinity).padding(50)
                    } else if properties.isEmpty {
                        VStack(spacing: 12) {
                            if let image = bundledImage(named: "search_empty_art") {
                                Image(uiImage: image).resizable().scaledToFit().frame(height: 160)
                            }
                            Text(L10n.string("saved_empty_title")).font(.title3.bold())
                            Text(L10n.string("saved_empty_body"))
                                .font(.subheadline).foregroundStyle(GeoMeNowTheme.neutral600).multilineTextAlignment(.center)
                            Button(L10n.string("saved_explore_properties")) { navigate(.explore) }
                                .font(.headline).foregroundStyle(.white)
                                .frame(maxWidth: .infinity).frame(height: 48)
                                .background(GeoMeNowTheme.teal500, in: Capsule())
                            Button(L10n.string("saved_browse_nearby")) { navigate(.ar) }
                                .font(.headline).foregroundStyle(GeoMeNowTheme.teal700)
                                .frame(maxWidth: .infinity).frame(height: 48)
                                .overlay(Capsule().stroke(GeoMeNowTheme.teal500))
                        }.frame(maxWidth: .infinity).padding(24)
                    } else if filtered.isEmpty {
                        Text(L10n.string("search_no_matches")).frame(maxWidth: .infinity).padding(40).foregroundStyle(GeoMeNowTheme.neutral500)
                    } else {
                        ForEach(filtered) { property in
                            SavedPropertyCard(
                                property: property,
                                onOpen: { navigate(.property(property.id)) },
                                onAR: { navigate(.propertyAR(property.id)) },
                                onNavigate: { navigate(.navigation(property.id)) },
                                onToggleSave: {
                                    Task {
                                        _ = try? await container.userRepository.unsaveProperty(property.id)
                                        await refresh()
                                    }
                                }
                            )
                        }
                    }
                    if !properties.isEmpty { exploreMore }
                }
                .padding(16)
            }
        }
        .background(GeoMeNowTheme.neutral100)
        .navigationBarBackButtonHidden(true)
        .task { await refresh() }
    }

    private var exploreMore: some View {
        HStack(spacing: 12) {
            Image(systemName: "camera.viewfinder")
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) {
                Text("saved_explore_more").font(.headline).foregroundStyle(.white)
                Text("saved_explore_more_body").font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            Button("saved_open_ar") { navigate(.propertyAR(properties.first?.id ?? "p_riverside_apartment")) }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(GeoMeNowTheme.teal700)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.white, in: Capsule())
        }
        .padding(16)
        .background(GeoMeNowTheme.teal700, in: RoundedRectangle(cornerRadius: 22))
    }

    private func refresh() async {
        isLoading = true
        if session.isGuest {
            properties = []
        } else {
            properties = (try? await container.userRepository.getSavedProperties()) ?? []
        }
        isLoading = false
    }
}

struct SavedPropertyCard: View {
    let property: PropertySummary
    let onOpen: () -> Void
    let onAR: () -> Void
    let onNavigate: () -> Void
    let onToggleSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                Button(action: onOpen) {
                    PropertyImage(propertyID: property.id)
                        .frame(height: 188)
                        .frame(maxWidth: .infinity)
                        .clipped()
                }
                .buttonStyle(.plain)
                VStack {
                    HStack {
                        badge(L10n.string("search_badge_new"), GeoMeNowTheme.teal500, .white)
                        if property.badges.contains(where: { $0.localizedCaseInsensitiveContains("ar") }) || property.badges.contains("AR Ready") {
                            badge(L10n.string("schedule_badge_ar_ready"), Color.white.opacity(0.92), GeoMeNowTheme.teal700)
                        }
                        Spacer()
                        Button(action: onToggleSave) {
                            Image(systemName: property.isSaved ? "heart.fill" : "heart")
                                .foregroundStyle(property.isSaved ? .red : GeoMeNowTheme.teal700)
                                .frame(width: 36, height: 36)
                                .background(.white, in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    Spacer()
                    HStack {
                        badge(GeoFormatters.miles(fromMeters: property.distanceM) + " " + L10n.string("saved_away"), Color.black.opacity(0.45), .white)
                        Spacer()
                        if let match = property.aiMatchPercent {
                            badge(L10n.format("search_ai_match", match), Color.purple.opacity(0.88), .white)
                        }
                    }
                }
                .padding(12)
            }
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 22))

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    Text(property.title).font(.system(size: 22, weight: .heavy)).lineLimit(1)
                    Spacer()
                    Text(priceLabel(property.price)).font(.system(size: 18, weight: .heavy)).foregroundStyle(GeoMeNowTheme.teal700)
                }
                HStack(spacing: 4) {
                    Image(systemName: "mappin.and.ellipse").foregroundStyle(GeoMeNowTheme.neutral400)
                    Text(property.address).font(.subheadline).foregroundStyle(GeoMeNowTheme.neutral500).lineLimit(1)
                }
                HStack {
                    PropertySpecs(property: property)
                    Spacer()
                    Text(property.propertyType.rawValue.capitalized)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(GeoMeNowTheme.teal700)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(GeoMeNowTheme.teal50, in: Capsule())
                }
                HStack(spacing: 10) {
                    Button(action: onAR) {
                        Label("search_explore_ar", systemImage: "visionpro")
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(GeoMeNowTheme.teal500, in: Capsule())
                    Button(action: onNavigate) {
                        Label("search_navigate", systemImage: "location.north.fill")
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(GeoMeNowTheme.teal700)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(.white, in: Capsule())
                    .overlay(Capsule().stroke(GeoMeNowTheme.teal500.opacity(0.35), lineWidth: 1.5))
                }
            }
            .padding(14)
        }
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(GeoMeNowTheme.neutral200))
        .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
    }

    private func badge(_ text: String, _ background: Color, _ foreground: Color) -> some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 9).padding(.vertical, 5)
            .background(background, in: Capsule())
    }
}
