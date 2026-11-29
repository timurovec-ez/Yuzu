import SwiftUI

public struct SpeedStatCard: View {
    @ObservedObject var speed: SpeedMonitor
    
    public init(speed: SpeedMonitor) {
        self.speed = speed
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // Download Speed
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(YuzuTheme.successGreen.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: "arrow.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(YuzuTheme.successGreen)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Download")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    Text(speed.formattedDownloadSpeed)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .yuzuCard(elevation: 12)
            
            // Upload Speed
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(YuzuTheme.primaryYuzu.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: "arrow.up")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(YuzuTheme.primaryYuzu)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Upload")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    Text(speed.formattedUploadSpeed)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .yuzuCard(elevation: 12)
        }
    }
}

