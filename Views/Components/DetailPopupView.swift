import SwiftUI

struct DetailPopupView: View {
    let command: HelpCommand
    @Binding var isPresented: Bool
    var onCopy: ((String) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(command.name)
                    .font(HelpStyle.titleFont)
                    .foregroundColor(HelpStyle.categoryColor(for: command.category))

                Spacer()

                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(HelpStyle.tertiaryTextColor)
                        .padding(4)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(PlainButtonStyle())
            }

            HStack(spacing: 4) {
                Image(systemName: command.category.icon)
                    .font(.system(size: 8))
                    .foregroundColor(HelpStyle.categoryColor(for: command.category))
                Text(command.category.rawValue)
                    .font(HelpStyle.tagFont)
                    .foregroundColor(HelpStyle.secondaryTextColor)
            }

            Text(command.description)
                .font(HelpStyle.bodyFont)
                .foregroundColor(HelpStyle.primaryTextColor)

            VStack(alignment: .leading, spacing: 4) {
                Text("用法")
                    .font(HelpStyle.tagFont)
                    .foregroundColor(HelpStyle.accentColor)

                Text(command.usage)
                    .font(HelpStyle.codeFont)
                    .foregroundColor(HelpStyle.tertiaryTextColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.05))
                    )
            }

            if let example = command.example {
                VStack(alignment: .leading, spacing: 4) {
                    Text("示例")
                        .font(HelpStyle.tagFont)
                        .foregroundColor(HelpStyle.accentColor)

                    Text(example)
                        .font(HelpStyle.codeFont)
                        .foregroundColor(HelpStyle.tutorialCategoryColor(for: .skills))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.white.opacity(0.05))
                        )
                }
            }

            if !command.tags.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("标签")
                        .font(HelpStyle.tagFont)
                        .foregroundColor(HelpStyle.accentColor)

                    FlowLayout(spacing: 4) {
                        ForEach(command.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(HelpStyle.codeFont)
                                .foregroundColor(HelpStyle.tertiaryTextColor)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(Color.white.opacity(0.05))
                                )
                        }
                    }
                }
            }

            if let onCopy = onCopy {
                Button(action: { onCopy(command.usage) }) {
                    HStack {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 9))
                        Text("复制命令")
                            .font(HelpStyle.labelFont)
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: HelpStyle.cardCornerRadius)
                            .fill(HelpStyle.accentColor)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .frame(maxWidth: .infinity)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: HelpStyle.cornerRadius)
                .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: HelpStyle.cornerRadius)
                        .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                )
        )
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func computeLayout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
            maxX = max(maxX, currentX)
        }

        return (CGSize(width: maxX, height: currentY + lineHeight), positions)
    }
}
