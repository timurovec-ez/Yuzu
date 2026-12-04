import SwiftUI

public struct ConnectionsView: View {
    @ObservedObject var appState: AppState
    @ObservedObject private var logManager = LogManager.shared
    @ObservedObject private var theme = ThemeManager.shared
    @State private var selectedSegment = 0
    @State private var copiedLogs = false
    @Environment(\.colorScheme) var colorScheme
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            ZStack {
                theme.tokens(for: colorScheme).background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Picker("Режим", selection: $selectedSegment) {
                        Text("Логи (\(logManager.entries.count))").tag(0)
                        Text("Сокеты (\(appState.activeConnections.count))").tag(1)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                    
                    if selectedSegment == 0 {
                        logsTab
                    } else {
                        socketsTab
                    }
                }
            }
            .navigationTitle("Журнал и соединения")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                logManager.reload()
                appState.tunnel.fetchExtensionLogs()
            }
        }
    }
    
    private var logsTab: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button(action: {
                    logManager.reload()
                    appState.tunnel.fetchExtensionLogs()
                }) {
                    Label("Обновить", systemImage: "arrow.clockwise")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(YuzuTheme.primaryYuzu)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(YuzuTheme.primaryYuzu.opacity(0.12))
                        .cornerRadius(8)
                }
                
                Button(action: {
                    UIPasteboard.general.string = logManager.fullText
                    copiedLogs = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        copiedLogs = false
                    }
                }) {
                    Label(copiedLogs ? "Скопировано" : "Копировать", systemImage: copiedLogs ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(copiedLogs ? YuzuTheme.successGreen : .primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.gray.opacity(0.12))
                        .cornerRadius(8)
                }
                
                Spacer()
                
                Button(action: {
                    logManager.clear()
                }) {
                    Text("Очистить")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(YuzuTheme.dangerRed)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(YuzuTheme.dangerRed.opacity(0.12))
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            
            if logManager.entries.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 38))
                        .foregroundColor(.secondary.opacity(0.6))
                    Text("Логи пока пусты")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.secondary)
                    Text("Нажмите «Подключить» на главном экране или обновите подписку, чтобы увидеть подробный журнал работы.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(logManager.entries.reversed().enumerated()), id: \.offset) { _, line in
                            Text(line)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(logColor(for: line))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
    }
    
    private func logColor(for line: String) -> Color {
        if line.contains("[ERROR]") {
            return YuzuTheme.dangerRed
        } else if line.contains("[WARN]") {
            return .orange
        }
        return .primary
    }
    
    private var socketsTab: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(appState.activeConnections.count) активных сокетов")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                    Text("Телеметрия ядра Citrus")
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
                    Text("Когда трафик проходит через туннель, в этом списке отображаются целевые адреса и правила маршрутизации.")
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
}
