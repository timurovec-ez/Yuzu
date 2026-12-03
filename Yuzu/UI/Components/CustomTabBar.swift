import SwiftUI

public enum MainTab: Int, CaseIterable {
    case home = 0
    case nodes = 1
    case rules = 2
    case logs = 3
    case settings = 4
    
    public var title: String {
        switch self {
        case .home: return "Главная"
        case .nodes: return "Серверы"
        case .rules: return "Маршруты"
        case .logs: return "Журнал"
        case .settings: return "Настройки"
        }
    }
    
    public var icon: String {
        switch self {
        case .home: return "house.fill"
        case .nodes: return "server.rack"
        case .rules: return "arrow.triangle.branch"
        case .logs: return "waveform.path.ecg"
        case .settings: return "gearshape.fill"
        }
    }
}

public struct CustomTabBar: View {
    @Binding public var selectedTab: MainTab
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.colorScheme) var colorScheme
    
    public init(selectedTab: Binding<MainTab>) {
        self._selectedTab = selectedTab
    }
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return HStack {
            ForEach(MainTab.allCases, id: \.self) { tab in
                let isSelected = (selectedTab == tab)
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        ZStack {
                            Capsule()
                                .fill(isSelected ? t.secondaryContainer : Color.clear)
                                .frame(width: 56, height: 30)
                            
                            Image(systemName: tab.icon)
                                .font(.system(size: 17, weight: isSelected ? .semibold : .medium))
                                .foregroundColor(isSelected ? t.onSecondaryContainer : t.onSurfaceVariant)
                        }
                        
                        Text(tab.title)
                            .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                            .foregroundColor(isSelected ? t.onSurface : t.onSurfaceVariant)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 26)
        .background(
            t.surfaceContainer
                .overlay(
                    Rectangle()
                        .frame(height: 0.5)
                        .foregroundColor(t.outlineVariant.opacity(0.4)),
                    alignment: .top
                )
        )
    }
}
