import SwiftUI

public struct HomeView: View {
    @ObservedObject var appState: AppState
    @Binding var selectedTab: MainTab
    @ObservedObject private var theme = ThemeManager.shared
    @State private var showingSubSheet = false
    @State private var isPowerAnimating = false
    @Environment(\.colorScheme) var colorScheme
    
    public init(appState: AppState, selectedTab: Binding<MainTab>) {
        self.appState = appState
        self._selectedTab = selectedTab
    }
    
    private var isConnected: Bool {
        appState.tunnel.status.isConnected
    }
    
    private var isConnecting: Bool {
        appState.tunnel.isStartingOrStopping
    }
    
    private var hasSubscription: Bool {
        appState.activeSubscription != nil
    }
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return NavigationView {
            ZStack {
                // Mikan Material 3 Canvas Background
                t.background
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // 1. Top Bar (Mikan main_top_bar)
                        headerBar
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        
                        if !hasSubscription && appState.subManager.subscriptions.isEmpty {
                            // Empty State (main_home_empty_state)
                            emptyStateView
                                .padding(.horizontal, 24)
                                .padding(.top, 40)
                        } else {
                            // 2. Power Hero Section (power_status_group)
                            powerStatusGroup
                                .padding(.top, 10)
                            
                            // 3. Main Routing Card (main_routing_card)
                            mainRoutingCard
                                .padding(.horizontal, 16)
                            
                            // 4. Quick Navigation Hub Tiles
                            quickNavigationHub
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 100) // Bottom tab bar clearance
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSubSheet) {
                SubscriptionsView(appState: appState)
            }
        }
    }
    
    // MARK: - Header Bar
    private var headerBar: some View {
        HStack(spacing: 12) {
            // Yuzu Pomelo Logo
            ZStack {
                Circle()
                    .fill(YuzuTheme.citrusGradient)
                    .frame(width: 38, height: 38)
                    .shadow(color: YuzuTheme.primaryYuzu.opacity(0.3), radius: 6, x: 0, y: 3)
                
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(YuzuConstants.appName)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Citrus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(YuzuTheme.primaryYuzu)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(YuzuTheme.primaryYuzu.opacity(0.12))
                        .cornerRadius(6)
                }
                
                Text(YuzuConstants.appSubTitleRu)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Add Profile Button (top_add_button)
            Button(action: { showingSubSheet = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                    .frame(width: 42, height: 42)
                    .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
                    .clipShape(Circle())
                    .overlay(
                        Circle().stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.05), radius: 6, x: 0, y: 2)
            }
        }
    }
    
    // MARK: - Center Power Hero (ExpressivePowerView & power_status_group)
    private var powerStatusGroup: some View {
        let t = theme.tokens(for: colorScheme)
        return VStack(spacing: 14) {
            // Status Label (main_status_label)
            Text(statusTitleRu)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(isConnected ? t.primary : t.onSurface)
                .animation(.easeInOut(duration: 0.2), value: isConnected)
            
            // Big Circular Tactile Power Button (Material 3 Expressive)
            ZStack {
                if isConnected || isConnecting {
                    Circle()
                        .stroke(t.primary.opacity(0.20), lineWidth: 14)
                        .frame(width: 226, height: 226)
                        .scaleEffect(isPowerAnimating ? 1.04 : 0.97)
                        .animation(
                            Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true),
                            value: isPowerAnimating
                        )
                }
                
                // Center Tactile Button
                Button(action: toggleConnection) {
                    ZStack {
                        Circle()
                            .fill(isConnected ? t.primary : (isConnecting ? t.secondaryContainer : t.surfaceContainerHigh))
                            .frame(width: 192, height: 192)
                        
                        Circle()
                            .stroke(isConnected ? t.primary.opacity(0.4) : t.outlineVariant.opacity(0.5), lineWidth: 1.5)
                            .frame(width: 192, height: 192)
                        
                        if isConnecting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: t.onSecondaryContainer))
                                .scaleEffect(1.6)
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: isConnected ? "shield.fill" : "power")
                                    .font(.system(size: 50, weight: .semibold))
                                    .foregroundColor(isConnected ? t.onPrimary : t.onSurface)
                                
                                Text(isConnected ? "ПОДКЛЮЧЕНО" : "ПОДКЛЮЧИТЬ")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .tracking(1.6)
                                    .foregroundColor(isConnected ? t.onPrimary : t.onSurfaceVariant)
                            }
                        }
                    }
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .onAppear {
                isPowerAnimating = true
            }
            
            // Power Hint (main_power_hint)
            Text(isConnected ? "Нажмите, чтобы отключить" : "Нажмите, чтобы подключить")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(t.onSurfaceVariant)
            
            // Live Speed Pill (main_speed)
            if isConnected {
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(t.primary)
                        Text(appState.speed.formattedDown)
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(t.onSurface)
                    }
                    
                    Text("•")
                        .foregroundColor(t.onSurfaceVariant.opacity(0.5))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(t.secondary)
                        Text(appState.speed.formattedUp)
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundColor(t.onSurface)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(t.surfaceContainer)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(t.outlineVariant.opacity(0.4), lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - Main Routing Card (Material 3 main_routing_card)
    private var mainRoutingCard: some View {
        VStack(spacing: 0) {
            // 1. Active Subscription Row (main_active_profile_row)
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(YuzuTheme.primaryYuzu.opacity(0.12))
                            .frame(width: 44, height: 44)
                        Image(systemName: "folder.fill")
                            .font(.system(size: 18))
                            .foregroundColor(YuzuTheme.primaryYuzu)
                    }
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text("ПОДПИСКА")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(0.5)
                        
                        Text(appState.activeSubscription?.name ?? "Подписка не выбрана")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        if let sub = appState.activeSubscription {
                            Text("\(sub.formattedUsed) / \(sub.formattedTotal) · \(sub.formattedExpire)")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                }
                
                // Traffic Progress bar
                if let sub = appState.activeSubscription, sub.totalBytes > 0 {
                    ProgressView(value: sub.usagePercentage)
                        .accentColor(YuzuTheme.primaryYuzu)
                        .frame(height: 5)
                        .clipShape(Capsule())
                }
                
                // Action Buttons (main_active_profile_actions)
                HStack(spacing: 10) {
                    Button(action: {
                        Task {
                            if let sub = appState.activeSubscription {
                                _ = try? await appState.subManager.updateSubscription(sub)
                            }
                        }
                    }) {
                        HStack(spacing: 6) {
                            if appState.subManager.isUpdating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: YuzuTheme.primaryYuzu))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            Text("Обновить")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(colorScheme == .dark ? YuzuTheme.cardSurfaceElevated : Color.gray.opacity(0.08))
                        .cornerRadius(18)
                    }
                    
                    Button(action: { showingSubSheet = true }) {
                        HStack(spacing: 6) {
                            Image(systemName: "list.bullet")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Профили")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(colorScheme == .dark ? YuzuTheme.cardSurfaceElevated : Color.gray.opacity(0.08))
                        .cornerRadius(18)
                    }
                }
            }
            .padding(18)
            
            Divider()
                .padding(.horizontal, 16)
            
            // 2. Mode Selector Segment (main_mode_segment)
            VStack(alignment: .leading, spacing: 10) {
                Text("РЕЖИМ МАРШРУТИЗАЦИИ")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
                    .tracking(0.5)
                
                HStack(spacing: 6) {
                    ForEach(TunnelRoutingMode.allCases, id: \.self) { mode in
                        let t = theme.tokens(for: colorScheme)
                        let selected = (appState.tunnel.currentMode == mode)
                        Button(action: {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                appState.tunnel.setRoutingMode(mode)
                            }
                        }) {
                            Text(mode.title)
                                .font(.system(size: 13, weight: selected ? .bold : .medium))
                                .foregroundColor(selected ? t.onPrimaryContainer : t.onSurface)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(selected ? t.primaryContainer : t.surfaceContainerHigh)
                                .cornerRadius(16)
                        }
                    }
                }
            }
            .padding(18)
            
            Divider()
                .padding(.horizontal, 16)
            
            // 3. Outbound Node Row (main_active_node_row)
            Button(action: { selectedTab = .nodes }) {
                HStack(spacing: 14) {
                    // Flag circle with checkmark badge
                    ZStack(alignment: .bottomTrailing) {
                        Text(appState.selectedNode?.flagEmoji ?? "🌐")
                            .font(.system(size: 22))
                            .frame(width: 44, height: 44)
                            .background(colorScheme == .dark ? YuzuTheme.cardSurfaceElevated : Color.gray.opacity(0.1))
                            .clipShape(Circle())
                        
                        Circle()
                            .fill(YuzuTheme.successGreen)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 8, weight: .black))
                                    .foregroundColor(.white)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ВЫХОДНОЙ УЗЕЛ")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(0.5)
                        
                        Text(appState.selectedNode?.name ?? "Выберите прокси-сервер")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        HStack(spacing: 6) {
                            if let node = appState.selectedNode {
                                Text(node.type.displayName.uppercased())
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(YuzuTheme.primaryYuzu)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(YuzuTheme.primaryYuzu.opacity(0.12))
                                    .cornerRadius(6)
                                
                                LatencyBadge(latency: node.latency, isTesting: node.isTesting)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                .padding(18)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .yuzuCard(elevation: 28)
    }
    
    // MARK: - Quick Navigation Hub Tiles
    private var quickNavigationHub: some View {
        HStack(spacing: 12) {
            // Routing Rules Tile
            Button(action: { selectedTab = .rules }) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.12))
                            .frame(width: 38, height: 38)
                        Image(systemName: "arrow.triangle.branch")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.blue)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Маршруты")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.primary)
                        Text("\(appState.routingRules.count) активных")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(14)
                .yuzuCard(elevation: 20)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Telemetry / Activity Tile
            Button(action: { selectedTab = .logs }) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.purple.opacity(0.12))
                            .frame(width: 38, height: 38)
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.purple)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Журнал")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.primary)
                        Text("\(appState.activeConnections.count) сокетов")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(14)
                .yuzuCard(elevation: 20)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(YuzuTheme.citrusGradient.opacity(0.15))
                    .frame(width: 140, height: 140)
                
                Image(systemName: "circle.grid.hex.fill")
                    .font(.system(size: 64))
                    .foregroundColor(YuzuTheme.primaryYuzu)
            }
            
            VStack(spacing: 8) {
                Text("Пока нет подписок")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("Добавьте ссылку на подписку, чтобы настроить маршрутизацию и загрузить серверы.")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            Button(action: { showingSubSheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                    Text("Добавить подписку")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(YuzuTheme.primaryYuzu)
                .cornerRadius(24)
                .shadow(color: YuzuTheme.primaryYuzu.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .padding(.top, 10)
        }
        .padding(.vertical, 40)
    }
    
    // MARK: - Helpers
    private var statusTitleRu: String {
        if isConnecting {
            return "Подключаем…"
        } else if isConnected {
            return "Подключено"
        } else {
            return "Отключено"
        }
    }
    
    private var statusColor: Color {
        if isConnecting {
            return YuzuTheme.warningAmber
        } else if isConnected {
            return YuzuTheme.successGreen
        } else {
            return .secondary
        }
    }
    
    private func toggleConnection() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        appState.tunnel.toggleTunnel(
            with: appState.selectedNode,
            subscription: appState.activeSubscription
        )
    }
}
