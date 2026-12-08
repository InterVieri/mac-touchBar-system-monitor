import Foundation

enum TutorialCategory: String, CaseIterable, Identifiable {
    case skills = "Skills"
    case mcp = "MCP"
    case subagents = "Sub-agents"
    case agentTeams = "Agent Teams"
    case hooks = "Hooks"
    case plugins = "Plugins"
    case cicd = "CI/CD 集成"
    case bestPractices = "最佳实践"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .skills: return "book.fill"
        case .mcp: return "link.circle.fill"
        case .subagents: return "person.2.fill"
        case .agentTeams: return "person.3.fill"
        case .hooks: return "link"
        case .plugins: return "puzzlepiece.extension.fill"
        case .cicd: return "arrow.triangle.2.circlepath"
        case .bestPractices: return "star.fill"
        }
    }
}

struct TutorialStep: Identifiable {
    let id = UUID()
    let title: String
    let code: String
    let explanation: String
}

struct Tutorial: Identifiable {
    let id = UUID()
    let title: String
    let category: TutorialCategory
    let summary: String
    let concept: String
    let steps: [TutorialStep]
    let useCases: [String]
    let tips: [String]
}
