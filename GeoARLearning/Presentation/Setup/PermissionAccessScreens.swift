import SwiftUI
import AVFoundation
import CoreLocation

#if canImport(UIKit)
import UIKit
#endif

struct PermissionSetupRoute: View {
    let container: AppContainer
    let onComplete: (() -> Void)?
    var onLaunchAr: (() -> Void)? = nil
    @State private var step = 0

    init(container: AppContainer, onComplete: (() -> Void)? = nil, onLaunchAr: (() -> Void)? = nil) {
        self.container = container
        self.onComplete = onComplete
        self.onLaunchAr = onLaunchAr
    }

    var body: some View {
        Group {
            switch step {
            case 0:
                CameraAccessRoute(onNext: { step = 1 }, onBack: nil)
            case 1:
                LocationAccessRoute(onNext: { step = 2 }, onBack: { step = 0 })
            case 2:
                VPSAccessRoute(onFinish: { step = 3 }, onBack: { step = 1 })
            default:
                PermissionReadyRoute(
                    onLaunchAr: { onLaunchAr?() ?? onComplete?() },
                    onGoHome: { onComplete?() }
                )
            }
        }
        .background(Color.white)
    }
}

struct CameraAccessRoute: View {
    let onNext: () -> Void
    let onBack: (() -> Void)?
    @State private var status = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        PermissionFigmaPage(
            step: 1,
            labelKey: "perm_camera_label",
            art: "setup_art_camera",
            badgeKey: "perm_camera_badge",
            titleKey: "perm_camera_title",
            bodyKey: "perm_camera_body",
            unlockTitle: "setup_what_you_unlock",
            unlock: [("square.stack.3d.up.fill", "perm_camera_unlock_1"), ("tag.fill", "perm_camera_unlock_2")],
            howTitle: "setup_how_camera",
            how: [("eye.fill", "perm_camera_how_1_title", "perm_camera_how_1_body"), ("video.slash.fill", "perm_camera_how_2_title", "perm_camera_how_2_body")],
            privacyKey: "perm_camera_privacy",
            primaryKey: status == .authorized ? "setup_continue" : "perm_allow_camera",
            primaryIcon: status == .authorized ? "arrow.right" : "camera.fill",
            onPrimary: request
        )
    }

    private func request() {
        if status == .authorized { onNext(); return }
        Task {
            _ = await AVCaptureDevice.requestAccess(for: .video)
            await MainActor.run {
                status = AVCaptureDevice.authorizationStatus(for: .video)
                if status == .authorized { onNext() }
            }
        }
    }
}

struct GPSAccessRoute: View {
    let onNext: () -> Void
    let onBack: (() -> Void)?
    var body: some View {
        LocationAccessRoute(onNext: onNext, onBack: onBack)
    }
}

struct LocationAccessRoute: View {
    let onNext: () -> Void
    let onBack: (() -> Void)?
    @StateObject private var location = GeoMeNowLocation()
    @State private var authorization = CLLocationManager.authorizationStatus()
    private let manager = CLLocationManager()

    var body: some View {
        PermissionFigmaPage(
            step: 2,
            labelKey: "perm_location_label",
            art: "setup_art_gps",
            badgeKey: "perm_location_badge",
            titleKey: "perm_location_title",
            bodyKey: "perm_location_body",
            unlockTitle: "setup_what_you_unlock",
            unlock: [("house.fill", "perm_location_unlock_1"), ("location.north.line.fill", "perm_location_unlock_2")],
            howTitle: "setup_how_location",
            how: [("mappin.circle.fill", "perm_location_how_1_title", "perm_location_how_1_body"), ("camera.viewfinder", "perm_location_how_2_title", "perm_location_how_2_body")],
            privacyKey: "perm_location_privacy",
            primaryKey: isGranted ? "setup_continue" : "perm_allow_location",
            primaryIcon: isGranted ? "arrow.right" : "location.fill",
            onPrimary: request
        )
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            authorization = CLLocationManager.authorizationStatus()
        }
    }

    private var isGranted: Bool {
        authorization == .authorizedAlways || authorization == .authorizedWhenInUse
    }

    private func request() {
        if isGranted {
            location.requestAccess()
            onNext()
            return
        }
        if !CLLocationManager.locationServicesEnabled() {
            openSettings()
            return
        }
        manager.requestWhenInUseAuthorization()
        location.requestAccess()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            authorization = CLLocationManager.authorizationStatus()
            if isGranted { onNext() }
        }
    }
}

struct VPSAccessRoute: View {
    let onFinish: () -> Void
    let onBack: (() -> Void)?

    var body: some View {
        PermissionFigmaPage(
            step: 3,
            labelKey: "perm_vps_label",
            art: "setup_art_vps",
            badgeKey: "perm_vps_badge",
            titleKey: "perm_vps_title",
            bodyKey: "perm_vps_body",
            unlockTitle: "setup_what_you_unlock",
            unlock: [("square.stack.3d.up.fill", "perm_vps_unlock_1"), ("building.2.crop.circle", "perm_vps_unlock_2")],
            howTitle: "setup_how_vps",
            numberedHow: [
                ("perm_vps_how_1_title", "perm_vps_how_1_body"),
                ("perm_vps_how_2_title", "perm_vps_how_2_body"),
                ("perm_vps_how_3_title", "perm_vps_how_3_body")
            ],
            privacyTitleKey: "perm_vps_privacy_title",
            privacyKey: "perm_vps_privacy_body",
            primaryKey: "perm_next",
            primaryIcon: "arrow.right",
            onPrimary: onFinish
        )
    }
}

struct PermissionReadyRoute: View {
    let onLaunchAr: () -> Void
    let onGoHome: () -> Void

    var body: some View {
        PermissionFigmaPage(
            step: 4,
            labelKey: "perm_ready_label",
            art: "setup_art_success",
            badgeKey: "perm_ready_badge",
            titleKey: "perm_ready_title",
            bodyKey: "perm_ready_body",
            checklist: [
                ("camera.fill", "perm_check_camera", "perm_check_camera_sub"),
                ("location.fill", "perm_check_gps", "perm_check_gps_sub"),
                ("safari.fill", "perm_check_vps", "perm_check_vps_sub"),
                ("eyeglasses", "perm_check_ar", "perm_check_ar_sub"),
                ("figure.walk", "perm_check_street", "perm_check_street_sub")
            ],
            privacyKey: "perm_ready_privacy",
            primaryKey: "perm_launch_ar",
            primaryIcon: "eyeglasses",
            secondaryKey: "perm_go_home",
            secondaryIcon: "house.fill",
            footerKey: "perm_manage_settings",
            onPrimary: onLaunchAr,
            onSecondary: onGoHome
        )
    }
}

private struct PermissionFigmaPage: View {
    @EnvironmentObject private var session: GeoMeNowSession
    let step: Int
    let labelKey: String
    let art: String
    let badgeKey: String
    let titleKey: String
    let bodyKey: String
    var unlockTitle: String? = nil
    var unlock: [(String, String)] = []
    var howTitle: String? = nil
    var how: [(String, String, String)] = []
    var numberedHow: [(String, String)] = []
    var checklist: [(String, String, String)] = []
    var privacyTitleKey: String? = nil
    var privacyKey: String? = nil
    let primaryKey: String
    let primaryIcon: String
    var secondaryKey: String? = nil
    var secondaryIcon: String? = nil
    var footerKey: String? = nil
    let onPrimary: () -> Void
    var onSecondary: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if let logo = bundledImage(named: "geomenow_logo") {
                    Image(uiImage: logo).resizable().scaledToFit().frame(height: 44)
                }
                Spacer()
                Text(L10n.format("perm_step_badge", step))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(GeoMeNowTheme.teal700)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(GeoMeNowTheme.teal50, in: Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(L10n.format("perm_step_of", step)).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral600)
                        Spacer()
                        Text(L10n.string(labelKey)).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.teal500)
                    }
                    HStack(spacing: 6) {
                        ForEach(1...4, id: \.self) { index in
                            Capsule().fill(index <= step ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral200).frame(height: 5)
                        }
                    }
                    Group {
                        if let image = bundledImage(named: art) {
                            Image(uiImage: image).resizable().scaledToFill()
                        } else {
                            RoundedRectangle(cornerRadius: 20).fill(GeoMeNowTheme.teal50)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 188)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    Text(L10n.string(badgeKey))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(GeoMeNowTheme.teal700)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(GeoMeNowTheme.teal50, in: Capsule())

                    Text(L10n.string(titleKey)).font(.system(size: 24, weight: .heavy)).foregroundStyle(GeoMeNowTheme.teal900)
                    Text(L10n.string(bodyKey)).font(.system(size: 14)).foregroundStyle(GeoMeNowTheme.neutral600)

                    if let unlockTitle {
                        Text(L10n.string(unlockTitle)).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral600)
                        HStack(spacing: 10) {
                            ForEach(unlock, id: \.1) { item in
                                VStack(alignment: .leading, spacing: 8) {
                                    Image(systemName: item.0).foregroundStyle(GeoMeNowTheme.teal500)
                                        .frame(width: 32, height: 32).background(GeoMeNowTheme.teal50, in: Circle())
                                    Text(L10n.string(item.1)).font(.system(size: 13, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.neutral200))
                            }
                        }
                    }

                    if let howTitle {
                        Text(L10n.string(howTitle)).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral600)
                        if !how.isEmpty {
                            ForEach(Array(how.enumerated()), id: \.offset) { index, item in
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: item.0).foregroundStyle(GeoMeNowTheme.teal500)
                                        .frame(width: 32, height: 32).background(GeoMeNowTheme.teal50, in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(L10n.string(item.1)).font(.system(size: 14, weight: .bold))
                                        Text(L10n.string(item.2)).font(.system(size: 13)).foregroundStyle(GeoMeNowTheme.neutral600)
                                    }
                                }
                                if index != how.count - 1 { Divider() }
                            }
                        }
                        if !numberedHow.isEmpty {
                            ForEach(Array(numberedHow.enumerated()), id: \.offset) { index, item in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(index + 1)").font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                                        .frame(width: 24, height: 24).background(GeoMeNowTheme.teal500, in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(L10n.string(item.0)).font(.system(size: 14, weight: .bold))
                                        Text(L10n.string(item.1)).font(.system(size: 13)).foregroundStyle(GeoMeNowTheme.neutral600)
                                    }
                                }
                                if index != numberedHow.count - 1 { Divider() }
                            }
                        }
                    }

                    if !checklist.isEmpty {
                        Text(L10n.string("perm_checklist")).font(.system(size: 12, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral600)
                        VStack(spacing: 0) {
                            ForEach(Array(checklist.enumerated()), id: \.offset) { index, item in
                                HStack {
                                    Image(systemName: item.0).foregroundStyle(GeoMeNowTheme.teal500)
                                        .frame(width: 32, height: 32).background(GeoMeNowTheme.teal50, in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(L10n.string(item.1)).font(.system(size: 14, weight: .semibold))
                                        Text(L10n.string(item.2)).font(.system(size: 12)).foregroundStyle(GeoMeNowTheme.neutral500)
                                    }
                                    Spacer()
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(GeoMeNowTheme.teal500)
                                }
                                .padding(.vertical, 8)
                                if index != checklist.count - 1 { Divider() }
                            }
                        }
                        .padding(12)
                        .background(GeoMeNowTheme.neutral100, in: RoundedRectangle(cornerRadius: 16))
                    }

                    if let privacyKey {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.shield.fill").foregroundStyle(GeoMeNowTheme.teal700)
                            VStack(alignment: .leading, spacing: 2) {
                                if let privacyTitleKey {
                                    Text(L10n.string(privacyTitleKey)).font(.system(size: 13, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal900)
                                }
                                Text(L10n.string(privacyKey)).font(.system(size: 13)).foregroundStyle(GeoMeNowTheme.teal900)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(GeoMeNowTheme.teal50, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(16)
            }

            VStack(spacing: 8) {
                Button(action: onPrimary) {
                    HStack {
                        Image(systemName: primaryIcon)
                        Text(L10n.string(primaryKey)).font(.headline.bold())
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .frame(height: 52)
                    .background(GeoMeNowTheme.teal500, in: Capsule())
                }
                if let secondaryKey, let onSecondary {
                    Button(action: onSecondary) {
                        HStack {
                            if let secondaryIcon { Image(systemName: secondaryIcon) }
                            Text(L10n.string(secondaryKey)).font(.headline.bold())
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .foregroundStyle(GeoMeNowTheme.teal500)
                        .padding(.horizontal, 18)
                        .frame(height: 52)
                        .background(Color.white, in: Capsule())
                        .overlay(Capsule().stroke(GeoMeNowTheme.teal500))
                    }
                }
                if let footerKey {
                    Text(L10n.string(footerKey)).font(.system(size: 11)).foregroundStyle(GeoMeNowTheme.neutral500)
                }
            }
            .padding(16)
        }
        .background(Color.white)
        .id(session.locale.identifier)
    }
}

private func openSettings() {
    #if canImport(UIKit)
    UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
    #endif
}
