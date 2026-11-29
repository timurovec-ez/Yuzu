import SwiftUI

public struct ConnectionsView: View {
    @ObservedObject var appState: AppState
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Summary bar
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(appState.activeConnections.count) Active Sockets")
                            .font(.system(size: 14, weight: .bold))
                        Text("Real-time Citrus core routing telemetry")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        Task {
                            try? await CitrusBridge.shared.closeAllConnections()
                            await MainActor.run {
                                appState.activeConnections.removeAll()
                            }
                        }
                    }) {
                        Text("Close All")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(IyokanTheme.dangerRed)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(IyokanTheme.dangerRed.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.06))
                
                List {
                    ForEach(appState.activeConnections) { conn in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(conn.host)
                                    .font(.system(size: 14, weight: .semibold))
                                    .lineLimit(1)
                                
                                Spacer()
                                
                                Text(":\(conn.port)")
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack(spacing: 8) {
                                Label(conn.rule, systemImage: "arrow.triangle.branch")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.secondary)
                                
                                Text("•")
                                    .foregroundColor(.secondary)
                                
                                Text(conn.outbound)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(IyokanTheme.primaryOrange)
                                
                                Spacer()
                                
                                Text("↓ \(ByteCountFormatter.string(fromByteCount: conn.downloadBytes, countStyle: .file))")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Connections Activity")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
