import SwiftUI

public struct HomeView: View {
    @ObservedObject var appState: AppState
    @Binding var selectedTab: MainTab
    @State private var showingSubSheet = false
    
    public init(appState: AppState, selectedTab: Binding<MainTab>) {
        self.appState = appState
        self._selectedTab = selectedTab
    }
    
    public var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Header Brand
                    HStack {
                        HStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(IyokanTheme.citrusGradient)
                                    .frame(width: 32, height: 32)
                                Image(systemName: "circle.grid.cross.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 0) {
                                Text(IyokanConstants.appName)
                                    .font(.system(size: 20, weight: .black, design: .rounded))
                                    .foregroundColor(IyokanTheme.primaryOrange)
                                Text(IyokanConstants.appSubTitle)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Button(action: { showingSubSheet = true }) {
                            Image(systemName: "folder.badge.gearshape")
                                .font(.system(size: 16))
                                .foregroundColor(.primary)
                                .padding(8)
                                .background(Color.gray.opacity(0.12))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
                    
                    // 1. Quota & Plan Card
                    TrafficRingCard(subscription: appState.activeSubscription)
                    
                    // 2. Main Connection Toggle Switch
                    ConnectionSwitchCard(
                        tunnel: appState.tunnel,
                        speed: appState.speed,
                        onToggle: {
                            appState.tunnel.toggleTunnel(
                                with: appState.selectedNode,
                                subscription: appState.activeSubscription
                            )
                        }
                    )
                    
                    // 3. Routing Mode Selector (Rule / Global / Direct)
                    ModeSelector(selectedMode: $appState.tunnel.currentMode) { mode in
                        appState.tunnel.setRoutingMode(mode)
                    }
                    
                    // 4. Live Speed Stats
                    SpeedStatCard(speed: appState.speed)
                    
                    // 5. Active Node Preview & Change
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Active Node")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Button("Change") {
                                selectedTab = .nodes
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(IyokanTheme.primaryOrange)
                        }
                        .padding(.horizontal, 4)
                        
                        if let node = appState.selectedNode {
                            NodeCard(
                                node: node,
                                isSelected: true,
                                onSelect: { selectedTab = .nodes },
                                onTestLatency: {
                                    Task {
                                        let delay = await LatencyTester.shared.testNode(node)
                                        await MainActor.run {
                                            appState.selectedNode?.latency = delay
                                        }
                                    }
                                }
                            )
                        } else {
                            Text("No node selected. Choose one in the Nodes tab.")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                                .padding(12)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 90) // tab bar spacing
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSubSheet) {
                SubscriptionsView(appState: appState)
            }
        }
    }
}
