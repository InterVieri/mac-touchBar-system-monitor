import SwiftUI

struct CommandCardView: View {
    let command: HelpCommand
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(command.name)
                    .font(HelpStyle.valueFont)
                    .foregroundColor(HelpStyle.categoryColor(for: command.category))

                Spacer()

                Text(command.category.rawValue)
                    .font(HelpStyle.tagFont)
                    .foregroundColor(HelpStyle.tertiaryTextColor)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(HelpStyle.categoryColor(for: command.category).opacity(0.15))
                    )
            }

            Text(command.description)
                .font(HelpStyle.bodyFont)
                .foregroundColor(HelpStyle.secondaryTextColor)
                .lineLimit(2)

            if isHovering, let example = command.example {
                Text(example)
                    .font(HelpStyle.codeFont)
                    .foregroundColor(HelpStyle.tertiaryTextColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.05))
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: HelpStyle.cardCornerRadius)
                .fill(isHovering ? HelpStyle.cardHoverBackgroundColor : HelpStyle.cardBackgroundColor)
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}
