
import SwiftUI

enum GeoMeNowTheme {
    static let teal50 = Color(red: 0xE0/255, green: 0xF2/255, blue: 0xF7/255)
    static let teal100 = Color(red: 0xB2/255, green: 0xE0/255, blue: 0xEB/255)
    static let teal300 = Color(red: 0x76/255, green: 0xD6/255, blue: 0xEC/255)
    static let teal500 = Color(red: 0x00/255, green: 0x7C/255, blue: 0x91/255)
    static let teal700 = Color(red: 0x00/255, green: 0x56/255, blue: 0x70/255)
    static let teal900 = Color(red: 0x00/255, green: 0x2D/255, blue: 0x3A/255)
    static let success = Color(red: 0x00/255, green: 0xC8/255, blue: 0x53/255)
    static let warning = Color(red: 0xFF/255, green: 0xAB/255, blue: 0x00/255)
    static let error = Color(red: 0xFF/255, green: 0x52/255, blue: 0x52/255)
    static let errorContainer = Color(red: 0xFF/255, green: 0xEB/255, blue: 0xEE/255)
    static let aiPurple = Color(red: 0x7C/255, green: 0x4D/255, blue: 0xFF/255)
    static let neutral50 = Color.white
    static let neutral100 = Color(red: 0xF5/255, green: 0xF5/255, blue: 0xF5/255)
    static let neutral200 = Color(red: 0xEE/255, green: 0xEE/255, blue: 0xEE/255)
    static let neutral300 = Color(red: 0xE0/255, green: 0xE0/255, blue: 0xE0/255)
    static let neutral400 = Color(red: 0xBD/255, green: 0xBD/255, blue: 0xBD/255)
    static let neutral500 = Color(red: 0x9E/255, green: 0x9E/255, blue: 0x9E/255)
    static let neutral600 = Color(red: 0x75/255, green: 0x75/255, blue: 0x75/255)
    static let neutral700 = Color(red: 0x61/255, green: 0x61/255, blue: 0x61/255)
    static let neutral800 = Color(red: 0x42/255, green: 0x42/255, blue: 0x42/255)
    static let neutral900 = Color(red: 0x21/255, green: 0x21/255, blue: 0x21/255)
    static let darkBackground = Color(red: 0x0B/255, green: 0x15/255, blue: 0x1A/255)
    static let darkSurface = Color(red: 0x1A/255, green: 0x2A/255, blue: 0x33/255)
}

struct GeoMeNowCardModifier: ViewModifier {
    var radius: CGFloat = 18
    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).stroke(GeoMeNowTheme.neutral200, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
    }
}

extension View {
    func geoCard(radius: CGFloat = 18) -> some View { modifier(GeoMeNowCardModifier(radius: radius)) }
}
