import SwiftUI
import AVFoundation
import CoreLocation
import Combine
import Foundation
#if canImport(UIKit)
import UIKit
#endif

struct ProfileRoute: View {
    @EnvironmentObject private var session: GeoMeNowSession
    let container: AppContainer
    let navigate: (AppScreen) -> Void
    @StateObject private var vm: ProfileViewModel
    @State private var savedCount = 0
    init(container: AppContainer, navigate: @escaping (AppScreen) -> Void) {
        self.container = container; self.navigate = navigate
        _vm = StateObject(wrappedValue: ProfileViewModel(repository: container.userRepository))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                profileHeader
                VStack(alignment: .leading, spacing: 22) {
                    sectionTitle("profile_preferences_title", subtitle: "profile_preferences_subtitle", action: "profile_edit") {
                        navigate(.preferences)
                    }
                    PreferenceSummaryCard(preferences: vm.preferences) { navigate(.preferences) }

                    sectionTitle("profile_quick_access_title")
                    ProfileGroupedCard {
                        ProfileFigmaRow(icon: "heart", title: "profile_saved_properties", subtitle: L10n.format("profile_saved_properties_count", session.isGuest ? 0 : savedCount), trailing: "\(session.isGuest ? 0 : savedCount)") { navigate(.saved) }
                        Divider().padding(.leading, 58)
                        ProfileFigmaRow(icon: "camera.fill", title: "profile_ar_history", subtitle: L10n.format("profile_ar_history_count", 8), trailing: "8") { navigate(.arHistory) }
                    }

                    sectionTitle("profile_permissions_title")
                    ProfileGroupedCard {
                        PermissionRow(icon: "camera.fill", title: "profile_camera_access", subtitle: "profile_camera_access_subtitle", status: cameraStatus) { navigate(.cameraAccess) }
                        Divider().padding(.leading, 58)
                        PermissionRow(icon: "mappin.and.ellipse", title: "profile_location_access", subtitle: "profile_location_access_subtitle", status: locationStatus) { navigate(.locationAccess) }
                    }

                    sectionTitle("profile_settings_title")
                    ProfileGroupedCard {
                        Menu {
                            Button("profile_language_english") { session.setLanguage("en") }
                            Button("profile_language_arabic") { session.setLanguage("ar") }
                        } label: {
                            ProfileFigmaRow(icon: "globe", title: "profile_language", subtitle: session.locale.identifier.hasPrefix("ar") ? "profile_language_arabic" : "profile_language_english", trailing: nil) {}
                        }
                        Divider().padding(.leading, 58)
                        ProfileFigmaRow(icon: "lock.shield", title: "profile_privacy", subtitle: "profile_privacy_subtitle", trailing: nil) {}
                    }

                    sectionTitle("profile_support_title")
                    ProfileGroupedCard {
                        ProfileFigmaRow(icon: "questionmark.circle.fill", title: "profile_help", subtitle: "profile_help_subtitle", trailing: nil) {}
                        Divider().padding(.leading, 58)
                        ProfileFigmaRow(icon: "headphones", title: "profile_contact", subtitle: "profile_contact_subtitle", trailing: nil) {}
                    }

                    Button {
                        session.signOut()
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: session.isGuest ? "person.crop.circle.badge.checkmark" : "rectangle.portrait.and.arrow.right")
                            VStack(alignment: .leading, spacing: 3) {
                                Text(LocalizedStringKey(session.isGuest ? "auth_sign_in" : "profile_logout")).font(.system(size: 16, weight: .semibold))
                                Text(LocalizedStringKey(session.isGuest ? "profile_sign_in_cta" : "profile_logout_subtitle")).font(.system(size: 13)).foregroundStyle(GeoMeNowTheme.neutral500)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(GeoMeNowTheme.neutral400)
                        }
                        .foregroundStyle(session.isGuest ? GeoMeNowTheme.teal700 : GeoMeNowTheme.error)
                        .padding(16)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(GeoMeNowTheme.neutral200))
                    }

                    Text("profile_version_footer")
                        .font(.system(size: 12))
                        .foregroundStyle(GeoMeNowTheme.neutral500)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 12)
                }
                .padding(.horizontal, 16)
                .padding(.top, 22)
            }
        }
        .background(Color.white)
        .task {
            await vm.load()
            savedCount = session.isGuest ? 0 : ((try? await container.userRepository.getSavedProperties().count) ?? 0)
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 0) {
            HStack {
                if let image = bundledImage(named: "geomenow_logo") {
                    Image(uiImage: image).resizable().scaledToFit().frame(width: 124, height: 54)
                }
                Spacer()
                HStack(spacing: 8) {
                    Circle().fill(GeoMeNowTheme.teal500).frame(width: 12, height: 12)
                    Text("profile_gps_active").font(.system(size: 13, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal700)
                }
                .padding(.horizontal, 12).padding(.vertical, 9)
                .background(GeoMeNowTheme.teal50, in: Capsule())
            }
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 10)

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(session.isGuest ? L10n.string("profile_guest_name") : (vm.user?.fullName ?? session.currentUser?.fullName ?? L10n.string("profile_guest_name")))
                            .font(.system(size: 26, weight: .heavy)).foregroundStyle(.white)
                        Text(session.isGuest ? L10n.string("profile_guest_subtitle") : (vm.user?.email ?? session.currentUser?.email ?? ""))
                            .font(.system(size: 14)).foregroundStyle(.white.opacity(0.86))
                    }
                    Spacer()
                    ZStack(alignment: .bottomTrailing) {
                        Circle().fill(.white).frame(width: 82, height: 82)
                            .overlay(Circle().fill(GeoMeNowTheme.teal50).padding(4).overlay(Image(systemName: "person.fill").font(.system(size: 34)).foregroundStyle(GeoMeNowTheme.teal700)))
                        if !session.isGuest {
                            Image(systemName: "pencil")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 26, height: 26)
                                .background(GeoMeNowTheme.teal700, in: Circle())
                        }
                    }
                }
                HStack(spacing: 10) {
                    if session.isGuest {
                        GeoStatusChip(text: "profile_guest_badge", tone: .white, foreground: GeoMeNowTheme.teal700)
                    } else {
                        GeoStatusChip(text: "profile_premium_member", tone: .white, foreground: GeoMeNowTheme.teal700)
                        GeoStatusChip(text: L10n.format("profile_member_since", "2025"), tone: .white, foreground: GeoMeNowTheme.teal700)
                    }
                }
                if session.isGuest {
                    Button(L10n.string("auth_sign_in")) { session.signOut() }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(GeoMeNowTheme.teal700)
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .background(.white, in: Capsule())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(GeoMeNowTheme.teal500)
        }
    }

    private func sectionTitle(_ title: String, subtitle: String? = nil, action: String? = nil, actionBlock: (() -> Void)? = nil) -> some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(title)).font(.system(size: 17, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral900)
                if let subtitle { Text(LocalizedStringKey(subtitle)).font(.system(size: 13)).foregroundStyle(GeoMeNowTheme.neutral500) }
            }
            Spacer()
            if let action, let actionBlock {
                Button(action: actionBlock) { Label(action, systemImage: "pencil") }
                    .font(.system(size: 14, weight: .bold)).foregroundStyle(GeoMeNowTheme.teal700)
            }
        }
    }

    private var cameraStatus: String {
        AVCaptureDevice.authorizationStatus(for: .video) == .authorized ? "profile_permission_allowed" : "Not allowed"
    }
    private var gpsStatus: String {
        CLLocationManager.locationServicesEnabled() ? "profile_permission_ready" : "profile_permission_disabled"
    }
    private var locationStatus: String {
        switch CLLocationManager.authorizationStatus() {
        case .authorizedAlways: return "profile_permission_always"
        case .authorizedWhenInUse: return "profile_permission_while_using"
        default: return "Not allowed"
        }
    }
}

struct PreferenceSummaryCard: View {
    let preferences: UserPreferences?
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                PreferenceSummaryRow(icon: "dollarsign", title: "Budget", value: preferences.map { "$\(Int($0.budget.min))–$\(Int($0.budget.max)) / month" } ?? "$1,500–$4,500 / month")
                Divider().padding(.leading, 58)
                PreferenceSummaryRow(icon: "map", title: "Preferred Areas", value: "", chips: preferences?.preferredAreas.isEmpty == false ? preferences!.preferredAreas : ["Downtown", "Midtown", "JVC"])
                Divider().padding(.leading, 58)
                PreferenceSummaryRow(icon: "hands.sparkles", title: "Interested In", value: L10n.string("profile_interested_in_subtitle"), buyRent: true)
            }
        }
        .buttonStyle(.plain)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(GeoMeNowTheme.neutral200))
        .shadow(color: .black.opacity(0.05), radius: 9, y: 3)
    }
}

struct PreferenceSummaryRow: View {
    let icon: String; let title: String; let value: String
    var chips: [String] = []
    var buyRent: Bool = false
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(GeoMeNowTheme.teal500).frame(width: 36, height: 36).background(GeoMeNowTheme.teal50, in: Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.string(title == "Budget" ? "profile_budget" : title == "Preferred Areas" ? "profile_preferred_areas" : "profile_interested_in"))
                    .font(.system(size: 15, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral900)
                if !chips.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(chips, id: \.self) { chip in
                                Text(localizedPreferredArea(chip))
                                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal700)
                                    .lineLimit(1)
                                    .fixedSize()
                                    .padding(.horizontal, 8).padding(.vertical, 4).background(GeoMeNowTheme.teal50, in: Capsule())
                            }
                        }
                    }
                } else if buyRent {
                    HStack(spacing: 6) {
                        Text(L10n.string("profile_mode_buy")).font(.caption.bold()).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 4).background(GeoMeNowTheme.teal500, in: Capsule())
                        Text(L10n.string("profile_mode_rent")).font(.caption.bold()).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 4).background(GeoMeNowTheme.aiPurple, in: Capsule())
                    }
                } else {
                    Text(value).font(.system(size: 13)).foregroundStyle(GeoMeNowTheme.neutral500).lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").foregroundStyle(GeoMeNowTheme.neutral400)
        }.padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct ProfileGroupedCard<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(spacing: 0) { content() }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 17))
            .overlay(RoundedRectangle(cornerRadius: 17).stroke(GeoMeNowTheme.neutral200))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
    }
}

struct ProfileFigmaRow: View {
    let icon: String; let title: String; let subtitle: String; let trailing: String?; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.system(size: 16, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal500).frame(width: 36, height: 36).background(GeoMeNowTheme.teal50, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .semibold)).foregroundStyle(GeoMeNowTheme.neutral900)
                    Text(LocalizedStringKey(subtitle)).font(.system(size: 12)).foregroundStyle(GeoMeNowTheme.neutral500)
                }
                Spacer()
                if let trailing { Text(trailing).font(.system(size: 11, weight: .bold)).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 4).background(GeoMeNowTheme.teal500, in: Capsule()) }
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(GeoMeNowTheme.neutral400)
            }.padding(.horizontal, 16).padding(.vertical, 11)
        }.buttonStyle(.plain)
    }
}

struct PermissionRow: View {
    let icon: String; let title: String; let subtitle: String; let status: String; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundStyle(GeoMeNowTheme.teal500).frame(width: 36, height: 36).background(GeoMeNowTheme.teal50, in: Circle())
                VStack(alignment: .leading, spacing: 3) { Text(LocalizedStringKey(title)).font(.system(size: 15, weight: .semibold)); Text(LocalizedStringKey(subtitle)).font(.system(size: 12)).foregroundStyle(GeoMeNowTheme.neutral500) }
                Spacer(); Text(LocalizedStringKey(status)).font(.system(size: 13, weight: .bold)).foregroundStyle((status == "Not allowed" || status == "profile_permission_disabled" || status == "profile_permission_denied") ? GeoMeNowTheme.error : GeoMeNowTheme.success); Image(systemName: "chevron.right").foregroundStyle(GeoMeNowTheme.neutral400)
            }.padding(.horizontal, 16).padding(.vertical, 11)
        }.buttonStyle(.plain)
    }
}

struct PreferencesRoute: View {
    let container: AppContainer
    @State private var preferences = UserPreferences(transactionModes: [.buy, .rent], budget: PreferenceBudget(min: 1500, max: 4500, currency: "USD", period: "month"), preferredAreas: ["Downtown", "Midtown", "JVC"], propertyTypes: [.apartment, .townhouse, .loft], bedsMin: 1, bathsMin: 1, interests: ["Family friendly", "Investment", "Modern living"])
    @State private var loading = true
    @State private var saved = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                GeoTopBar(title: "Property Preferences")
                Text("Tell us what you're looking for. These preferences power your property ranking and AI recommendations.")
                    .font(.system(size: 14)).foregroundStyle(GeoMeNowTheme.neutral600)
                PreferenceEditorCard(title: "Interested in") {
                    HStack(spacing: 10) {
                        ToggleChip(title: "Buy", selected: preferences.transactionModes.contains(.buy)) { toggleMode(.buy) }
                        ToggleChip(title: "Rent", selected: preferences.transactionModes.contains(.rent)) { toggleMode(.rent) }
                    }
                }
                PreferenceEditorCard(title: "Budget") {
                    VStack(spacing: 12) {
                        HStack { Text("$\(Int(preferences.budget.min))").font(.headline); Spacer(); Text("$\(Int(preferences.budget.max)) / month").font(.headline).foregroundStyle(GeoMeNowTheme.teal700) }
                        Slider(value: Binding(get: { preferences.budget.max }, set: { preferences.budget.max = $0 }), in: 1000...10000, step: 250).tint(GeoMeNowTheme.teal500)
                    }
                }
                PreferenceEditorCard(title: "Preferred areas") {
                    FlowChips(values: ["Downtown", "Midtown", "JVC", "Dubai Marina", "Business Bay"], selected: preferences.preferredAreas) { value in
                        if preferences.preferredAreas.contains(value) { preferences.preferredAreas.removeAll { $0 == value } } else { preferences.preferredAreas.append(value) }
                    }
                }
                PreferenceEditorCard(title: "Property types") {
                    FlowChips(values: ["Apartment", "Townhouse", "Loft", "Villa", "Penthouse"], selected: preferences.propertyTypes.map { $0.rawValue.capitalized }) { value in
                        if let type = PropertyType(rawValue: value.lowercased()) {
                            if preferences.propertyTypes.contains(type) { preferences.propertyTypes.removeAll { $0 == type } } else { preferences.propertyTypes.append(type) }
                        }
                    }
                }
                PreferenceEditorCard(title: "Minimum bedrooms & bathrooms") {
                    HStack(spacing: 12) {
                        Stepper("\(preferences.bedsMin) beds", value: $preferences.bedsMin, in: 0...6)
                        Stepper("\(preferences.bathsMin) baths", value: $preferences.bathsMin, in: 0...6)
                    }
                }
                PreferenceEditorCard(title: "Interests") { FlowChips(values: ["Family friendly", "Investment", "Modern living", "Quiet area", "Walkable"], selected: preferences.interests) { value in if preferences.interests.contains(value) { preferences.interests.removeAll { $0 == value } } else { preferences.interests.append(value) } } }
                GeoPrimaryButton(title: saved ? "Preferences Saved" : "Save Preferences", icon: saved ? "checkmark" : "checkmark.circle") {
                    Task { _ = try? await container.userRepository.savePreferences(preferences); saved = true }
                }
            }.padding(16)
        }.background(Color.white).task { preferences = (try? await container.userRepository.getPreferences()) ?? preferences; loading = false }
    }
    private func toggleMode(_ mode: TransactionMode) { if preferences.transactionModes.contains(mode) { preferences.transactionModes.removeAll { $0 == mode } } else { preferences.transactionModes.append(mode) } }
}

private func localizedPreferredArea(_ area: String) -> String {
    switch area.lowercased().replacingOccurrences(of: "_", with: " ") {
    case "downtown", "downtown dubai": return L10n.string("setup_area_downtown_dubai")
    case "al barsha": return L10n.string("setup_area_al_barsha")
    case "palm", "palm jumeirah": return L10n.string("setup_area_palm")
    case "jvc": return L10n.string("setup_area_jvc")
    case "near me": return L10n.string("profile_edit_near_me")
    case "quiet neighborhood", "quiet": return L10n.string("profile_edit_quiet")
    case "near transit", "transit": return L10n.string("profile_edit_transit")
    case "waterfront": return L10n.string("profile_edit_waterfront")
    default: return area
    }
}

struct PreferenceEditorCard<Content: View>: View {
    let title: String; @ViewBuilder let content: () -> Content
    var body: some View { VStack(alignment: .leading, spacing: 12) { Text(LocalizedStringKey(title)).font(.system(size: 16, weight: .bold)); content() }.padding(16).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).stroke(GeoMeNowTheme.neutral200)).shadow(color: .black.opacity(0.04), radius: 7, y: 3) }
}
struct ToggleChip: View { let title: String; let selected: Bool; let action: () -> Void; var body: some View { Button(title, action: action).font(.system(size: 13, weight: .bold)).foregroundStyle(selected ? .white : GeoMeNowTheme.teal700).padding(.horizontal, 14).padding(.vertical, 9).background(selected ? GeoMeNowTheme.teal500 : GeoMeNowTheme.teal50, in: Capsule()) } }
struct FlowChips: View {
    let values: [String]
    let selected: [String]
    let action: (String) -> Void
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(values, id: \.self) { value in
                ToggleChip(title: value, selected: selected.contains(value), action: { action(value) })
            }
        }
    }
}

struct ProfileEditRoute: View { let kind: String; @State private var value = ""; var body: some View { Form { Text("Edit \(kind)").font(.title2.bold()); TextField("Value", text: $value); GeoPrimaryButton(title: "Save") {} } } }
struct ArHistoryRoute: View { var body: some View { VStack(alignment:.leading,spacing:16) { GeoTopBar(title:"AR history"); ForEach(["Riverside Apartment","Modern Townhouse","Marina Tower"], id:\.self) { item in HStack { Image(systemName:"camera.viewfinder").foregroundStyle(GeoMeNowTheme.teal500); Text(item); Spacer(); Text("Visited").font(.caption).foregroundStyle(.secondary) }.padding(14).geoCard() }; Spacer() }.padding(16).background(GeoMeNowTheme.neutral100) } }
