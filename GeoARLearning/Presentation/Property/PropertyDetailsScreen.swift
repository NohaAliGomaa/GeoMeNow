import SwiftUI

struct PropertyDetailsRoute: View {
    let container: AppContainer
    let propertyID: String
    let navigate: (AppScreen) -> Void
    @EnvironmentObject private var session: GeoMeNowSession
    @StateObject private var vm: PropertyDetailsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showGuestScheduleAlert = false

    init(container: AppContainer, propertyID: String, navigate: @escaping (AppScreen) -> Void) {
        self.container = container
        self.propertyID = propertyID
        self.navigate = navigate
        _vm = StateObject(wrappedValue: PropertyDetailsViewModel(repository: container.propertyRepository, userRepository: container.userRepository))
    }

    var body: some View {
        Group {
            if vm.isLoading && vm.property == nil {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let property = vm.property {
                PropertyContent(
                    property: property,
                    onBack: { dismiss() },
                    onSchedule: {
                        if session.canSchedule {
                            navigate(.schedule(property.id))
                        } else {
                            showGuestScheduleAlert = true
                        }
                    },
                    onNavigate: { navigate(.navigation(property.id)) },
                    onAR: { navigate(.propertyAR(property.id)) },
                    onSave: { vm.toggleSaved() },
                    onContact: { navigate(.agentChat("c_lumina")) }
                )
            } else {
                VStack(spacing: 16) {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.backward")
                                .font(.headline.weight(.bold))
                                .frame(width: 40, height: 40)
                                .background(GeoMeNowTheme.neutral100, in: Circle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    ErrorCard(message: vm.error ?? L10n.string("property_details_empty_body")) {
                        vm.load(id: propertyID)
                    }
                    Spacer()
                }
                .padding(.top, 12)
            }
        }
        .alert(L10n.string("guest_schedule_title"), isPresented: $showGuestScheduleAlert) {
            Button(L10n.string("auth_sign_in")) {
                session.signOut()
            }
            Button(L10n.string("ar_dismiss"), role: .cancel) {}
        } message: {
            Text(L10n.string("guest_schedule_body"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .task { if vm.property == nil { vm.load(id: propertyID) } }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct ShareButton: View {
    let property: Property
    @State private var showShareSheet = false
    var body: some View {
        Button { showShareSheet = true } label: {
            Image(systemName: "square.and.arrow.up").foregroundStyle(GeoMeNowTheme.teal700)
        }
        .sheet(isPresented: $showShareSheet) {
            ActivityView(activityItems: ["\(property.title) — \(property.address)", URL(string: "https://geomenow.app/property/\(property.id)") as Any])
        }
    }
}

#if canImport(UIKit)
private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif

struct PropertyContent: View {
    let property: Property
    let onBack: () -> Void
    let onSchedule: () -> Void
    let onNavigate: () -> Void
    let onAR: () -> Void
    let onSave: () -> Void
    let onContact: () -> Void
    @State private var showFullDescription = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    header
                    stats
                    actions
                    aiCard
                    description
                    tour
                    gallery
                    amenities
                    neighborhood
                    nearby
                    Button(action: onSchedule) {
                        Text(L10n.string("property_details_schedule_viewing"))
                            .font(.headline)
                            .foregroundStyle(GeoMeNowTheme.teal700)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.teal500))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            stickyBar
        }
    }

    private var hero: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 250)
            .overlay {
                PropertyImage(propertyID: property.id)
                    .scaledToFill()
            }
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(alignment: .top) {
                HStack {
                    circleButton("chevron.backward", onBack)
                    Spacer()
                    circleButton(property.isSaved ? "heart.fill" : "heart", onSave)
                    ShareButton(property: property)
                        .frame(width: 36, height: 36)
                        .background(.white, in: Circle())
                }
                .padding(12)
            }
            .overlay(alignment: .bottom) {
                HStack {
                    Text(L10n.string("property_details_ar_scan_active"))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(GeoMeNowTheme.teal700.opacity(0.85), in: Capsule())
                    Spacer()
                    circleButton("viewfinder", onAR)
                    circleButton("cube", {})
                }
                .padding(12)
            }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(property.title).font(.system(size: 26, weight: .heavy))
                Spacer()
                Text(priceLabel(property.price)).font(.title3.bold()).foregroundStyle(GeoMeNowTheme.teal700)
            }
            HStack(spacing: 4) {
                Image(systemName: "mappin.and.ellipse").foregroundStyle(GeoMeNowTheme.neutral500)
                Text("\(property.address) • \(String(format: "%.1f", property.distanceM / 1609.34)) mi")
                    .font(.subheadline).foregroundStyle(GeoMeNowTheme.neutral500)
            }
            HStack(spacing: 8) {
                Text(L10n.format("property_details_distance", String(format: "%.1f", property.distanceM / 1609.34)))
                    .font(.caption.bold()).foregroundStyle(GeoMeNowTheme.teal700)
                    .padding(.horizontal, 8).padding(.vertical, 5).background(GeoMeNowTheme.teal50, in: Capsule())
                if property.verified {
                    Text(L10n.string("property_details_verified"))
                        .font(.caption.bold()).foregroundStyle(.green)
                        .padding(.horizontal, 8).padding(.vertical, 5).background(Color.green.opacity(0.12), in: Capsule())
                }
            }
        }
    }

    private var stats: some View {
        HStack {
            spec("bed.double.fill", L10n.format("property_details_beds", property.beds))
            spec("shower.fill", L10n.format("property_details_baths", property.baths))
            spec("ruler", L10n.format("property_details_sqft", property.sqft))
            spec("building.2.fill", L10n.format("property_details_floor", property.floor ?? 14))
        }
        .padding(12)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.neutral200))
    }

    private var actions: some View {
        HStack(spacing: 10) {
            outline(L10n.string("property_details_navigate"), "location.north.line", onNavigate)
            outline(L10n.string("property_details_contact_agent"), "bubble.left.and.bubble.right", onContact)
        }
    }

    private var aiCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "brain.head.profile").foregroundStyle(.white)
                    .frame(width: 32, height: 32).background(GeoMeNowTheme.aiPurple, in: Circle())
                Text(L10n.string("property_details_ai_deep_dive")).font(.headline).foregroundStyle(GeoMeNowTheme.aiPurple)
                Spacer()
                Text(L10n.format("property_details_ai_match", property.ai?.matchPercent ?? 93))
                    .font(.caption.bold()).foregroundStyle(GeoMeNowTheme.aiPurple)
                    .padding(6).overlay(Capsule().stroke(GeoMeNowTheme.aiPurple.opacity(0.4)))
            }
            Text(property.ai?.deepDive ?? property.ai?.summary ?? L10n.string("ar_sheet_ai_fit"))
                .font(.subheadline).foregroundStyle(GeoMeNowTheme.aiPurple.opacity(0.85))
            HStack(spacing: 8) {
                ForEach(property.ai?.metrics.prefix(2) ?? [], id: \.key) { metric in
                    Text(metric.label)
                        .font(.caption)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(14)
        .background(Color(red: 0.95, green: 0.92, blue: 1), in: RoundedRectangle(cornerRadius: 16))
    }

    private var description: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.string("property_details_description")).font(.title3.bold())
            Text(property.description).foregroundStyle(GeoMeNowTheme.neutral700).lineLimit(showFullDescription ? nil : 3)
            Button(L10n.string("property_details_read_full_description")) { showFullDescription.toggle() }
                .font(.subheadline.weight(.bold)).foregroundStyle(GeoMeNowTheme.teal700)
        }
    }

    private var tour: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.string("property_details_3d_tour")).font(.title3.bold())
            ZStack {
                PropertyImage(propertyID: property.id).frame(height: 140).clipShape(RoundedRectangle(cornerRadius: 16))
                Label(L10n.string("property_details_enter_3d_tour"), systemImage: "gamecontroller.fill")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(.white, in: Capsule())
            }
        }
    }

    private var gallery: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.string("property_details_gallery")).font(.title3.bold())
                Spacer()
                Text(L10n.string("property_details_see_all")).foregroundStyle(GeoMeNowTheme.teal700).font(.subheadline.weight(.bold))
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["p_riverside_apartment", "p_modern_townhouse", "p_garden_loft"], id: \.self) {
                        PropertyImage(propertyID: $0).frame(width: 110, height: 78).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }

    private var amenities: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.string("property_details_building_amenities")).font(.title3.bold())
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach((property.buildingAmenities.isEmpty ? ["fitness_center", "rooftop_pool", "concierge_24_7", "pet_spa", "valet_parking", "lounge_deck"] : property.buildingAmenities), id: \.self) { amenity in
                    HStack {
                        Image(systemName: "circle.fill").font(.system(size: 8)).foregroundStyle(GeoMeNowTheme.teal500)
                        Text(amenity.replacingOccurrences(of: "_", with: " ").capitalized).font(.caption)
                        Spacer()
                    }
                    .padding(10)
                    .background(GeoMeNowTheme.teal50, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var neighborhood: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.string("property_details_neighborhood")).font(.title3.bold())
                Spacer()
                Text(L10n.string("property_details_view_map")).foregroundStyle(GeoMeNowTheme.teal700).font(.subheadline.weight(.bold))
            }
            RoundedRectangle(cornerRadius: 16).fill(GeoMeNowTheme.teal50).frame(height: 120)
                .overlay(Image(systemName: "map.fill").foregroundStyle(GeoMeNowTheme.teal500))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                poi("property_details_poi_dining", "property_details_poi_dining_meta")
                poi("property_details_poi_transit", "property_details_poi_transit_meta")
                poi("property_details_poi_groceries", "property_details_poi_groceries_meta")
                poi("property_details_poi_parks", "property_details_poi_parks_meta")
            }
        }
    }

    private var nearby: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.string("property_details_more_ar_nearby")).font(.title3.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(["p_modern_townhouse", "p_garden_loft"], id: \.self) { id in
                        VStack(alignment: .leading, spacing: 6) {
                            ZStack(alignment: .topTrailing) {
                                PropertyImage(propertyID: id).frame(width: 148, height: 92).clipShape(RoundedRectangle(cornerRadius: 12))
                                Text(L10n.string("home_ar")).font(.caption2.bold()).foregroundStyle(.white)
                                    .padding(5).background(GeoMeNowTheme.teal500, in: Capsule()).padding(6)
                            }
                            Text(id == "p_garden_loft" ? "Garden Loft" : "Harbor Suites").font(.caption.bold())
                        }
                    }
                }
            }
        }
    }

    private var stickyBar: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading) {
                    Text(L10n.string("property_details_rent_price")).font(.caption).foregroundStyle(GeoMeNowTheme.neutral500)
                    Text(priceLabel(property.price)).font(.title3.bold())
                }
                Spacer()
                if let delta = property.priceVsAvgPercent {
                    Text(L10n.format("property_details_below_average", String(format: "%.1f", abs(delta))))
                        .font(.caption.bold()).foregroundStyle(.green)
                        .padding(6).background(Color.green.opacity(0.12), in: Capsule())
                }
            }
            HStack(spacing: 8) {
                Button(action: onAR) {
                    Label(L10n.string("property_details_back_to_ar"), systemImage: "chevron.left")
                        .font(.headline).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .background(GeoMeNowTheme.teal500, in: RoundedRectangle(cornerRadius: 14))
                }
                Button(action: onNavigate) {
                    Image(systemName: "line.3.horizontal.decrease")
                        .frame(width: 48, height: 48)
                        .background(GeoMeNowTheme.teal50, in: Circle())
                }
                Button(action: onContact) {
                    Image(systemName: "bubble.left.fill")
                        .frame(width: 48, height: 48)
                        .background(GeoMeNowTheme.teal50, in: Circle())
                }
            }
        }
        .padding(16)
        .background(.white)
        .shadow(color: .black.opacity(0.08), radius: 10, y: -2)
    }

    private func spec(_ icon: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(GeoMeNowTheme.teal500)
            Text(label).font(.caption.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
    }

    private func outline(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(GeoMeNowTheme.teal700)
                .frame(maxWidth: .infinity).frame(height: 46)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.neutral200))
        }
    }

    private func poi(_ title: String, _ meta: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(L10n.string(title)).font(.caption.bold())
            Text(L10n.string(meta)).font(.caption2).foregroundStyle(GeoMeNowTheme.neutral500)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GeoMeNowTheme.neutral100, in: RoundedRectangle(cornerRadius: 12))
    }

    private func circleButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).foregroundStyle(GeoMeNowTheme.teal700)
                .frame(width: 36, height: 36).background(.white, in: Circle())
        }
    }
}
