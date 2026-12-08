import SwiftUI

struct TutorialCardView: View {
    let tutorial: Tutorial
    @State private var isExpanded = false
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: tutorial.category.icon)
                    .font(.system(size: 10))
                    .foregroundColor(HelpStyle.tutorialCategoryColor(for: tutorial.category))

                Text(tutorial.title)
                    .font(HelpStyle.sectionFont)
                    .foregroundColor(HelpStyle.primaryTextColor)

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 8))
                    .foregroundColor(HelpStyle.tertiaryTextColor)
            }

            Text(tutorial.summary)
                .font(HelpStyle.bodyFont)
                .foregroundColor(HelpStyle.secondaryTextColor)
                .lineLimit(isExpanded ? nil : 2)

            if isExpanded {
                expandedContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: HelpStyle.cardCornerRadius)
                .fill(isHovering ? HelpStyle.cardHoverBackgroundColor : HelpStyle.cardBackgroundColor)
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        }
    }

    @ViewBuilder
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
                .background(Color.white.opacity(0.1))

            Text("概念")
                .font(HelpStyle.tagFont)
                .foregroundColor(HelpStyle.accentColor)
            Text(tutorial.concept)
                .font(HelpStyle.bodyFont)
                .foregroundColor(HelpStyle.secondaryTextColor)

            if !tutorial.steps.isEmpty {
                Text("步骤")
                    .font(HelpStyle.tagFont)
                    .foregroundColor(HelpStyle.accentColor)

                ForEach(tutorial.steps) { step in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(step.title)
                            .font(HelpStyle.labelFont)
                            .foregroundColor(HelpStyle.primaryTextColor)
                        Text(step.code)
                            .font(HelpStyle.codeFont)
                            .foregroundColor(HelpStyle.tutorialCategoryColor(for: tutorial.category))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white.opacity(0.05))
                            )
                        Text(step.explanation)
                            .font(HelpStyle.codeFont)
                            .foregroundColor(HelpStyle.tertiaryTextColor)
                    }
                }
            }

            if !tutorial.useCases.isEmpty {
                Text("使用场景")
                    .font(HelpStyle.tagFont)
                    .foregroundColor(HelpStyle.accentColor)
                ForEach(tutorial.useCases, id: \.self) { useCase in
                    HStack(alignment: .top, spacing: 4) {
                        Text("•")
                            .font(HelpStyle.bodyFont)
                            .foregroundColor(HelpStyle.tertiaryTextColor)
                        Text(useCase)
                            .font(HelpStyle.bodyFont)
                            .foregroundColor(HelpStyle.secondaryTextColor)
                    }
                }
            }

            if !tutorial.tips.isEmpty {
                Text("提示")
                    .font(HelpStyle.tagFont)
                    .foregroundColor(HelpStyle.accentColor)
                ForEach(tutorial.tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 4) {
                        Text("💡")
                            .font(HelpStyle.bodyFont)
                        Text(tip)
                            .font(HelpStyle.bodyFont)
                            .foregroundColor(HelpStyle.secondaryTextColor)
                    }
                }
            }
        }
    }
}
