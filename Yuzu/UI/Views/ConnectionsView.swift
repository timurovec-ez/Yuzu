import SwiftUI

public struct ConnectionsView: View {
    @ObservedObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            ZStack {
                (colorScheme == .dark ? YuzuTheme.canvasDark : YuzuTheme.canvasLight)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Summary Telemetry Bar
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(appState.activeConnections.count) активных сокетов")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.primary)
                            Text("Реальная телеметрия ядра Citrus")
                                .font(.system(size: 12))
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
                            Text("Закрыть все")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(YuzuTheme.dangerRed)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(YuzuTheme.dangerRed.opacity(0.12))
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    
                    if appState.activeConnections.isEmpty {
                        VStack(spacing: 12) {
                            Spacer()
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary.opacity(0.6))
                            Text("Нет активных сокетов")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.secondary)
                            Text("Когда трафик проходит через туннель, в этом списке в реальном времени отображаются целевые адреса и правила маршрутизации.")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            Spacer()
                        }
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 8) {
                                ForEach(appState.activeConnections) { conn in
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Text(conn.host)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.primary)
                                                .lineLimit(1)
                                            
                                            Spacer()
                                            
                                            Text(":\(conn.port)")
                                                .font(.system(size: 12, design: .monospaced))
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        HStack(spacing: 8) {
                                            Label(conn.rule, systemImage: "arrow.triangle.branch")
                                                .font(.system(size: 11, weight: .medium))
                                                .foregroundColor(.secondary)
                                            
                                            Text("•")
                                                .foregroundColor(.secondary)
                                            
                                            Text(conn.outbound)
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(YuzuTheme.primaryYuzu)
                                            
                                            Spacer()
                                            
                                            Text("↓ \(ByteCountFormatter.string(fromByteCount: conn.downloadBytes, countStyle: .file))")
                                                .font(.system(size: 11, design: .monospaced))
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(14)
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
            }
            .navigationTitle("Активность соединений")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
