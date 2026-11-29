import SwiftUI

public struct NodeCard: View {
    public let node: ProxyNode
    public let isSelected: Bool
    public let onSelect: () -> Void
    public let onTestLatency: () -> Void
    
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
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Flag or Protocol icon
                Text(node.flagEmoji)
                    .font(.system(size: 26))
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(node.name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        Text(node.type.displayName)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(IyokanTheme.primaryOrange)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(IyokanTheme.primaryOrange.opacity(0.12))
                            .cornerRadius(6)
                    }
                    
                    Text("\(node.server):\(node.port)")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Latency Badge & Action
                Button(action: onTestLatency) {
                    LatencyBadge(latency: node.latency, isTesting: node.isTesting)
                }
                .buttonStyle(BorderlessButtonStyle())
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(IyokanTheme.primaryOrange)
                        .font(.system(size: 18))
                }
            }
            .padding(14)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(IyokanTheme.primaryOrange, lineWidth: 1.5)
                            .background(IyokanTheme.primaryOrange.opacity(0.06))
                    }
                }
            )
            .iyokanCard(elevation: 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
