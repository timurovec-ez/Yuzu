import SwiftUI

public struct RoutingRulesView: View {
    @ObservedObject var appState: AppState
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            List {
                Section(header: Text("Smart Routing Policies")) {
                    ForEach(appState.routingRules) { rule in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(colorForAction(rule.action).opacity(0.12))
                                    .frame(width: 32, height: 32)
                                Image(systemName: rule.type.icon)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(colorForAction(rule.action))
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(rule.payload)
                                    .font(.system(size: 14, weight: .semibold))
                                Text(rule.type.rawValue)
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Text(rule.action.rawValue)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(colorForAction(rule.action))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(colorForAction(rule.action).opacity(0.12))
                                .cornerRadius(8)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Routing Rules")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func colorForAction(_ action: RoutingAction) -> Color {
        switch action {
        case .proxy: return IyokanTheme.primaryOrange
        case .direct: return IyokanTheme.successGreen
        case .reject: return IyokanTheme.dangerRed
        }
    }
}
