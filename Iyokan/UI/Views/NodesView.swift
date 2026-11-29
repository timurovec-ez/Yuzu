import SwiftUI

public struct NodesView: View {
    @ObservedObject var appState: AppState
    @State private var searchText = ""
    @State private var isTestingAll = false
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    var filteredNodes: [ProxyNode] {
        let all = appState.activeSubscription?.nodes ?? []
        if searchText.isEmpty {
            return all
        }
        return all.filter { $0.name.localizedCaseInsensitiveContains(searchText) || $0.server.localizedCaseInsensitiveContains(searchText) }
    }
    
    public var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                // Search & Ping All
                HStack(spacing: 10) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search nodes or countries...", text: $searchText)
                            .font(.system(size: 14))
                    }
                    .padding(10)
                    .background(Color.gray.opacity(0.12))
                    .cornerRadius(12)
                    
                    Button(action: {
                        isTestingAll = true
                        appState.testAllLatencies()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            isTestingAll = false
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.horizontal.fill")
                                .font(.system(size: 12))
                            Text("Ping All")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(IyokanTheme.primaryOrange)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // Nodes List
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filteredNodes) { node in
                            NodeCard(
                                node: node,
                                isSelected: appState.selectedNode?.id == node.id,
                                onSelect: {
                                    appState.selectNode(node)
                                },
                                onTestLatency: {
                                    Task {
                                        let delay = await LatencyTester.shared.testNode(node)
                                        await MainActor.run {
                                            if let idx = appState.activeSubscription?.nodes.firstIndex(where: { $0.id == node.id }) {
                                                appState.activeSubscription?.nodes[idx].latency = delay
                                            }
                                            if appState.selectedNode?.id == node.id {
                                                appState.selectedNode?.latency = delay
                                            }
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 90)
                }
            }
            .navigationTitle("Nodes & Proxies")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
