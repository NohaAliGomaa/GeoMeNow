import SwiftUI
import CoreLocation

#if canImport(ARKit)
import ARKit
#endif

/// AR entry point. Visual placeholder until VPS overlays are wired to anchors.
struct ArDiscoveryRoute: View {
    let container: AppContainer
    let onExit: () -> Void
    let onNavigate: () -> Void
    let onViewDetails: () -> Void
    @StateObject private var location = GeoMeNowLocation()
    @StateObject private var ar = GeoARController()
    @State private var overlays: [ArOverlay] = []

    var body: some View {
        ArPlaceholderScreen(
            location: location,
            overlays: overlays,
            onExit: onExit,
            onNavigate: onNavigate,
            onViewDetails: onViewDetails
        )
        .task {
            location.requestAccess()
            ar.resume()
            overlays = (try? await container.arRepository.getOverlays()) ?? []
        }
        .onDisappear {
            ar.pause()
            location.stop()
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct ArPlaceholderScreen: View {
    @ObservedObject var location: GeoMeNowLocation
    var overlays: [ArOverlay] = []
    let onExit: () -> Void
    let onNavigate: () -> Void
    let onViewDetails: () -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            NavigationArrowView()
                .frame(width: 196, height: 124)
                .offset(y: -36)

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 14)
                    .padding(.top, 8)

                HStack(alignment: .top) {
                    GpsStatusCard(
                        title: L10n.string("ar_placeholder_title"),
                        distance: max(location.accuracy > 0 ? location.accuracy * 4 : 26, 8),
                        accuracy: location.accuracy,
                        heading: location.heading > 0 ? location.heading : 241,
                        speed: location.speed
                    )
                    Spacer()
                    RadarOverlay(overlays: overlays)
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)

                Spacer()

                bottomPanel
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "viewfinder")
                .font(.title3.weight(.bold))
                .foregroundStyle(GeoMeNowTheme.teal500)
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.string("ar_placeholder_title"))
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(L10n.string("ar_placeholder_subtitle"))
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
            }
            Spacer()
            Button(action: onExit) {
                Image(systemName: "chevron.backward")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(GeoMeNowTheme.neutral800)
                    .frame(width: 40, height: 40)
                    .background(.white, in: Circle())
            }
            .accessibilityLabel(Text("schedule_back"))
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
    }

    private var bottomPanel: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.string("nav_turn_straight"))
                        .font(.system(size: 22, weight: .bold))
                    Text(L10n.format("nav_ahead", 26))
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Image(systemName: "arrow.up")
                    .font(.system(size: 28, weight: .bold))
            }
            .foregroundStyle(.white)
            .padding(18)
            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 22))

            HStack {
                arStat(L10n.string("nav_speed"), GeoFormatters.speedLabel(location.speed > 0 ? location.speed : 1.2))
                arStat(L10n.string("ar_distance"), GeoFormatters.distanceMeters(26))
                arStat(L10n.string("nav_eta"), GeoFormatters.etaClock(fromNow: 180))
                arStat(L10n.string("gps_heading"), GeoFormatters.headingDegrees(location.heading > 0 ? location.heading : 241))
            }
            .padding(14)
            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 22))

            HStack(spacing: 10) {
                Button(action: onViewDetails) {
                    Text(L10n.string("ar_details"))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white.opacity(0.18), in: Capsule())
                }
                Button(action: onNavigate) {
                    Text(L10n.string("ar_navigate"))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(GeoMeNowTheme.teal500, in: Capsule())
                }
            }
        }
        .padding(16)
        .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    private func arStat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.65))
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct NavigationArrowView: View {
    var angle: Double = 0
    @State private var pulse = false

    var body: some View {
        ZStack {
            ArrowShape()
                .fill(GeoMeNowTheme.teal300.opacity(0.32))
                .blur(radius: 10)
                .scaleEffect(pulse ? 1.06 : 1.0)
            ArrowShape()
                .fill(
                    LinearGradient(
                        colors: [GeoMeNowTheme.teal300, GeoMeNowTheme.teal500],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(ArrowShape().stroke(.white.opacity(0.88), lineWidth: 2.5))
                .shadow(color: GeoMeNowTheme.teal300.opacity(0.6), radius: 10, y: 4)
                .rotationEffect(.degrees(angle))
        }
        .accessibilityLabel(Text("ar_placeholder_marker"))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.04))
        path.addLine(to: CGPoint(x: w * 0.94, y: h * 0.70))
        path.addLine(to: CGPoint(x: w * 0.68, y: h * 0.61))
        path.addLine(to: CGPoint(x: w * 0.62, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.50, y: h * 0.87))
        path.addLine(to: CGPoint(x: w * 0.38, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.32, y: h * 0.61))
        path.addLine(to: CGPoint(x: w * 0.06, y: h * 0.70))
        path.closeSubpath()
        return path
    }
}

struct GpsStatusCard: View {
    var title: String = "Test"
    var distance: Double = 26
    let accuracy: CLLocationAccuracy
    let heading: CLLocationDirection
    let speed: CLLocationSpeed

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline.weight(.bold))
            labeled("ar_distance", GeoFormatters.distanceMeters(distance))
            labeled("ar_accuracy", GeoFormatters.accuracyLabel(accuracy))
            labeled("gps_heading", GeoFormatters.headingDegrees(heading))
            labeled("nav_speed", GeoFormatters.speedLabel(speed))
        }
        .padding(12)
        .foregroundStyle(.white)
        .background(.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    private func labeled(_ key: String, _ value: String) -> some View {
        HStack(spacing: 6) {
            Text(LocalizedStringKey(key)).font(.caption)
            Text(value).font(.caption.weight(.semibold))
        }
    }
}

struct RadarOverlay: View {
    var overlays: [ArOverlay] = []
    var rangeMeters: Double = 200

    var body: some View {
        ZStack {
            Circle().fill(.black.opacity(0.62))
            Circle().stroke(.white.opacity(0.18), lineWidth: 1).padding(14)
            Circle().stroke(.white.opacity(0.16), lineWidth: 1).padding(28)
            Circle().stroke(.white.opacity(0.14), lineWidth: 1).padding(42)
            RadarFOVCone()
                .fill(Color.yellow.opacity(0.28))
            ForEach(Array(radarPoints.enumerated()), id: \.offset) { _, point in
                Circle()
                    .fill(point.color)
                    .frame(width: 8, height: 8)
                    .offset(x: point.x, y: point.y)
            }
            VStack {
                Spacer()
                Text(L10n.format("ar_radar_range", Int(rangeMeters)))
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.bottom, 8)
            }
        }
        .frame(width: 118, height: 118)
        .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 1))
        .accessibilityLabel(Text("ar_radar"))
    }

    private var radarPoints: [(x: CGFloat, y: CGFloat, color: Color)] {
        if overlays.isEmpty {
            return [(-42, -4, .orange), (8, -36, GeoMeNowTheme.success), (6, 10, .orange)]
        }
        return overlays.prefix(5).enumerated().map { index, overlay in
            let clamped = min(overlay.distanceM / rangeMeters, 1)
            let angle = Double(index) * 0.9
            let radius = 46 * clamped
            return (CGFloat(cos(angle) * radius), CGFloat(sin(angle) * -radius), index.isMultiple(of: 2) ? .orange : GeoMeNowTheme.success)
        }
    }
}

struct RadarFOVCone: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        path.move(to: center)
        path.addArc(center: center, radius: rect.width * 0.42, startAngle: .degrees(-70), endAngle: .degrees(-110), clockwise: true)
        path.closeSubpath()
        return path
    }
}

struct PropertyArRoute: View {
    let container: AppContainer
    let propertyID: String
    let onExit: () -> Void
    let onNavigate: () -> Void
    let onViewDetails: () -> Void
    @StateObject private var location = GeoMeNowLocation()
    @StateObject private var ar = GeoARController()
    @State private var overlays: [ArOverlay] = []

    var body: some View {
        ArPlaceholderScreen(
            location: location,
            overlays: overlays,
            onExit: onExit,
            onNavigate: onNavigate,
            onViewDetails: onViewDetails
        )
        .task {
            location.requestAccess()
            overlays = (try? await container.arRepository.getOverlays()) ?? []
        }
        .onDisappear { location.stop() }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}
