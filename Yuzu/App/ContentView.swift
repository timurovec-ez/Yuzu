import SwiftUI

public struct ContentView: View {
    @StateObject private var appState = AppState.shared
    @State private var selectedTab: MainTab = .home
    
    public init() {}
    
    public var body: some View {
        ZStack(alignment: .bottom) {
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
    }
}

