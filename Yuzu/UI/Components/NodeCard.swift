import SwiftUI

public struct NodeCard: View {
    public let node: ProxyNode
    public let isSelected: Bool
    public let onSelect: () -> Void
    public let onTestLatency: () -> Void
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
    
    private var cardBackground: Color {
        if colorScheme == .dark {
            return isSelected ? YuzuTheme.primaryYuzu.opacity(0.12) : YuzuTheme.cardSurfaceDark
        } else {
            return isSelected ? YuzuTheme.primaryYuzu.opacity(0.08) : Color.white
        }
    }
    
    private var cardBorderColor: Color {
        if isSelected {
            return YuzuTheme.primaryYuzu
        } else {
            return colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight
        }
    }
    
    public var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onSelect()
        }) {
            HStack(spacing: 12) {
                // Mikan Flag Circle with Corner Checkmark (proxy_flag_card)
                ZStack(alignment: .bottomTrailing) {
                    Text(node.flagEmoji)
                        .font(.system(size: 20))
                        .frame(width: 38, height: 38)
                        .background(colorScheme == .dark ? YuzuTheme.cardSurfaceElevated : Color.gray.opacity(0.1))
                        .clipShape(Circle())
                    
                    if isSelected {
                        Circle()
                            .fill(YuzuTheme.primaryYuzu)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 7, weight: .black))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 2, y: 2)
                    }
                }
                
                // Node Info (proxy_title & badges)
                VStack(alignment: .leading, spacing: 4) {
                    Text(node.name)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 6) {
                        // Protocol Badge (e.g. VLESS, VMESS, TROJAN)
                        Text(node.type.displayName.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(YuzuTheme.primaryYuzu)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(YuzuTheme.primaryYuzu.opacity(0.12))
                            .cornerRadius(6)
                        
                        // Server address subtitle
                        Text("\(node.server):\(node.port)")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                // Mikan Latency Capsule (latency_capsule & latency_pill)
                Button(action: {
                    UIImpactFeedbackGenerator(style: .selection).impactOccurred()
                    onTestLatency()
                }) {
                    HStack(spacing: 5) {
                        if node.isTesting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: YuzuTheme.primaryYuzu))
                                .scaleEffect(0.6)
                        } else {
                            Circle()
                                .fill(latencyColor)
                                .frame(width: 7, height: 7)
                            
                            Text(latencyString)
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(latencyColor)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(latencyColor.opacity(0.12))
                    .cornerRadius(12)
                }
                .buttonStyle(BorderlessButtonStyle())
            }
            .padding(14)
            .background(cardBackground)
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(cardBorderColor, lineWidth: isSelected ? 1.5 : 1)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.03), radius: 6, x: 0, y: 2)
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
