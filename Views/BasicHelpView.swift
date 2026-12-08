import SwiftUI

struct BasicHelpView: View {
    @State private var searchText = ""
    @State private var selectedCategory: CommandCategory?
    @State private var selectedCommand: HelpCommand?
    @State private var showDetail = false

    private var filteredCommands: [HelpCommand] {
        var result = CommandData.allCommands

        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.name.lowercased().contains(query) ||
                $0.description.lowercased().contains(query) ||
                $0.tags.contains(where: { $0.lowercased().contains(query) }) ||
                $0.category.rawValue.contains(query)
            }
        }

        return result
    }

    private var groupedCommands: [(CommandCategory, [HelpCommand])] {
        Dictionary(grouping: filteredCommands, by: \.category)
            .sorted { $0.key.rawValue < $1.key.rawValue }
    }

    var body: some View {
        VStack(spacing: HelpStyle.sectionSpacing) {
            SearchBarView(text: $searchText, placeholder: "搜索命令...")

            CategoryTabView(
                categories: CommandCategory.allCases,
                selectedCategory: $selectedCategory
            )

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: HelpStyle.sectionSpacing) {
                    if groupedCommands.isEmpty {
                        emptyState
                    } else {
                        ForEach(groupedCommands, id: \.0) { category, commands in
                            commandSection(category: category, commands: commands)
                        }
                    }
                }
                .padding(.horizontal, HelpStyle.padding)
            }
        }
        .overlay {
            if showDetail, let command = selectedCommand {
                ZStack {
                    Color.black.opacity(0.5)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showDetail = false
                            }
                        }

                    DetailPopupView(
                        command: command,
                        isPresented: $showDetail,
                        onCopy: { text in
                            copyToClipboard(text)
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showDetail = false
                            }
                        }
                    )
                    .frame(width: HelpStyle.windowWidth - 40)
                }
                .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private func commandSection(category: CommandCategory, commands: [HelpCommand]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: category.icon)
                    .font(.system(size: 8))
                    .foregroundColor(HelpStyle.categoryColor(for: category))
                Text(category.rawValue)
                    .font(HelpStyle.sectionFont)
                    .foregroundColor(HelpStyle.categoryColor(for: category))
            }
            .padding(.leading, 4)

            ForEach(commands) { command in
                CommandCardView(command: command)
                    .onTapGesture {
                        selectedCommand = command
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showDetail = true
                        }
                    }
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 20))
                .foregroundColor(HelpStyle.tertiaryTextColor)
            Text("未找到匹配的命令")
                .font(HelpStyle.labelFont)
                .foregroundColor(HelpStyle.tertiaryTextColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private func copyToClipboard(_ text: String) {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}
