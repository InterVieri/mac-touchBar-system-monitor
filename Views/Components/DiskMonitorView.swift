import SwiftUI

struct DiskMonitorView: View {
    let used: UInt64
    let total: UInt64

    private var usagePercentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100.0
    }

    private var usedString: String {
        let gb = Double(used) / 1_000_000_000.0
        return String(format: "%.0fGB", gb)
    }

    private var totalString: String {
        let gb = Double(total) / 1_000_000_000.0
        return String(format: "%.0fGB", gb)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "internaldrive.fill")
                    .font(.system(size: 8))
                    .foregroundColor(HUDStyle.diskColor)

                Text("DISK")
                    .font(HUDStyle.labelFont)
                    .foregroundColor(HUDStyle.secondaryTextColor)

                Spacer()

                Text(String(format: "%.0f%%", usagePercentage))
                    .font(HUDStyle.valueFont)
                    .foregroundColor(HUDStyle.diskColor)
            }

            HUDProgressBar(value: usagePercentage, color: HUDStyle.diskColor)

            Text("\(usedString) / \(totalString)")
                .font(.system(size: 7, design: .monospaced))
                .foregroundColor(HUDStyle.secondaryTextColor)
        }
        .hudCardStyle()
    }
}
