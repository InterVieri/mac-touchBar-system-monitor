import Foundation

enum CommandCategory: String, CaseIterable, Identifiable {
    case sessionManagement = "会话管理"
    case fileOperations = "文件操作"
    case gitIntegration = "Git 集成"
    case modeSwitching = "模式切换"
    case modelControl = "模型与会话"
    case mcpManagement = "MCP 管理"
    case systemConfig = "系统配置"
    case cliFlags = "CLI 参数"
    case shortcuts = "快捷操作"
    case environment = "环境变量"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .sessionManagement: return "bubble.left.and.bubble.right.fill"
        case .fileOperations: return "doc.fill"
        case .gitIntegration: return "arrow.triangle.branch"
        case .modeSwitching: return "switch.2"
        case .modelControl: return "cpu"
        case .mcpManagement: return "externaldrive.connected.to.line.below.fill"
        case .systemConfig: return "gearshape.fill"
        case .cliFlags: return "terminal.fill"
        case .shortcuts: return "keyboard.fill"
        case .environment: return "globe"
        }
    }

    var color: String {
        switch self {
        case .sessionManagement: return "cyan"
        case .fileOperations: return "green"
        case .gitIntegration: return "orange"
        case .modeSwitching: return "purple"
        case .modelControl: return "blue"
        case .mcpManagement: return "pink"
        case .systemConfig: return "yellow"
        case .cliFlags: return "red"
        case .shortcuts: return "mint"
        case .environment: return "indigo"
        }
    }
}
