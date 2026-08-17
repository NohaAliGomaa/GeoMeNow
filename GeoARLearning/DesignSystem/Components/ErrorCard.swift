import SwiftUI

struct ErrorCard: View {
    let message: String
    var retry: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 36))
                .foregroundStyle(GeoMeNowTheme.error)
            Text(message)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(GeoMeNowTheme.neutral700)
            if let retryAction = retry {
                GeoPrimaryButton(title: "Retry", action: retryAction)
                    .frame(maxWidth: 200)
            }
        }
        .padding(16)
        .geoCard()
        .padding(16)
    }
}

// Optional preview
struct ErrorCard_Previews: PreviewProvider {
    static var previews: some View {
        ErrorCard(message: "Something went wrong") { }
            .previewLayout(.sizeThatFits)
    }
}
