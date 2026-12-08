import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 10))
                .foregroundColor(HelpStyle.secondaryTextColor)

            TextField(placeholder, text: $text)
                .font(HelpStyle.labelFont)
                .foregroundColor(HelpStyle.primaryTextColor)
                .textFieldStyle(PlainTextFieldStyle())

            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 10))
                        .foregroundColor(HelpStyle.tertiaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: HelpStyle.cardCornerRadius)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: HelpStyle.cardCornerRadius)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }
}
