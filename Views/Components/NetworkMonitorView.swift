import SwiftUI

struct NetworkMonitorView: View {
    let upload: Double
    let download: Double

    private func formatSpeed(_ kbps: Double) -> String {
        if kbps < 1024 {
            return String(format: "%.0fK", kbps)
        } else {
            return String(format: "%.1fM", kbps / 1024.0)
        }
    }

    private var totalActivity: Double {
        let total = upload + download
        return min(total / 50.0, 100.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "network.fill")
                    .font(.system(size: 8))
                    .foregroundColor(HUDStyle.networkColor)

                Text("NET")
                    .font(HUDStyle.labelFont)
                    .foregroundColor(HUDStyle.secondaryTextColor)

                Spacer()

                HStack(spacing: 6) {
                    HStack(spacing: 2) {
                        Image(systemName: "arrow.down.forward.fill")
                            .font(.system(size: 7))
                            .foregroundColor(HUDStyle.networkColor.opacity(0.8))

                        Text(formatSpeed(download))
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundColor(HUDStyle.networkColor)
                    }

                    HStack(spacing: 2) {
                        Image(systemName: "arrow.up.forward.fill")
                            .font(.system(size: 7))
                            .foregroundColor(HUDStyle.networkColor.opacity(0.8))

                        Text(formatSpeed(upload))
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundColor(HUDStyle.networkColor)
                    }
                }
            }

            HUDProgressBar(value: totalActivity, color: HUDStyle.networkColor)
        }
        .hudCardStyle()
    }
}
