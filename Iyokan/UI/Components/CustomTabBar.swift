import SwiftUI

public enum MainTab: Int, CaseIterable {
    case home = 0
    case nodes = 1
    case rules = 2
    case logs = 3
    case settings = 4
    
    public var title: String {
        switch self {
        case .home: return "Dashboard"
        case .nodes: return "Nodes"
        case .rules: return "Rules"
        case .logs: return "Activity"
        case .settings: return "Settings"
        }
    }
    
    public var icon: String {
        switch self {
        case .home: return "shield.lefthalf.filled"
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
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: selectedTab == tab ? 20 : 18, weight: selectedTab == tab ? .bold : .medium))
                            .foregroundColor(selectedTab == tab ? IyokanTheme.primaryOrange : .secondary)
                        
                        Text(tab.title)
                            .font(.system(size: 10, weight: selectedTab == tab ? .bold : .medium))
                            .foregroundColor(selectedTab == tab ? IyokanTheme.primaryOrange : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 24)
        .background(
            (colorScheme == .dark ? IyokanTheme.cardSurfaceDark : Color.white)
                .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: -4)
        )
    }
}
