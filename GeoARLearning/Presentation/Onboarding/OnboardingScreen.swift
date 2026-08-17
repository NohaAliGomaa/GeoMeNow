import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

struct OnboardingRoute: View {
    let onFinished: () -> Void
    var onSignIn: (() -> Void)? = nil
    @State private var page = 0

    private struct Page {
        let title: String
        let body: String
        let art: String
        let artHeight: CGFloat
        let squareIcons: Bool
        let features: [(String, String, String)]
    }

    private let pages: [Page] = [
        Page(
            title: "onboarding_1_title",
            body: "onboarding_1_body",
            art: "onboarding_art_1",
            artHeight: 249,
            squareIcons: false,
            features: [
                ("onboarding_1_feature_1_title", "onboarding_1_feature_1_body", "viewfinder"),
                ("onboarding_1_feature_2_title", "onboarding_1_feature_2_body", "location.viewfinder")
            ]
        ),
        Page(
            title: "onboarding_2_title",
            body: "onboarding_2_body",
            art: "onboarding_art_2",
            artHeight: 268,
            squareIcons: false,
            features: [
                ("onboarding_2_feature_1_title", "onboarding_2_feature_1_body", "slider.horizontal.3"),
                ("onboarding_2_feature_2_title", "onboarding_2_feature_2_body", "map")
            ]
        ),
        Page(
            title: "onboarding_3_title",
            body: "onboarding_3_body",
            art: "onboarding_art_3",
            artHeight: 306,
            squareIcons: false,
            features: [
                ("onboarding_3_feature_1_title", "onboarding_3_feature_1_body", "sparkles"),
                ("onboarding_3_feature_2_title", "onboarding_3_feature_2_body", "chart.pie.fill"),
                ("onboarding_3_feature_3_title", "onboarding_3_feature_3_body", "heart")
            ]
        ),
        Page(
            title: "onboarding_4_title",
            body: "onboarding_4_body",
            art: "onboarding_art_4",
            artHeight: 228,
            squareIcons: true,
            features: [
                ("onboarding_4_feature_1_title", "onboarding_4_feature_1_body", "cube.transparent"),
                ("onboarding_4_feature_2_title", "onboarding_4_feature_2_body", "viewfinder.circle"),
                ("onboarding_4_feature_3_title", "onboarding_4_feature_3_body", "location.north.line.fill")
            ]
        )
    ]

    var body: some View {
        let isLast = page == pages.count - 1
        let bottomHeight: CGFloat = isLast ? 190 : 118

        ZStack(alignment: .bottom) {
            Color.white.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header(showSkip: !isLast)
                    progress

                    if let image = bundledImage(named: pages[page].art) {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(GeoMeNowTheme.teal50)
                            .frame(height: pages[page].artHeight)
                            .overlay {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                            }
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                    }

                    Text(L10n.string(pages[page].title))
                        .font(.system(size: 32, weight: .heavy))
                        .foregroundStyle(GeoMeNowTheme.neutral900)
                        .padding(.horizontal, 24)
                        .padding(.top, 24)

                    Text(L10n.string(pages[page].body))
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(GeoMeNowTheme.neutral600)
                        .lineSpacing(5)
                        .padding(.horizontal, 24)
                        .padding(.top, 12)

                    VStack(spacing: 12) {
                        ForEach(Array(pages[page].features.enumerated()), id: \.offset) { _, feature in
                            OnboardingFeatureCard(
                                title: feature.0,
                                subtitle: feature.1,
                                icon: feature.2,
                                squareIcon: pages[page].squareIcons
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, bottomHeight + 24)
                }
            }

            bottomBar(isLast: isLast)
        }
        .animation(.easeInOut(duration: 0.25), value: page)
    }

    private func header(showSkip: Bool) -> some View {
        HStack(alignment: .center) {
            if let logo = bundledImage(named: "geomenow_logo") {
                Image(uiImage: logo)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 48)
            }
            Spacer()
            if showSkip {
                Button(L10n.string("onboarding_skip")) { onFinished() }
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.format("onboarding_step_of", page + 1, 4))
                Spacer()
                Text(L10n.format("onboarding_progress_percent", (page + 1) * 25))
                    .foregroundStyle(GeoMeNowTheme.teal500)
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(GeoMeNowTheme.neutral600)

            GeometryReader { proxy in
                HStack(spacing: 4) {
                    ForEach(0..<4, id: \.self) { i in
                        Capsule()
                            .fill(i <= page ? GeoMeNowTheme.teal500 : Color(red: 0.94, green: 0.95, blue: 0.96))
                    }
                }
                .frame(width: proxy.size.width, height: 5)
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private func bottomBar(isLast: Bool) -> some View {
        VStack(spacing: 12) {
            Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)

            if isLast {
                GeoPrimaryButton(title: "onboarding_get_started") {
                    onFinished()
                }
                GeoSecondaryButton(title: "onboarding_sign_in") {
                    (onSignIn ?? onFinished)()
                }
                OnboardingTermsFooter()
                    .padding(.horizontal, 24)
            } else {
                Button {
                    page += 1
                } label: {
                    HStack(spacing: 10) {
                        Text(L10n.string("onboarding_next"))
                            .font(.system(size: 18, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 18, weight: .semibold))
                            .flipsForRightToLeftLayoutDirection(true)
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.white)
                    .frame(height: 56)
                    .background(GeoMeNowTheme.teal500)
                    .clipShape(Capsule())
                }
                .accessibilityLabel(L10n.string("onboarding_next"))
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 12)
        .background(.white)
    }
}

private struct OnboardingTermsFooter: View {
    var body: some View {
        Text(termsAttributed)
            .font(.system(size: 13, weight: .medium))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }

    private var termsAttributed: AttributedString {
        var text = AttributedString(
            L10n.string("onboarding_terms_prefix")
            + L10n.string("onboarding_terms_link")
            + L10n.string("onboarding_terms_and")
            + L10n.string("onboarding_privacy_link")
            + L10n.string("onboarding_terms_suffix")
        )
        text.foregroundColor = GeoMeNowTheme.neutral600
        if let range = text.range(of: L10n.string("onboarding_terms_link")) {
            text[range].foregroundColor = GeoMeNowTheme.teal500
            text[range].underlineStyle = .single
        }
        if let range = text.range(of: L10n.string("onboarding_privacy_link")) {
            text[range].foregroundColor = GeoMeNowTheme.teal500
            text[range].underlineStyle = .single
        }
        return text
    }
}

private struct OnboardingFeatureCard: View {
    let title: String
    let subtitle: String
    let icon: String
    var squareIcon: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                if squareIcon {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(GeoMeNowTheme.teal50)
                        .frame(width: 40, height: 40)
                } else {
                    Circle()
                        .fill(GeoMeNowTheme.teal50)
                        .frame(width: 40, height: 40)
                }
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(GeoMeNowTheme.teal500)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.string(title))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(GeoMeNowTheme.neutral900)
                Text(L10n.string(subtitle))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
                    .lineSpacing(2)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(GeoMeNowTheme.neutral200, lineWidth: 1))
    }
}
