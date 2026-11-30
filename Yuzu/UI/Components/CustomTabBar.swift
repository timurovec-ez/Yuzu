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
    @Environment(\.colorScheme) var colorScheme
    
    public init(selectedTab: Binding<MainTab>) {
        self._selectedTab = selectedTab
    }
    
    public var body: some View {
        HStack {
            ForEach(MainTab.allCases, id: \.self) { tab in
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        ZStack {
                            if selectedTab == tab {
                                Capsule()
                                    .fill(YuzuTheme.primaryYuzu.opacity(0.16))
                                    .frame(width: 48, height: 28)
                            }
                            
                            Image(systemName: tab.icon)
                                .font(.system(size: 18, weight: selectedTab == tab ? .bold : .medium))
                                .foregroundColor(selectedTab == tab ? YuzuTheme.primaryYuzu : .secondary)
                        }
                        
                        Text(tab.title)
                            .font(.system(size: 11, weight: selectedTab == tab ? .bold : .medium))
                            .foregroundColor(selectedTab == tab ? YuzuTheme.primaryYuzu : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 28)
        .background(
            (colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight),
                    alignment: .top
                )
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.06), radius: 12, x: 0, y: -4)
        )
    }
}
