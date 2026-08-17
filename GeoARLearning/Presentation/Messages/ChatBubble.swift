import SwiftUI

struct ChatBubble: View {
    let text: String
    let isMine: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isMine { Spacer(minLength: 48) }
            Text(text)
                .font(.system(size: 16))
                .foregroundStyle(isMine ? Color.white : GeoMeNowTheme.neutral900)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(isMine ? GeoMeNowTheme.teal700 : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(isMine ? Color.clear : GeoMeNowTheme.neutral200)
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            if !isMine { Spacer(minLength: 48) }
        }
    }
}
