import SwiftUI

enum HelpTab: String, CaseIterable {
    case basic = "基础"
    case advanced = "进阶"

    var icon: String {
        switch self {
        case .basic: return "list.bullet.rectangle"
        case .advanced: return "graduationcap.fill"
        }
    }
}

struct HelpWindow: View {
    @State private var selectedTab: HelpTab = .basic
    @State private var isHovering = false

    var body: some View {
        VStack(spacing: 0) {
            header
            tabSelector
            tabContent
        }
        .frame(width: HelpStyle.windowWidth, height: HelpStyle.windowHeight)
        .background(
            RoundedRectangle(cornerRadius: HelpStyle.cornerRadius)
                .fill(HelpStyle.backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: HelpStyle.cornerRadius)
                        .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                )
        )
        .onHover { hovering in
            isHovering = hovering
        }
        .overlay(
            Group {
                if isHovering {
                    Button(action: {
                        NSApplication.shared.terminate(nil)
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white.opacity(0.5))
                            .padding(4)
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    .position(x: HelpStyle.windowWidth - 10, y: 10)
                }
            }
        )
    }

    @ViewBuilder
    private var header: some View {
        HStack(spacing: 6) {
            Image(systemName: "terminal.fill")
                .font(.system(size: 10))
                .foregroundColor(HelpStyle.accentColor)

            Text("Claude Code Help")
                .font(HelpStyle.titleFont)
                .foregroundColor(HelpStyle.primaryTextColor)

            Spacer()

            Text("v1.0")
                .font(HelpStyle.tagFont)
                .foregroundColor(HelpStyle.tertiaryTextColor)
        }
        .padding(.horizontal, HelpStyle.padding + 4)
        .padding(.top, HelpStyle.padding + 4)
        .padding(.bottom, HelpStyle.spacing)
    }

    @ViewBuilder
    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(HelpTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 8))
                        Text(tab.rawValue)
                            .font(HelpStyle.labelFont)
                    }
                    .foregroundColor(selectedTab == tab ? .black : HelpStyle.secondaryTextColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(selectedTab == tab ? HelpStyle.accentColor : Color.clear)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, HelpStyle.padding)
        .padding(.bottom, HelpStyle.sectionSpacing)
    }

    @ViewBuilder
    private var tabContent: some View {
        Group {
            switch selectedTab {
            case .basic:
                BasicHelpView()
            case .advanced:
                AdvancedHelpView()
            }
        }
    }
}
