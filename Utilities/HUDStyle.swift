import SwiftUI

struct HUDStyle {
    // MARK: - Colors
    static let cpuColor = Color(red: 0.0, green: 1.0, blue: 1.0)
    static let memoryColor = Color(red: 0.0, green: 1.0, blue: 0.0)
    static let gpuColor = Color(red: 1.0, green: 0.53, blue: 0.0)
    static let diskColor = Color(red: 1.0, green: 0.0, blue: 1.0)
    static let networkColor = Color(red: 1.0, green: 1.0, blue: 0.0)

    // 超透明背景
    static let backgroundColor = Color(red: 0.0, green: 0.0, blue: 0.0, opacity: 0.25)
    static let cardBackgroundColor = Color.clear

    // 文字颜色
    static let primaryTextColor = Color.white.opacity(0.95)
    static let secondaryTextColor = Color.white.opacity(0.6)

    // 更小的字体
    static let labelFont = Font.system(size: 8, weight: .medium, design: .monospaced)
    static let valueFont = Font.system(size: 10, weight: .bold, design: .monospaced)
    static let titleFont = Font.system(size: 11, weight: .bold, design: .monospaced)

    // 更紧凑的尺寸
    static let cornerRadius: CGFloat = 8
    static let padding: CGFloat = 8
    static let spacing: CGFloat = 4
    static let progressBarHeight: CGFloat = 3
}

extension View {
    func hudCardStyle() -> some View {
        self
            .padding(HUDStyle.padding)
            .background(
                RoundedRectangle(cornerRadius: HUDStyle.cornerRadius)
                    .fill(HUDStyle.cardBackgroundColor)
            )
    }

    func neonGlow(color: Color, intensity: Double = 0.6) -> some View {
        self
            .shadow(color: color.opacity(intensity * 0.5), radius: 4, x: 0, y: 0)
    }
}

struct HUDProgressBar: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.white.opacity(0.08))

                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [color.opacity(0.5), color]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * (value / 100.0))
                    .animation(.easeInOut(duration: 0.3), value: value)
            }
            .frame(height: HUDStyle.progressBarHeight)
        }
        .frame(height: HUDStyle.progressBarHeight)
    }
}

func usageColor(for percentage: Double) -> Color {
    if percentage < 50 {
        return Color(red: 0.0, green: 1.0, blue: 0.5)
    } else if percentage < 75 {
        return Color(red: 1.0, green: 0.8, blue: 0.0)
    } else {
        return Color(red: 1.0, green: 0.3, blue: 0.3)
    }
}
