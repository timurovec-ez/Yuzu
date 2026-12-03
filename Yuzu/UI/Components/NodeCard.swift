import SwiftUI

public struct NodeCard: View {
    public let node: ProxyNode
    public let isSelected: Bool
    public let onSelect: () -> Void
    public let onTestLatency: () -> Void
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.colorScheme) var colorScheme
    
    public init(
        node: ProxyNode,
        isSelected: Bool = false,
        onSelect: @escaping () -> Void = {},
        onTestLatency: @escaping () -> Void = {}
    ) {
        self.node = node
        self.isSelected = isSelected
        self.onSelect = onSelect
        self.onTestLatency = onTestLatency
    }
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onSelect()
        }) {
            HStack(spacing: 12) {
                // Mikan Flag Circle with Corner Checkmark
                ZStack(alignment: .bottomTrailing) {
                    Text(node.flagEmoji)
                        .font(.system(size: 20))
                        .frame(width: 38, height: 38)
                        .background(t.surfaceContainerHigh)
                        .clipShape(Circle())
                    
                    if isSelected {
                        Circle()
                            .fill(t.primary)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 7, weight: .black))
                                    .foregroundColor(t.onPrimary)
                            )
                            .offset(x: 2, y: 2)
                    }
                }
                
                // Node Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(node.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(t.onSurface)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 6) {
                        Text(node.type.displayName.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(t.onSecondaryContainer)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(t.secondaryContainer)
                            .cornerRadius(6)
                        
                        Text("\(node.server):\(node.port)")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(t.onSurfaceVariant)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                // Mikan Latency Capsule
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onTestLatency()
                }) {
                    HStack(spacing: 5) {
                        if node.isTesting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: t.primary))
                                .scaleEffect(0.6)
                        } else {
                            Circle()
                                .fill(latencyColor)
                                .frame(width: 7, height: 7)
                            
                            Text(latencyString)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundColor(latencyColor)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(t.surfaceContainerHigh)
                    .cornerRadius(12)
                }
                .buttonStyle(BorderlessButtonStyle())
            }
            .padding(14)
            .background(isSelected ? t.primaryContainer.opacity(0.45) : t.surfaceContainer)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? t.primary : t.outlineVariant.opacity(0.35), lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var latencyString: String {
        guard let delay = node.latency else { return "-- мс" }
        if delay < 0 { return "таймаут" }
        return "\(delay) мс"
    }
    
    private var latencyColor: Color {
        guard let delay = node.latency else { return .secondary }
        if delay < 0 { return YuzuTheme.dangerRed }
        if delay < 150 { return YuzuTheme.successGreen }
        if delay < 300 { return YuzuTheme.warningAmber }
        return YuzuTheme.dangerRed
    }
}
