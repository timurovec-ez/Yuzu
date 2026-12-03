import SwiftUI

public struct RoutingRulesView: View {
    @ObservedObject var appState: AppState
    @ObservedObject private var theme = ThemeManager.shared
    @State private var searchText = ""
    @State private var selectedFilter = 0 // 0: Все, 1: Прокси, 2: Прямой, 3: Сброс
    @Environment(\.colorScheme) var colorScheme
    
    private let filters = ["Все", "Прокси", "Прямой", "Сброс"]
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    var filteredRules: [RoutingRule] {
        var list = appState.routingRules
        if selectedFilter == 1 {
            list = list.filter { $0.action == .proxy }
        } else if selectedFilter == 2 {
            list = list.filter { $0.action == .direct }
        } else if selectedFilter == 3 {
            list = list.filter { $0.action == .reject }
        }
        
        if !searchText.isEmpty {
            list = list.filter {
                $0.payload.localizedCaseInsensitiveContains(searchText) ||
                $0.type.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        return list
    }
    
    public var body: some View {
        NavigationView {
            ZStack {
                theme.tokens(for: colorScheme).background
                    .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    // Routing Overview Card (design_routing_hub summary)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("ЭФФЕКТИВНЫЕ ПРАВИЛА")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.secondary)
                                    .tracking(0.5)
                                
                                Text("\(appState.routingRules.count) активных правил")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.primary)
                            }
                            
                            Spacer()
                            
                            Text(appState.tunnel.currentMode.title)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(YuzuTheme.primaryYuzu)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(YuzuTheme.primaryYuzu.opacity(0.12))
                                .cornerRadius(8)
                        }
                    }
                    .padding(16)
                    .yuzuCard(elevation: 18)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    // Filter Pills
                    HStack(spacing: 8) {
                        ForEach(0..<filters.count, id: \.self) { idx in
                            Button(action: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                    selectedFilter = idx
                                }
                            }) {
                                Text(filters[idx])
                                    .font(.system(size: 12, weight: selectedFilter == idx ? .bold : .medium))
                                    .foregroundColor(selectedFilter == idx ? .white : .primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        selectedFilter == idx ?
                                        YuzuTheme.primaryYuzu :
                                        (colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                                    )
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: selectedFilter == idx ? 0 : 1)
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Поиск доменов или IP-адресов...", text: $searchText)
                            .font(.system(size: 14))
                    }
                    .padding(10)
                    .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: 1)
                    )
                    .padding(.horizontal, 16)
                    
                    // Rules list
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(filteredRules) { rule in
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(colorForAction(rule.action).opacity(0.12))
                                            .frame(width: 36, height: 36)
                                        Image(systemName: rule.type.icon)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(colorForAction(rule.action))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(rule.payload)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.primary)
                                            .lineLimit(1)
                                        Text(rule.type.rawValue)
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text(actionTitleRu(rule.action))
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(colorForAction(rule.action))
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 4)
                                        .background(colorForAction(rule.action).opacity(0.12))
                                        .cornerRadius(8)
                                }
                                .padding(12)
                                .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationTitle("Маршрутизация")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func actionTitleRu(_ action: RoutingAction) -> String {
        switch action {
        case .proxy: return "ПРОКСИ"
        case .direct: return "ПРЯМОЙ"
        case .reject: return "СБРОС"
        }
    }
    
    private func colorForAction(_ action: RoutingAction) -> Color {
        switch action {
        case .proxy: return YuzuTheme.primaryYuzu
        case .direct: return YuzuTheme.successGreen
        case .reject: return YuzuTheme.dangerRed
        }
    }
}
