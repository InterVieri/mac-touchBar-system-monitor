import SwiftUI

struct HelpStyle {
    static let windowWidth: CGFloat = 300
    static let windowHeight: CGFloat = 600

    static let backgroundColor = Color(red: 0.0, green: 0.0, blue: 0.0, opacity: 0.35)
    static let cardBackgroundColor = Color.white.opacity(0.05)
    static let cardHoverBackgroundColor = Color.white.opacity(0.08)
    static let accentColor = Color.cyan
    static let primaryTextColor = Color.white.opacity(0.95)
    static let secondaryTextColor = Color.white.opacity(0.6)
    static let tertiaryTextColor = Color.white.opacity(0.4)

    static let titleFont = Font.system(size: 12, weight: .bold, design: .monospaced)
    static let sectionFont = Font.system(size: 10, weight: .semibold, design: .monospaced)
    static let labelFont = Font.system(size: 9, weight: .medium, design: .monospaced)
    static let valueFont = Font.system(size: 10, weight: .bold, design: .monospaced)
    static let bodyFont = Font.system(size: 9, weight: .regular, design: .monospaced)
    static let codeFont = Font.system(size: 8, weight: .regular, design: .monospaced)
    static let tagFont = Font.system(size: 8, weight: .medium, design: .monospaced)

    static let cornerRadius: CGFloat = 8
    static let cardCornerRadius: CGFloat = 6
    static let padding: CGFloat = 8
    static let spacing: CGFloat = 4
    static let sectionSpacing: CGFloat = 8

    static func categoryColor(for category: CommandCategory) -> Color {
        switch category {
        case .sessionManagement: return Color.cyan
        case .fileOperations: return Color.green
        case .gitIntegration: return Color.orange
        case .modeSwitching: return Color.purple
        case .modelControl: return Color.blue
        case .mcpManagement: return Color.pink
        case .systemConfig: return Color.yellow
        case .cliFlags: return Color.red
        case .shortcuts: return Color.mint
        case .environment: return Color.indigo
        }
    }

    static func tutorialCategoryColor(for category: TutorialCategory) -> Color {
        switch category {
        case .skills: return Color.blue
        case .mcp: return Color.purple
        case .subagents: return Color.orange
        case .agentTeams: return Color.red
        case .hooks: return Color.green
        case .plugins: return Color.pink
        case .cicd: return Color.yellow
        case .bestPractices: return Color.mint
        }
    }
}
