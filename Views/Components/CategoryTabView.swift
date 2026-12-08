import SwiftUI

struct CategoryTabView: View {
    let categories: [CommandCategory]
    @Binding var selectedCategory: CommandCategory?
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                CategoryPill(
                    title: "全部",
                    color: HelpStyle.accentColor,
                    isSelected: selectedCategory == nil,
                    action: { selectedCategory = nil }
                )

                ForEach(categories) { category in
                    CategoryPill(
                        title: category.rawValue,
                        color: HelpStyle.categoryColor(for: category),
                        isSelected: selectedCategory == category,
                        action: { selectedCategory = category }
                    )
                }
            }
            .padding(.horizontal, HelpStyle.padding)
        }
    }
}

struct CategoryPill: View {
    let title: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(HelpStyle.tagFont)
                .foregroundColor(isSelected ? .black : color)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected ? color : color.opacity(0.15))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
