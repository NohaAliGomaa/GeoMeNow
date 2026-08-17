
import SwiftUI
import Foundation
import Combine

#if canImport(UIKit)
import UIKit
#endif

struct GeoPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                Text(LocalizedStringKey(title)).font(.headline.weight(.bold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
        }
        .foregroundStyle(.white)
        .background(GeoMeNowTheme.teal500)
        .clipShape(Capsule())
        .accessibilityLabel(LocalizedStringKey(title))
        .accessibilityAddTraits(.isButton)
    }
}

struct GeoSecondaryButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(LocalizedStringKey(title), action: action)
            .font(.headline.weight(.semibold))
            .foregroundStyle(GeoMeNowTheme.teal700)
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(.white)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(GeoMeNowTheme.neutral300))
            .accessibilityLabel(LocalizedStringKey(title))
            .accessibilityAddTraits(.isButton)
    }
}

struct GeoSearchField: View {
    @Binding var text: String
    var placeholder: String = "Search properties"
    var onFilter: (() -> Void)? = nil
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(GeoMeNowTheme.neutral500)
            TextField(LocalizedStringKey(placeholder), text: $text)
            if let onFilter {
                Button(action: onFilter) { Image(systemName: "slider.horizontal.3") }
                    .foregroundStyle(GeoMeNowTheme.teal500)
                    .accessibilityLabel(Text("home_filter_content_description"))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(GeoMeNowTheme.neutral100)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct GeoStatusChip: View {
    let text: String
    var tone: Color = GeoMeNowTheme.teal50
    var foreground: Color = GeoMeNowTheme.teal700
    var body: some View {
        Text(LocalizedStringKey(text))
            .font(.caption.weight(.semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(tone, in: Capsule())
    }
}

struct SectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    var body: some View {
        HStack {
            Text(LocalizedStringKey(title)).font(.title3.weight(.bold))
            Spacer()
            if let actionTitle, let action {
                Button(LocalizedStringKey(actionTitle), action: action).font(.subheadline.weight(.semibold)).foregroundStyle(GeoMeNowTheme.teal500)
            }
        }
    }
}

struct PropertyImage: View {
    let propertyID: String
    var body: some View {
        let name: String = {
            switch propertyID {
            case "p_riverside_apartment": return "property_riverside"
            case "p_modern_townhouse": return "property_maple"
            case "p_garden_loft": return "property_garden_loft"
            default: return "property_riverside"
            }
        }()
        #if canImport(UIKit)
        if let uiImage = bundledImage(named: name) {
            Image(uiImage: uiImage).resizable().scaledToFill()
        } else {
            LinearGradient(colors: [GeoMeNowTheme.teal100, GeoMeNowTheme.neutral300], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        #else
        LinearGradient(colors: [GeoMeNowTheme.teal100, GeoMeNowTheme.neutral300], startPoint: .topLeading, endPoint: .bottomTrailing)
        #endif
    }
}

struct PropertySpecs: View {
    let property: PropertySummary
    var body: some View {
        HStack(spacing: 14) {
            Label("\(property.beds)", systemImage: "bed.double")
            Label("\(property.baths)", systemImage: "shower")
            Label("\(property.sqft)", systemImage: "square")
        }
        .font(.caption).foregroundStyle(GeoMeNowTheme.neutral600)
    }
}

struct GeoTopBar: View {
    let title: String
    var onBack: (() -> Void)? = nil
    var body: some View {
        HStack {
            if let onBack { Button(action: onBack) { Image(systemName: "chevron.left").font(.headline) }
                .accessibilityLabel(Text("property_details_back_content_description")) }
            Text(LocalizedStringKey(title)).font(.title3.weight(.bold))
            Spacer()
        }
        .foregroundStyle(GeoMeNowTheme.neutral900)
        .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 8)
    }
}



#if canImport(UIKit)
func bundledImage(named name: String) -> UIImage? {
    let extensions = ["png", "jpg", "webp"]
    for ext in extensions {
        if let path = Bundle.main.path(forResource: name, ofType: ext, inDirectory: "Resources/Images"),
           let image = UIImage(contentsOfFile: path) { return image }
    }
    return UIImage(named: name)
}
#endif
