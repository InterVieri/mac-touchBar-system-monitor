import SwiftUI

struct AdvancedHelpView: View {
    @State private var searchText = ""
    @State private var selectedCategory: TutorialCategory?
    @State private var selectedTutorial: Tutorial?

    private var filteredTutorials: [Tutorial] {
        var result = CommandData.allTutorials

        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(query) ||
                $0.summary.lowercased().contains(query) ||
                $0.concept.lowercased().contains(query) ||
                $0.category.rawValue.lowercased().contains(query)
            }
        }

        return result
    }

    var body: some View {
        VStack(spacing: HelpStyle.sectionSpacing) {
            SearchBarView(text: $searchText, placeholder: "搜索教程...")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    CategoryPill(
                        title: "全部",
                        color: HelpStyle.accentColor,
                        isSelected: selectedCategory == nil,
                        action: { selectedCategory = nil }
                    )

                    ForEach(TutorialCategory.allCases) { category in
                        CategoryPill(
                            title: category.rawValue,
                            color: HelpStyle.tutorialCategoryColor(for: category),
                            isSelected: selectedCategory == category,
                            action: { selectedCategory = category }
                        )
                    }
                }
                .padding(.horizontal, HelpStyle.padding)
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: HelpStyle.sectionSpacing) {
                    if filteredTutorials.isEmpty {
                        emptyState
                    } else {
                        ForEach(filteredTutorials) { tutorial in
                            TutorialCardView(tutorial: tutorial)
                        }
                    }
                }
                .padding(.horizontal, HelpStyle.padding)
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "book.closed")
                .font(.system(size: 20))
                .foregroundColor(HelpStyle.tertiaryTextColor)
            Text("未找到匹配的教程")
                .font(HelpStyle.labelFont)
                .foregroundColor(HelpStyle.tertiaryTextColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
