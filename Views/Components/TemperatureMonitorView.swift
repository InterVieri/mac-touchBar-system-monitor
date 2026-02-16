import SwiftUI

struct TemperatureMonitorView: View {
    let temperature: Double?

    private func temperatureColor(_ temp: Double?) -> Color {
        guard let temp = temp else { return .gray }
        if temp < 50 {
            return .green
        } else if temp < 70 {
            return .yellow
        } else if temp < 85 {
            return .orange
        } else {
            return .red
        }
    }

    private func temperatureIcon(_ temp: Double?) -> String {
        guard let temp = temp else { return "thermometer" }
        if temp < 50 {
            return "thermometer.low"
        } else if temp < 70 {
            return "thermometer"
        } else if temp < 85 {
            return "thermometer.medium"
        } else {
            return "thermometer.high"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: temperatureIcon(temperature))
                    .font(.system(size: 8))
                    .foregroundColor(temperatureColor(temperature))

                Text("TEMP")
                    .font(HUDStyle.labelFont)
                    .foregroundColor(HUDStyle.secondaryTextColor)

                Spacer()

                if let temp = temperature {
                    Text(String(format: "%.0f°C", temp))
                        .font(HUDStyle.valueFont)
                        .foregroundColor(temperatureColor(temp))
                } else {
                    Text("--")
                        .font(HUDStyle.valueFont)
                        .foregroundColor(.gray)
                }
            }

            // 温度条
            if let temp = temperature {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(Color.white.opacity(0.08))

                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.green,
                                        Color.yellow,
                                        Color.orange,
                                        Color.red
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * min(max((temp - 30) / 70.0, 0), 1))
                    }
                    .frame(height: HUDStyle.progressBarHeight)
                }
                .frame(height: HUDStyle.progressBarHeight)
            }
        }
        .hudCardStyle()
    }
}
