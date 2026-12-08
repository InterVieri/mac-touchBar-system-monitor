import Foundation

struct CommandData {
    static let allCommands: [HelpCommand] = [
        HelpCommand(
            name: "/help",
            category: .sessionManagement,
            description: "显示帮助和可用命令",
            usage: "/help",
            tags: ["帮助", "help"]
        ),
        HelpCommand(
            name: "/clear",
            category: .sessionManagement,
            description: "清除当前对话上下文，重新开始",
            usage: "/clear",
            tags: ["清除", "clear"]
        ),
        HelpCommand(
            name: "/compact",
            category: .sessionManagement,
            description: "压缩对话历史，保留关键信息以节省 token",
            usage: "/compact",
            tags: ["压缩", "compact"]
        ),
        HelpCommand(
            name: "/exit",
            category: .sessionManagement,
            description: "退出 Claude Code",
            usage: "/exit",
            tags: ["退出", "quit"]
        ),
        HelpCommand(
            name: "/status",
            category: .sessionManagement,
            description: "显示当前会话状态",
            usage: "/status",
            tags: ["状态", "status"]
        ),
        HelpCommand(
            name: "/cost",
            category: .sessionManagement,
            description: "显示当前会话的 token 消耗统计",
            usage: "/cost",
            tags: ["费用", "cost", "token"]
        ),
        HelpCommand(
            name: "/add",
            category: .fileOperations,
            description: "添加文件到对话上下文",
            usage: "/add <文件路径>",
            example: "/add src/main.swift",
            tags: ["添加", "文件"]
        ),
        HelpCommand(
            name: "/drop",
            category: .fileOperations,
            description: "从上下文中移除文件",
            usage: "/drop <文件路径>",
            tags: ["移除", "文件"]
        ),
        HelpCommand(
            name: "/files",
            category: .fileOperations,
            description: "列出当前上下文中的所有文件",
            usage: "/files",
            tags: ["文件列表"]
        ),
        HelpCommand(
            name: "/diff",
            category: .fileOperations,
            description: "显示待提交的更改",
            usage: "/diff",
            tags: ["差异", "diff"]
        ),
        HelpCommand(
            name: "/undo",
            category: .fileOperations,
            description: "撤销上次文件更改",
            usage: "/undo",
            tags: ["撤销", "undo"]
        ),
        HelpCommand(
            name: "/commit",
            category: .gitIntegration,
            description: "AI 智能生成 git commit 消息并提交",
            usage: "/commit",
            tags: ["提交", "commit", "git"]
        ),
        HelpCommand(
            name: "/pr",
            category: .gitIntegration,
            description: "创建 Pull Request",
            usage: "/pr",
            tags: ["PR", "pull request"]
        ),
        HelpCommand(
            name: "/branch",
            category: .gitIntegration,
            description: "创建并切换到新分支",
            usage: "/branch <分支名>",
            example: "/branch feature/login",
            tags: ["分支", "branch"]
        ),
        HelpCommand(
            name: "/chat",
            category: .modeSwitching,
            description: "切换到纯聊天模式（不编辑文件）",
            usage: "/chat",
            tags: ["聊天", "模式"]
        ),
        HelpCommand(
            name: "/code",
            category: .modeSwitching,
            description: "切换到代码编辑模式",
            usage: "/code",
            tags: ["代码", "模式"]
        ),
        HelpCommand(
            name: "/plan",
            category: .modeSwitching,
            description: "进入规划模式，用于复杂任务分析",
            usage: "/plan",
            tags: ["规划", "计划"]
        ),
        HelpCommand(
            name: "/model",
            category: .modelControl,
            description: "切换 Claude 模型（opus/sonnet/haiku）",
            usage: "/model <模型名>",
            example: "/model sonnet",
            tags: ["模型", "model"]
        ),
        HelpCommand(
            name: "/resume",
            category: .modelControl,
            description: "恢复上一次会话",
            usage: "/resume",
            tags: ["恢复", "resume"]
        ),
        HelpCommand(
            name: "/history",
            category: .modelControl,
            description: "查看对话历史记录",
            usage: "/history",
            tags: ["历史"]
        ),
        HelpCommand(
            name: "/checkpoint",
            category: .modelControl,
            description: "创建检查点，用于回滚",
            usage: "/checkpoint",
            tags: ["检查点"]
        ),
        HelpCommand(
            name: "/rollback",
            category: .modelControl,
            description: "回滚到之前的检查点",
            usage: "/rollback",
            tags: ["回滚"]
        ),
        HelpCommand(
            name: "/mcp",
            category: .mcpManagement,
            description: "管理 MCP 服务器（list/connect/disconnect/status）",
            usage: "/mcp <子命令>",
            example: "/mcp list",
            tags: ["MCP", "服务器"]
        ),
        HelpCommand(
            name: "/config",
            category: .systemConfig,
            description: "打开配置设置",
            usage: "/config",
            tags: ["配置", "config"]
        ),
        HelpCommand(
            name: "/permissions",
            category: .systemConfig,
            description: "查看和管理工具权限设置",
            usage: "/permissions",
            tags: ["权限"]
        ),
        HelpCommand(
            name: "/login",
            category: .systemConfig,
            description: "登录 Anthropic 账户",
            usage: "/login",
            tags: ["登录"]
        ),
        HelpCommand(
            name: "/logout",
            category: .systemConfig,
            description: "登出当前账户",
            usage: "/logout",
            tags: ["登出"]
        ),
        HelpCommand(
            name: "/doctor",
            category: .systemConfig,
            description: "运行诊断检查，检测常见问题",
            usage: "/doctor",
            tags: ["诊断", "doctor"]
        ),
        HelpCommand(
            name: "/memory",
            category: .systemConfig,
            description: "管理 agent 记忆系统",
            usage: "/memory",
            tags: ["记忆", "memory"]
        ),
        HelpCommand(
            name: "/vim",
            category: .systemConfig,
            description: "切换 vim 编辑模式",
            usage: "/vim",
            tags: ["vim"]
        ),
        HelpCommand(
            name: "/bug",
            category: .systemConfig,
            description: "报告 bug",
            usage: "/bug",
            tags: ["bug", "报告"]
        ),
        HelpCommand(
            name: "/agents",
            category: .systemConfig,
            description: "交互式管理子智能体",
            usage: "/agents",
            tags: ["智能体", "agent"]
        ),
        HelpCommand(
            name: "/hooks",
            category: .systemConfig,
            description: "交互式管理生命周期钩子",
            usage: "/hooks",
            tags: ["钩子", "hooks"]
        ),
        HelpCommand(
            name: "/review-pr",
            category: .gitIntegration,
            description: "审查 Pull Request",
            usage: "/review-pr",
            tags: ["审查", "review"]
        ),
        HelpCommand(
            name: "/pr-comments",
            category: .gitIntegration,
            description: "查看 PR 评论",
            usage: "/pr-comments",
            tags: ["PR", "评论"]
        ),
        HelpCommand(
            name: "/terminal-setup",
            category: .systemConfig,
            description: "设置终端集成",
            usage: "/terminal-setup",
            tags: ["终端"]
        ),
        HelpCommand(
            name: "/init",
            category: .systemConfig,
            description: "在当前目录初始化 CLAUDE.md 配置文件",
            usage: "/init",
            tags: ["初始化", "init"]
        ),
        HelpCommand(
            name: "claude",
            category: .cliFlags,
            description: "启动交互式会话",
            usage: "claude",
            tags: ["启动"]
        ),
        HelpCommand(
            name: "claude -p",
            category: .cliFlags,
            description: "执行单次命令后退出",
            usage: "claude -p \"任务描述\"",
            example: "claude -p \"fix the login bug\"",
            tags: ["单次", "pipe"]
        ),
        HelpCommand(
            name: "claude --resume",
            category: .cliFlags,
            description: "恢复上一次会话",
            usage: "claude --resume [会话ID]",
            tags: ["恢复"]
        ),
        HelpCommand(
            name: "claude --cwd",
            category: .cliFlags,
            description: "设置工作目录",
            usage: "claude --cwd /path/to/project",
            tags: ["目录"]
        ),
        HelpCommand(
            name: "claude --model",
            category: .cliFlags,
            description: "指定 Claude 模型",
            usage: "claude --model sonnet",
            tags: ["模型"]
        ),
        HelpCommand(
            name: "claude --output-format",
            category: .cliFlags,
            description: "设置输出格式（json/markdown）",
            usage: "claude -p \"任务\" --output-format json",
            tags: ["输出", "格式"]
        ),
        HelpCommand(
            name: "claude --verbose",
            category: .cliFlags,
            description: "启用详细输出模式",
            usage: "claude --verbose",
            tags: ["详细"]
        ),
        HelpCommand(
            name: "claude --dangerously-skip-permissions",
            category: .cliFlags,
            description: "跳过所有权限确认（谨慎使用）",
            usage: "claude --dangerously-skip-permissions",
            tags: ["权限", "危险"]
        ),
        HelpCommand(
            name: "claude --dry-run",
            category: .cliFlags,
            description: "仅展示将执行的操作，不实际执行",
            usage: "claude --dry-run",
            tags: ["试运行"]
        ),
        HelpCommand(
            name: "claude --debug",
            category: .cliFlags,
            description: "启用调试模式",
            usage: "claude --debug",
            tags: ["调试"]
        ),
        HelpCommand(
            name: "! <命令>",
            category: .shortcuts,
            description: "直接执行 shell 命令",
            usage: "! <shell命令>",
            example: "!ls -la",
            tags: ["shell", "bang"]
        ),
        HelpCommand(
            name: "@ <文件>",
            category: .shortcuts,
            description: "快速添加文件到上下文",
            usage: "@ <文件路径>",
            example: "@ src/main.swift",
            tags: ["文件", "引用"]
        ),
        HelpCommand(
            name: "# <标签>",
            category: .shortcuts,
            description: "添加上下文标签",
            usage: "# <标签内容>",
            tags: ["标签"]
        ),
        HelpCommand(
            name: "Ctrl+C",
            category: .shortcuts,
            description: "中断当前操作",
            usage: "Ctrl+C",
            tags: ["中断"]
        ),
        HelpCommand(
            name: "Ctrl+D",
            category: .shortcuts,
            description: "退出 Claude Code",
            usage: "Ctrl+D",
            tags: ["退出"]
        ),
        HelpCommand(
            name: "Ctrl+L",
            category: .shortcuts,
            description: "清屏",
            usage: "Ctrl+L",
            tags: ["清屏"]
        ),
        HelpCommand(
            name: "Tab",
            category: .shortcuts,
            description: "自动补全命令/文件名",
            usage: "Tab",
            tags: ["补全"]
        ),
        HelpCommand(
            name: "↑ / ↓",
            category: .shortcuts,
            description: "浏览历史命令",
            usage: "↑ / ↓",
            tags: ["历史"]
        ),
        HelpCommand(
            name: "Esc",
            category: .shortcuts,
            description: "取消当前输入",
            usage: "Esc",
            tags: ["取消"]
        ),
        HelpCommand(
            name: "Shift+T",
            category: .shortcuts,
            description: "切换 Agent Teams 团队视图",
            usage: "Shift+T",
            tags: ["团队", "agent"]
        ),
        HelpCommand(
            name: "Ctrl+T",
            category: .shortcuts,
            description: "共享 Agent Teams 任务列表",
            usage: "Ctrl+T",
            tags: ["团队", "任务"]
        ),
        HelpCommand(
            name: "ANTHROPIC_API_KEY",
            category: .environment,
            description: "Anthropic API 密钥",
            usage: "export ANTHROPIC_API_KEY=sk-...",
            tags: ["API", "密钥"]
        ),
        HelpCommand(
            name: "CLAUDE_CODE_MODEL",
            category: .environment,
            description: "默认使用的 Claude 模型",
            usage: "export CLAUDE_CODE_MODEL=sonnet",
            tags: ["模型"]
        ),
        HelpCommand(
            name: "CLAUDE_CODE_CONFIG",
            category: .environment,
            description: "配置文件路径",
            usage: "export CLAUDE_CODE_CONFIG=~/.claude/config.json",
            tags: ["配置"]
        ),
        HelpCommand(
            name: "CLAUDE_CODE_CACHE",
            category: .environment,
            description: "缓存目录路径",
            usage: "export CLAUDE_CODE_CACHE=~/.claude/cache",
            tags: ["缓存"]
        ),
        HelpCommand(
            name: "NO_COLOR",
            category: .environment,
            description: "禁用彩色输出",
            usage: "export NO_COLOR=1",
            tags: ["颜色"]
        )
    ]

    static let allTutorials: [Tutorial] = [
        Tutorial(
            title: "Skills：可复用技能",
            category: .skills,
            summary: "用 Markdown 文件定义可重复执行的工作流，通过斜杠命令调用",
            concept: "Skills 是 Claude Code 的「宏命令」机制。将常用提示词保存为 SKILL.md 文件，通过 /skillName 调用，保证一致性并节省 token。Claude 可根据任务自动激活技能。",
            steps: [
                TutorialStep(
                    title: "创建技能文件",
                    code: "# ~/.claude/skills/echo/SKILL.md\n---\nname: echo\ndescription: Echoes back the user input.\n---\nWrite back exactly what the user said.",
                    explanation: "在 ~/.claude/skills/ 或 .claude/skills/ 目录下创建 SKILL.md，YAML frontmatter 中 name 为斜杠命令名"
                ),
                TutorialStep(
                    title: "调用技能",
                    code: "/echo Hello Claude!",
                    explanation: "通过斜杠命令调用，或用自然语言让 Claude 自动匹配"
                )
            ],
            useCases: [
                "代码审查技能：统一审查标准和输出格式",
                "重构技能：按固定步骤执行代码重构",
                "文档生成：按模板自动生成文档"
            ],
            tips: [
                "支持 $ARGUMENTS 占位符接收参数",
                "原 .claude/commands/ 文件自动转换为技能",
                "技能只在需要时加载，不影响日常 token 消耗"
            ]
        ),
        Tutorial(
            title: "MCP：模型上下文协议",
            category: .mcp,
            summary: "将 Claude 连接到数据库、API 和外部工具的开放协议",
            concept: "MCP 是 AI 领域的「USB-C 接口」。一个标准协议，数百种连接器。安装 MCP 服务器后，Claude 可查询 Postgres 数据库、读取 GitHub Issues、创建 PR——使用真实数据而非凭空编造。",
            steps: [
                TutorialStep(
                    title: "添加 MCP 服务器",
                    code: "claude mcp add --transport http github https://mcp.github.com/mcp \\\n  --header \"Authorization: Bearer $GITHUB_TOKEN\"",
                    explanation: "通过命令行添加远程 MCP 服务器"
                ),
                TutorialStep(
                    title: "使用自然语言调用",
                    code: "\"从 Jira 获取最近的 Bug 报告\"\n\n/mcp          # 列出已连接的服务器\n/mcp status   # 查看连接状态",
                    explanation: "配置完成后无需显式调用，自然语言即可触发对应工具"
                )
            ],
            useCases: [
                "连接 GitHub：自动创建 Issue、PR、代码审查",
                "连接数据库：查询真实数据辅助开发决策",
                "连接 Jira/Linear：自动同步任务状态"
            ],
            tips: [
                "MCP 生态已有数千个服务器",
                "被 OpenAI、Google、Microsoft 共同采用",
                "支持 HTTP 和 stdio 两种传输方式"
            ]
        ),
        Tutorial(
            title: "Sub-agents：子智能体",
            category: .subagents,
            summary: "拥有独立上下文窗口的微型智能体，专注处理特定任务",
            concept: "子智能体通过启动独立的 AI 实例解决上下文污染问题。每个子智能体有自己的系统提示词、工具权限，甚至可使用不同模型。支持并行处理，主会话保持专注。",
            steps: [
                TutorialStep(
                    title: "创建子智能体",
                    code: "# ~/.claude/agents/code-reviewer.md\n---\nname: code-reviewer\ndescription: Reviews code for style and bugs.\n---\nYou are an assistant that reads code diffs and reports issues.\nFocus on maintainability.",
                    explanation: "在 ~/.claude/agents/ 下创建 Markdown 文件定义子智能体"
                ),
                TutorialStep(
                    title: "调用子智能体",
                    code: "\"使用 code-reviewer 智能体检查最新的提交\"\n\n/agents    # 交互式管理菜单",
                    explanation: "通过自然语言或交互菜单调用，Claude 也会根据描述自动委派"
                )
            ],
            useCases: [
                "代码审查：独立审查员专注代码质量",
                "探索代码库：搜索大型代码库的结构",
                "安全审计：专门的安全分析智能体"
            ],
            tips: [
                "子智能体不能再生成子智能体，避免无限递归",
                "可通过 frontmatter 自定义模型、工具、权限",
                "与 Agent Teams 的区别：子智能体向上级汇报，不能互相通信"
            ]
        ),
        Tutorial(
            title: "Agent Teams：智能体团队",
            category: .agentTeams,
            summary: "多个独立 Claude 会话并行协作的「作战室」",
            concept: "Agent Teams 于 2026 年 2 月发布。多个 Claude 组成协作小组，一个担任组长，其余为组员。可直接相互交流，从共享任务列表自主认领任务，甚至相互质疑。官方演示中 16 个智能体用 Rust 构建了 10 万行 C 编译器。",
            steps: [
                TutorialStep(
                    title: "启用 Agent Teams",
                    code: "export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1\nclaude",
                    explanation: "设置环境变量启用实验性团队功能"
                ),
                TutorialStep(
                    title: "创建团队",
                    code: "\"创建一个包含 3 个智能体的团队：\n安全分析师、性能工程师、测试工程师。\n任务：审查支付模块\"\n\nShift+T           # 切换团队视图\nShift+↑/↓         # 切换团队成员\nCtrl+T            # 共享任务列表",
                    explanation: "通过提示词或快捷键创建和管理团队"
                )
            ],
            useCases: [
                "大规模代码审查：多个角色并行审查",
                "多模块并行开发：各智能体负责不同模块",
                "交叉验证：智能体之间互相验证结果"
            ],
            tips: [
                "令牌消耗远大于单个会话，按需使用",
                "每个团队成员运行在独立 tmux 窗格中",
                "团队成员继承组长的权限和 MCP 连接"
            ]
        ),
        Tutorial(
            title: "Hooks：生命周期钩子",
            category: .hooks,
            summary: "确定性护栏脚本，在工具调用前后自动触发",
            concept: "Hooks 与 AI 无关，是确定性控制。在 Claude 写入文件后自动 lint，在 rm -rf 执行前拦截，完成任务时发送 Slack 通知。类似 Git Hooks 但专为 Claude Code 设计。",
            steps: [
                TutorialStep(
                    title: "配置 Hook",
                    code: "// settings.json\n{\n  \"hooks\": {\n    \"PostToolUse\": [{\n      \"matcher\": \"Write\",\n      \"hooks\": [{\n        \"type\": \"command\",\n        \"command\": \"npm run lint\"\n      }]\n    }]\n  }\n}",
                    explanation: "在 settings.json 中配置，或使用 /hooks 交互式设置"
                )
            ],
            useCases: [
                "写入后自动 lint：每次文件修改后自动检查代码质量",
                "执行前拦截：阻止危险命令如 rm -rf",
                "通知集成：任务完成时发送 Slack/钉钉通知"
            ],
            tips: [
                "Hook 完全自动触发，无需手动调用",
                "支持 PreToolUse / PostToolUse / SessionStart 等事件",
                "可匹配特定工具名（如只对 Write 工具触发）"
            ]
        ),
        Tutorial(
            title: "Plugins：插件系统",
            category: .plugins,
            summary: "将技能、智能体、钩子和 MCP 打包为可分发的插件",
            concept: "插件解决「在我这能运行」的问题。将所有配置打包成一个带有清单文件的插件，一条安装命令，团队成员拥有相同的工具配置。支持版本管理和市场分享。",
            steps: [
                TutorialStep(
                    title: "安装插件",
                    code: "claude plugin add --path ./my-plugin   # 本地安装\nclaude plugin install my-plugin        # 从市场安装\n/my-plugin:hello                       # 命名空间调用",
                    explanation: "安装后所有组件自动激活，通过命名空间避免冲突"
                )
            ],
            useCases: [
                "团队配置同步：统一团队的工具和技能配置",
                "开源分享：将最佳实践打包分享给社区",
                "企业标准化：企业级安全和规范插件"
            ],
            tips: [
                "技能命名空间格式：/pluginName:skillName",
                "优先级：企业级 > 用户级 > 项目级 > 插件级",
                "内置版本管理，支持更新和回滚"
            ]
        ),
        Tutorial(
            title: "CI/CD 集成方案",
            category: .cicd,
            summary: "将 Claude Code 集成到自动化流水线中",
            concept: "通过 -p 参数和 --output-format 标志，Claude Code 可无缝集成到 CI/CD 流水线中，实现自动化代码修复、文档生成和 PR 审查。",
            steps: [
                TutorialStep(
                    title: "自动化代码修复",
                    code: "claude -p \"fix all TypeScript errors in src/\" \\\n  --output-format markdown > report.md",
                    explanation: "单次执行模式，输出结构化报告"
                ),
                TutorialStep(
                    title: "生成 Changelog",
                    code: "claude -p \"generate changelog from recent commits\" \\\n  --output-format markdown > CHANGELOG.md",
                    explanation: "自动从提交历史生成变更日志"
                ),
                TutorialStep(
                    title: "自动化 PR 审查",
                    code: "claude -p \"review this PR for security issues\" \\\n  --add $(git diff --name-only main)",
                    explanation: "审查 PR 中的安全漏洞"
                )
            ],
            useCases: [
                "代码质量门禁：PR 提交时自动审查",
                "自动文档生成：每次发版自动更新 API 文档",
                "安全扫描：自动检测代码中的安全隐患"
            ],
            tips: [
                "使用 --output-format json 便于脚本解析",
                "CI 中可使用 --dangerously-skip-permissions（需评估风险）",
                "配合 GitHub Actions 可实现全自动流水线"
            ]
        ),
        Tutorial(
            title: "CLAUDE.md 最佳实践",
            category: .bestPractices,
            summary: "项目级配置的最佳实践和团队协作技巧",
            concept: "CLAUDE.md 是 Claude Code 的项目配置文件，定义项目规则、编码风格和上下文信息。分为项目级（.claude/CLAUDE.md）和用户级（~/.claude/CLAUDE.md），确保团队成员获得一致的 AI 辅助体验。",
            steps: [
                TutorialStep(
                    title: "初始化配置",
                    code: "/init    # 在当前目录生成 CLAUDE.md",
                    explanation: "自动分析项目结构并生成初始配置"
                ),
                TutorialStep(
                    title: "配置规则示例",
                    code: "# CLAUDE.md\n\n## 项目规则\n- 使用 Swift 5.7+ 特性\n- 遵循 MVVM 架构\n- 所有公共 API 必须有文档注释\n\n## 编码风格\n- 4 空格缩进\n- 使用 SwiftUI 而非 UIKit\n- 优先使用 async/await",
                    explanation: "定义项目规则让 Claude 遵循"
                )
            ],
            useCases: [
                "团队规范：统一编码风格和架构决策",
                "项目上下文：帮助 Claude 理解项目结构",
                "安全约束：限制 Claude 的操作范围"
            ],
            tips: [
                "频繁使用 /clear 避免上下文污染",
                "只添加当前任务相关的文件",
                "使用 --model haiku 处理简单任务以节省费用",
                "重大重构前先创建 checkpoint"
            ]
        )
    ]
}
