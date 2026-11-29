import SwiftUI

public struct ModeSelector: View {
    @Binding public var selectedMode: TunnelRoutingMode
    public let onSelect: (TunnelRoutingMode) -> Void
    
    public init(selectedMode: Binding<TunnelRoutingMode>, onSelect: @escaping (TunnelRoutingMode) -> Void) {
        self._selectedMode = selectedMode
        self.onSelect = onSelect
    }
    
    public var body: some View {
        HStack(spacing: 6) {
            ForEach(TunnelRoutingMode.allCases, id: \.self) { mode in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedMode = mode
                        onSelect(mode)
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 13, weight: .semibold))
                        Text(mode.title)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .foregroundColor(selectedMode == mode ? .white : .primary)
                    .background(
                        ZStack {
                            if selectedMode == mode {
                                Capsule()
                                    .fill(IyokanTheme.primaryOrange)
                                    .shadow(color: IyokanTheme.primaryOrange.opacity(0.3), radius: 6, x: 0, y: 3)
                            }
                        }
                    )
                }
            }
        }
        .padding(5)
        .background(Color.gray.opacity(0.12))
        .clipShape(Capsule())
    }
}
