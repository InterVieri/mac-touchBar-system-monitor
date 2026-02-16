import SwiftUI

struct CPUMonitorView: View {
    let usage: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "cpu.fill")
                    .font(.system(size: 8))
                    .foregroundColor(HUDStyle.cpuColor)

                Text("CPU")
                    .font(HUDStyle.labelFont)
                    .foregroundColor(HUDStyle.secondaryTextColor)

                Spacer()

                Text(String(format: "%.0f%%", usage))
                    .font(HUDStyle.valueFont)
                    .foregroundColor(HUDStyle.cpuColor)
            }

            HUDProgressBar(value: usage, color: HUDStyle.cpuColor)
        }
        .hudCardStyle()
    }
}
