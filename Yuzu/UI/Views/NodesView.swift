import SwiftUI

public struct NodesView: View {
    @ObservedObject var appState: AppState
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.presentationMode) var presentationMode
    @State private var searchText = ""
    @State private var selectedGroup = 0 // 0: Все, 1: Прокси, 2: Авто, 3: Запасные
    @State private var isTestingAll = false
    @Environment(\.colorScheme) var colorScheme
    
    private let groupTabs = ["Все", "Прокси", "Авто", "Запасные"]
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    var filteredNodes: [ProxyNode] {
        let all = appState.activeSubscription?.nodes ?? []
        var result = all
        
        // Group filtering
        if selectedGroup == 1 {
            result = result.filter { !$0.name.lowercased().contains("auto") && !$0.name.lowercased().contains("fallback") }
        } else if selectedGroup == 2 {
            result = result.filter { $0.name.lowercased().contains("auto") }
        } else if selectedGroup == 3 {
            result = result.filter { $0.name.lowercased().contains("fallback") }
        }
        
        // Search filtering
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.server.localizedCaseInsensitiveContains(searchText) ||
                $0.type.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
    }
    
    public var body: some View {
        NavigationView {
            ZStack {
                theme.tokens(for: colorScheme).background
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    // Group Segment Tabs (design_proxy_providers_editor)
                    HStack(spacing: 8) {
                        ForEach(0..<groupTabs.count, id: \.self) { idx in
                            Button(action: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                    selectedGroup = idx
                                }
                            }) {
                                Text(groupTabs[idx])
                                    .font(.system(size: 13, weight: selectedGroup == idx ? .bold : .medium))
                                    .foregroundColor(selectedGroup == idx ? .white : .primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        selectedGroup == idx ?
                                        YuzuTheme.primaryYuzu :
                                        (colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                                    )
                                    .cornerRadius(16)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: selectedGroup == idx ? 0 : 1)
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    // Search & Ping All Row
                    HStack(spacing: 10) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                            TextField("Поиск узлов или протоколов...", text: $searchText)
                                .font(.system(size: 14))
                        }
                        .padding(10)
                        .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: 1)
                        )
                        
                        Button(action: {
                            isTestingAll = true
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            appState.testAllLatencies()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                isTestingAll = false
                            }
                        }) {
                            HStack(spacing: 4) {
                                if isTestingAll {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.7)
                                } else {
                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: 12))
                                }
                                Text("Пинг")
                                    .font(.system(size: 13, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(YuzuTheme.primaryYuzu)
                            .cornerRadius(14)
                            .shadow(color: YuzuTheme.primaryYuzu.opacity(0.3), radius: 6, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Nodes List
                    if filteredNodes.isEmpty {
                        VStack(spacing: 12) {
                            Spacer()
                            Image(systemName: "network.slash")
                                .font(.system(size: 44))
                                .foregroundColor(.secondary)
                            Text("Узлы не найдены")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 8) {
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
                                                    let value = delay ?? -1
                                                    if let idx = appState.activeSubscription?.nodes.firstIndex(where: { $0.id == node.id }) {
                                                        appState.activeSubscription?.nodes[idx].latency = value
                                                    }
                                                    if appState.selectedNode?.id == node.id {
                                                        appState.selectedNode?.latency = value
                                                    }
                                                }
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 100)
                        }
                    }
                }
            }
            .navigationTitle("Серверы и прокси")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Готово") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}
