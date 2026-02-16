import SwiftUI

struct GPUMonitorView: View {
    let usage: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "video.display.fill")
                    .font(.system(size: 8))
                    .foregroundColor(HUDStyle.gpuColor)

                Text("GPU")
                    .font(HUDStyle.labelFont)
                    .foregroundColor(HUDStyle.secondaryTextColor)

                Spacer()

                Text(String(format: "%.0f%%", usage))
                    .font(HUDStyle.valueFont)
                    .foregroundColor(HUDStyle.gpuColor)
            }

            HUDProgressBar(value: usage, color: HUDStyle.gpuColor)
        }
        .hudCardStyle()
    }
}
