import SwiftUI

public enum MainTab: Int, CaseIterable {
    case home = 0
    case subscriptions = 1
    case rules = 2
    case settings = 3
    
    public var title: String {
        switch self {
        case .home: return "Главная"
        case .subscriptions: return "Подписки"
        case .rules: return "Правила"
        case .settings: return "Настройки"
        }
    }
    
    public var icon: String {
        switch self {
        case .home: return "bolt.fill"
        case .subscriptions: return "list.bullet.rectangle.portrait"
        case .rules: return "arrow.triangle.branch"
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
        return HStack(spacing: 4) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                let isSelected = (selectedTab == tab)
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16, weight: isSelected ? .semibold : .medium))
                        
                        if isSelected {
                            Text(tab.title)
                                .font(.system(size: 13, weight: .semibold))
                                .lineLimit(1)
                        }
                    }
                    .foregroundColor(isSelected ? t.onSecondaryContainer : t.onSurfaceVariant)
                    .padding(.horizontal, isSelected ? 16 : 12)
                    .padding(.vertical, 11)
                    .frame(maxWidth: isSelected ? .infinity : nil)
                    .background(
                        Capsule()
                            .fill(isSelected ? t.secondaryContainer : Color.clear)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .frame(maxWidth: isSelected ? nil : .infinity)
            }
        }
        .padding(6)
        .background(
            Capsule()
                .fill(t.surfaceContainer)
                .overlay(
                    Capsule()
                        .stroke(t.outlineVariant.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08), radius: 14, x: 0, y: 6)
        )
        .padding(.horizontal, 18)
        .padding(.bottom, 22)
    }
}
