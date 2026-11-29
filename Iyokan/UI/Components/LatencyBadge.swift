import SwiftUI

public struct LatencyBadge: View {
    public let latency: Int?
    public let isTesting: Bool
    
    public init(latency: Int?, isTesting: Bool = false) {
        self.latency = latency
        self.isTesting = isTesting
    }
    
    public var body: some View {
        HStack(spacing: 4) {
            if isTesting {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .secondary))
                    .scaleEffect(0.6)
                    .frame(width: 12, height: 12)
            } else if let ms = latency {
                Circle()
                    .fill(color(for: ms))
                    .frame(width: 6, height: 6)
                Text("\(ms) ms")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(color(for: ms))
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.5))
                    .frame(width: 6, height: 6)
                Text("Timeout")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(backgroundColor)
        .cornerRadius(8)
    }
    
    private func color(for ms: Int) -> Color {
        if ms < 100 {
            return IyokanTheme.successGreen
        } else if ms < 250 {
            return IyokanTheme.warningYellow
        } else {
            return IyokanTheme.dangerRed
        }
    }
    
    private var backgroundColor: Color {
        if let ms = latency {
            return color(for: ms).opacity(0.12)
        }
        return Color.gray.opacity(0.12)
    }
}
