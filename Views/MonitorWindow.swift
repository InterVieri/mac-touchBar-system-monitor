import SwiftUI

struct MonitorWindow: View {
    @StateObject private var statsTimer = StatsUpdateTimer()
    @State private var isHovering = false

    var body: some View {
        VStack(spacing: 0) {
            // Stats content
            VStack(spacing: HUDStyle.spacing) {
                CPUMonitorView(usage: statsTimer.systemStats.cpuUsage)
                MemoryMonitorView(
                    used: statsTimer.systemStats.memoryUsed,
                    total: statsTimer.systemStats.memoryTotal
                )
                GPUMonitorView(usage: statsTimer.systemStats.gpuUsage)
                TemperatureMonitorView(temperature: statsTimer.systemStats.temperature)
                DiskMonitorView(
                    used: statsTimer.systemStats.diskUsed,
                    total: statsTimer.systemStats.diskTotal
                )
                NetworkMonitorView(
                    upload: statsTimer.systemStats.networkUpload,
                    download: statsTimer.systemStats.networkDownload
                )
            }
            .padding(HUDStyle.padding)
        }
        .frame(width: 180)
        .background(
            RoundedRectangle(cornerRadius: HUDStyle.cornerRadius)
                .fill(HUDStyle.backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: HUDStyle.cornerRadius)
                        .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                )
        )
        .onHover { hovering in
            isHovering = hovering
        }
        .overlay(
            // Close button on hover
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
                    .position(x: 170, y: 10)
                }
            }
        )
    }
}
