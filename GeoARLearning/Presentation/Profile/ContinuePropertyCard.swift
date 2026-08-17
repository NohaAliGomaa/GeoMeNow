import SwiftUI

struct ContinuePropertyCard: View {
    let property: PropertySummary
    var action: () -> Void = {}
    var onToggleSave: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Button(action: action) {
                HStack(spacing: 12) {
                    PropertyImage(propertyID: property.id)
                        .frame(width: 90, height: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(property.title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Text(property.address)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Text(priceLabel(property.price))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(GeoMeNowTheme.teal700)
                    }
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)

            if let onToggleSave {
                Button(action: onToggleSave) {
                    Image(systemName: property.isSaved ? "heart.fill" : "heart")
                        .foregroundStyle(property.isSaved ? .red : GeoMeNowTheme.neutral600)
                        .frame(width: 38, height: 38)
                        .background(GeoMeNowTheme.neutral100, in: Circle())
                }
                .accessibilityLabel(property.isSaved ? "Remove from saved properties" : "Save property")
            } else {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(GeoMeNowTheme.neutral200))
    }
}
