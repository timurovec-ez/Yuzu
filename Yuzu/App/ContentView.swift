import SwiftUI

public struct ContentView: View {
    @StateObject private var appState = AppState.shared
    @ObservedObject private var theme = ThemeManager.shared
    @State private var selectedTab: MainTab = .home
    @Environment(\.colorScheme) var colorScheme
    
    public init() {}
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return ZStack(alignment: .bottom) {
            // Main Content Screens
            Group {
                switch selectedTab {
                case .home:
                    HomeView(appState: appState, selectedTab: $selectedTab)
                case .nodes:
                    NodesView(appState: appState)
                case .rules:
                    RoutingRulesView(appState: appState)
                case .logs:
                    ConnectionsView(appState: appState)
                case .settings:
                    SettingsView(appState: appState)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Material 3 Bottom Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .edgesIgnoringSafeArea(.bottom)
        .preferredColorScheme(theme.darkMode.preferredColorScheme)
        .accentColor(t.primary)
    }
}

