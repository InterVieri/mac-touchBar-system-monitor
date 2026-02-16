import SwiftUI

struct MemoryMonitorView: View {
    let used: UInt64
    let total: UInt64

    private var usagePercentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100.0
    }

    private var usedString: String {
        let gb = Double(used) / 1_073_741_824.0
        return String(format: "%.1fGB", gb)
    }

    private var totalString: String {
        let gb = Double(total) / 1_073_741_824.0
        return String(format: "%.0fGB", gb)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "memorychip.fill")
                    .font(.system(size: 8))
                    .foregroundColor(HUDStyle.memoryColor)

                Text("MEM")
                    .font(HUDStyle.labelFont)
                    .foregroundColor(HUDStyle.secondaryTextColor)

                Spacer()

                Text(String(format: "%.0f%%", usagePercentage))
                    .font(HUDStyle.valueFont)
                    .foregroundColor(HUDStyle.memoryColor)
            }

            HUDProgressBar(value: usagePercentage, color: HUDStyle.memoryColor)

            Text("\(usedString) / \(totalString)")
                .font(.system(size: 7, design: .monospaced))
                .foregroundColor(HUDStyle.secondaryTextColor)
        }
        .hudCardStyle()
    }
}
