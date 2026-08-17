import SwiftUI
import MapKit

struct PropertyNavigationRoute: View {
    let container: AppContainer
    let propertyID: String
    let onExit: () -> Void
    @State private var route: NavigationRoute?
    @State private var property: Property?
    @State private var cameraPosition: MapCameraPosition = .region(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 29.58, longitude: 31.09), span: MKCoordinateSpan(latitudeDelta: 0.006, longitudeDelta: 0.006)))
    @State private var mode = 0
    @State private var started = false
    private let userCoordinate = CLLocationCoordinate2D(latitude: 29.58, longitude: 31.09)

    var body: some View {
        ZStack(alignment: .top) {
            mapLayer
            VStack(spacing: 0) {
                destinationBar
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                Spacer()
                navigationPanel
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
            }
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    CompassWidget()
                        .padding(.trailing, 16)
                        .padding(.bottom, 210)
                }
            }
        }
        .task {
            route = try? await container.directionsRepository.getDirections()
            property = try? await container.propertyRepository.getProperty(id: propertyID)
            if let property {
                let destination = CLLocationCoordinate2D(latitude: property.lat, longitude: property.lng)
                cameraPosition = .region(MKCoordinateRegion(
                    center: MapRouteBuilder.midpoint(userCoordinate, destination),
                    span: MKCoordinateSpan(latitudeDelta: 0.008, longitudeDelta: 0.008)
                ))
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    private var mapLayer: some View {
        Map(position: $cameraPosition) {
            Annotation(L10n.string("home_you"), coordinate: userCoordinate) {
                ZStack {
                    Circle().fill(GeoMeNowTheme.teal500.opacity(0.22)).frame(width: 54, height: 54)
                    Circle().fill(GeoMeNowTheme.teal500).frame(width: 16, height: 16)
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(.red)
                        .font(.title2)
                        .offset(y: -18)
                }
            }
            if let property {
                let destination = CLLocationCoordinate2D(latitude: property.lat, longitude: property.lng)
                Annotation(property.title, coordinate: destination) {
                    Image(systemName: "building.2.fill")
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(GeoMeNowTheme.teal700, in: Circle())
                }
                MapPolyline(coordinates: MapRouteBuilder.coordinates(from: userCoordinate, to: destination))
                    .stroke(GeoMeNowTheme.teal500, lineWidth: 6)
            }
        }
        .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .all))
        .ignoresSafeArea()
    }

    private var destinationBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "scope")
                .font(.title3.weight(.bold))
                .foregroundStyle(GeoMeNowTheme.teal500)
            VStack(alignment: .leading, spacing: 2) {
                Text(property?.title ?? L10n.string("map_property"))
                    .font(.headline)
                    .foregroundStyle(.black)
                Text(property?.address ?? "")
                    .font(.caption)
                    .foregroundStyle(GeoMeNowTheme.neutral500)
                    .lineLimit(1)
            }
            Spacer()
            Button(action: onExit) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(GeoMeNowTheme.neutral800)
            }
            .accessibilityLabel(Text("schedule_back"))
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
    }

    private var navigationPanel: some View {
        VStack(spacing: 12) {
            if started {
                instructionCard
                statsCard
                Button(action: onExit) {
                    Text(L10n.string("map_end_navigation"))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 54)
                        .background(.black, in: Capsule())
                }
            } else {
                HStack(spacing: 10) {
                    PropertyImage(propertyID: propertyID).frame(width: 58, height: 58).clipShape(RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(property?.title ?? L10n.string("map_property")).font(.headline)
                        Text(property?.address ?? "").font(.caption).foregroundStyle(GeoMeNowTheme.neutral500).lineLimit(1)
                        if let property { Text(priceLabel(property.price)).font(.subheadline.bold()).foregroundStyle(GeoMeNowTheme.teal700) }
                    }
                    Spacer()
                }
                HStack {
                    navStat(L10n.string("map_remaining"), GeoFormatters.distanceMeters(route?.distanceM ?? 480))
                    navStat(L10n.string("map_mode_walk"), "\(GeoFormatters.walkMinutes(durationS: route?.durationS ?? 360)) min")
                    navStat(L10n.string("nav_eta"), GeoFormatters.etaClock(fromNow: route?.durationS ?? 360))
                }
                HStack(spacing: 8) {
                    ForEach([(0, "map_mode_walk"), (1, "map_mode_drive"), (2, "map_mode_transit")], id: \.0) { item in
                        Button(L10n.string(item.1)) { mode = item.0 }
                            .font(.caption.bold())
                            .foregroundStyle(mode == item.0 ? GeoMeNowTheme.teal700 : GeoMeNowTheme.neutral600)
                            .frame(maxWidth: .infinity).frame(height: 40)
                            .background(mode == item.0 ? GeoMeNowTheme.teal50 : GeoMeNowTheme.neutral100, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.string("map_ar_nearby_title")).font(.headline).foregroundStyle(GeoMeNowTheme.aiPurple)
                    Text(L10n.string("map_ar_nearby_body")).font(.caption).foregroundStyle(GeoMeNowTheme.aiPurple.opacity(0.85))
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 0.95, green: 0.92, blue: 1), in: RoundedRectangle(cornerRadius: 14))
                Button { started = true } label: {
                    Text(L10n.string("map_start_navigation"))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 54)
                        .background(GeoMeNowTheme.teal500, in: Capsule())
                }
            }
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
    }

    private func navStat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased()).font(.system(size: 10, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
            Text(value).font(.system(size: 15, weight: .heavy))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var instructionCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(instructionKey))
                    .font(.system(size: 22, weight: .bold))
                Text(L10n.format("nav_ahead", Int(route?.steps.first?.distanceM ?? route?.distanceM ?? 318)))
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            Image(systemName: instructionIcon)
                .font(.system(size: 28, weight: .bold))
        }
        .foregroundStyle(.white)
        .padding(18)
        .background(Color.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 22))
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let property {
                Text(property.title).font(.headline)
                Text(property.address).font(.caption).foregroundStyle(.white.opacity(0.7))
            }
            HStack {
                stat(L10n.string("nav_speed"), GeoFormatters.speedLabel(1.3))
                stat(L10n.string("nav_walk"), "\(GeoFormatters.walkMinutes(durationS: route?.durationS ?? 60)) min")
                stat(L10n.string("nav_eta"), GeoFormatters.etaClock(fromNow: route?.durationS ?? 60))
                stat(L10n.string("nav_distance"), GeoFormatters.distanceMeters(route?.distanceM ?? 318))
            }
        }
        .foregroundStyle(.white)
        .padding(16)
        .background(Color.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 22))
    }

    private func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased()).font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.65))
            Text(value).font(.system(size: 16, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var instructionKey: String {
        switch route?.steps.first?.maneuver.lowercased() {
        case "left": return "nav_turn_left"
        case "right": return "nav_turn_right"
        case "uturn", "turn_around": return "nav_turn_around"
        default: return route?.steps.first?.instruction.isEmpty == false ? route!.steps.first!.instruction : "nav_turn_right"
        }
    }

    private var instructionIcon: String {
        switch instructionKey {
        case "nav_turn_left": return "arrow.turn.up.left"
        case "nav_turn_around": return "arrow.uturn.down"
        default: return "arrow.turn.up.right"
        }
    }
}

struct CompassWidget: View {
    var body: some View {
        ZStack {
            Circle().fill(.white.opacity(0.92))
            ForEach(["N", "E", "S", "W"], id: \.self) { label in
                Text(label)
                    .font(.system(size: 8, weight: .bold))
                    .offset(y: label == "N" ? -26 : label == "S" ? 26 : 0)
                    .offset(x: label == "E" ? 26 : label == "W" ? -26 : 0)
            }
            Capsule().fill(.red).frame(width: 3, height: 16).offset(y: -8)
            Capsule().fill(GeoMeNowTheme.teal500).frame(width: 3, height: 16).offset(y: 8)
            Image(systemName: "cart.fill").font(.caption2).foregroundStyle(GeoMeNowTheme.teal700)
        }
        .frame(width: 72, height: 72)
        .shadow(color: .black.opacity(0.16), radius: 8, y: 3)
        .accessibilityLabel(Text("map_compass"))
    }
}
