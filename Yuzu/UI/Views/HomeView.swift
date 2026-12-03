import SwiftUI

public struct HomeView: View {
    @ObservedObject var appState: AppState
    @Binding var selectedTab: MainTab
    @ObservedObject private var theme = ThemeManager.shared
    @State private var showingSubSheet = false
    @State private var showingNodesSheet = false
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
        appState.tunnel.isStartingOrStopping || appState.tunnel.status == .connecting || appState.tunnel.status == .reasserting
    }
    
    private var hasSubscription: Bool {
        appState.activeSubscription != nil
    }
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return NavigationView {
            ZStack {
                t.background
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        headerBar
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        
                        if !hasSubscription && appState.subManager.subscriptions.isEmpty {
                            emptyStateView
                                .padding(.horizontal, 24)
                                .padding(.top, 36)
                        } else {
                            powerStatusGroup
                                .padding(.top, 4)
                            
                            mainRoutingCard
                                .padding(.horizontal, 18)
                        }
                    }
                    .padding(.bottom, 110)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSubSheet) {
                SubscriptionsView(appState: appState)
            }
            .sheet(isPresented: $showingNodesSheet) {
                NodesView(appState: appState)
            }
        }
    }
    
    // MARK: - Top Bar (Mikan main_top_bar)
    private var headerBar: some View {
        let t = theme.tokens(for: colorScheme)
        return HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(t.primaryContainer)
                    .frame(width: 34, height: 34)
                Image(systemName: "leaf.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(t.onPrimaryContainer)
            }
            
            Text(YuzuConstants.appName)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundColor(t.onSurface)
            
            Spacer()
            
            Button(action: { showingSubSheet = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(t.onSecondaryContainer)
                    .frame(width: 40, height: 40)
                    .background(t.secondaryContainer)
                    .clipShape(Circle())
            }
        }
    }
    
    // MARK: - Center Power Scallop (Mikan ExpressivePowerView)
    private var powerStatusGroup: some View {
        let t = theme.tokens(for: colorScheme)
        return VStack(spacing: 14) {
            Text(statusTitleRu)
                .font(.system(size: 28, weight: .regular, design: .rounded))
                .foregroundColor(isConnected ? t.primary : t.onSurface)
                .animation(.easeInOut(duration: 0.2), value: isConnected)
            
            Button(action: toggleConnection) {
                ZStack {
                    M3ScallopCookieShape(lobes: 12, amplitude: 0.065)
                        .fill(isConnected ? t.primary : t.secondaryContainer)
                        .frame(width: 186, height: 186)
                        .rotationEffect(.degrees(isConnected && isPowerAnimating ? 15 : 0))
                        .animation(.easeInOut(duration: 1.6), value: isConnected)
                    
                    if isConnecting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: isConnected ? t.onPrimary : t.onSecondaryContainer))
                            .scaleEffect(1.5)
                    } else {
                        Image(systemName: isConnected ? "shield.fill" : "power")
                            .font(.system(size: 52, weight: .medium))
                            .foregroundColor(isConnected ? t.onPrimary : t.onSecondaryContainer)
                    }
                }
            }
            .buttonStyle(ScaleButtonStyle())
            .onAppear {
                isPowerAnimating = true
            }
            
            Text(isConnected ? "Нажмите, чтобы отключить" : "Нажмите, чтобы включить")
                .font(.system(size: 13))
                .foregroundColor(t.onSurfaceVariant)
            
            if isConnected {
                HStack(spacing: 14) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(t.primary)
                        Text(appState.speed.formattedDown)
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundColor(t.onSurface)
                    }
                    
                    Text("•")
                        .foregroundColor(t.onSurfaceVariant.opacity(0.5))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(t.secondary)
                        Text(appState.speed.formattedUp)
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundColor(t.onSurface)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(t.surfaceContainer)
                .clipShape(Capsule())
            }
        }
    }
    
    // MARK: - Main Routing Card (Mikan 28dp Surface Card)
    private var mainRoutingCard: some View {
        let t = theme.tokens(for: colorScheme)
        return VStack(alignment: .leading, spacing: 14) {
            // 1. Subscription Row
            Button(action: { showingSubSheet = true }) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(t.surfaceContainerHigh)
                            .frame(width: 40, height: 40)
                        Image(systemName: "list.bullet.rectangle.portrait")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(t.primary)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Подписка")
                            .font(.system(size: 12))
                            .foregroundColor(t.onSurfaceVariant)
                        
                        Text(appState.activeSubscription?.name ?? "Не выбрана")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(t.onSurface)
                            .lineLimit(1)
                        
                        if let sub = appState.activeSubscription {
                            Text("\(sub.formattedUsed) / \(sub.formattedTotal) · \(sub.formattedExpire)")
                                .font(.system(size: 12))
                                .foregroundColor(t.onSurfaceVariant)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(t.onSurfaceVariant)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            if let sub = appState.activeSubscription, sub.totalBytes > 0 {
                ProgressView(value: sub.usagePercentage)
                    .accentColor(t.primary)
                    .frame(height: 4)
                    .clipShape(Capsule())
            }
            
            // 2. Server Row
            Button(action: { showingNodesSheet = true }) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(t.surfaceContainerHigh)
                            .frame(width: 40, height: 40)
                        if let node = appState.selectedNode {
                            Text(node.flagEmoji)
                                .font(.system(size: 18))
                        } else {
                            Image(systemName: "globe")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(t.primary)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Сервер")
                            .font(.system(size: 12))
                            .foregroundColor(t.onSurfaceVariant)
                        
                        Text(appState.selectedNode?.name ?? "Выбрать сервер")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(t.onSurface)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    if let delay = appState.selectedNode?.latency, delay > 0 {
                        Text("\(delay) мс")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(t.onSurfaceVariant)
                    }
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(t.onSurfaceVariant)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // 3. Full-width Refresh Pill Button
            Button(action: {
                Task {
                    if let sub = appState.activeSubscription {
                        _ = try? await appState.subManager.updateSubscription(sub)
                    }
                }
            }) {
                HStack(spacing: 8) {
                    if appState.subManager.isUpdating {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: t.onSecondaryContainer))
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    Text("Обновить")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(t.onSecondaryContainer)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(t.secondaryContainer)
                .clipShape(Capsule())
            }
            
            // 4. Mode 2-Segment Pill (Правила | Глобальный)
            VStack(alignment: .leading, spacing: 8) {
                Text("Режим")
                    .font(.system(size: 12))
                    .foregroundColor(t.onSurfaceVariant)
                
                HStack(spacing: 0) {
                    ForEach([TunnelRoutingMode.rule, TunnelRoutingMode.global], id: \.self) { mode in
                        let selected = (appState.tunnel.currentMode == mode)
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                appState.tunnel.setRoutingMode(mode)
                            }
                        }) {
                            Text(mode.title)
                                .font(.system(size: 14, weight: selected ? .semibold : .regular))
                                .foregroundColor(selected ? t.onSecondaryContainer : t.onSurface)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(selected ? t.secondaryContainer : Color.clear)
                        }
                    }
                }
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(t.outlineVariant, lineWidth: 1)
                )
            }
        }
        .padding(18)
        .background(t.surfaceContainerLow)
        .cornerRadius(28)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(t.outlineVariant.opacity(0.25), lineWidth: 1)
        )
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        let t = theme.tokens(for: colorScheme)
        return VStack(spacing: 20) {
            M3ScallopCookieShape(lobes: 12, amplitude: 0.065)
                .fill(t.secondaryContainer)
                .frame(width: 140, height: 140)
                .overlay(
                    Image(systemName: "plus")
                        .font(.system(size: 44, weight: .medium))
                        .foregroundColor(t.onSecondaryContainer)
                )
            
            VStack(spacing: 8) {
                Text("Пока нет подписок")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(t.onSurface)
                
                Text("Добавьте ссылку на подписку, чтобы загрузить серверы и настроить подключение.")
                    .font(.system(size: 14))
                    .foregroundColor(t.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            Button(action: { showingSubSheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Добавить подписку")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(t.onPrimary)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(t.primary)
                .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 40)
    }
    
    private var statusTitleRu: String {
        appState.tunnel.status.titleRu
    }
    
    private func toggleConnection() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        appState.tunnel.toggleTunnel(
            with: appState.selectedNode,
            subscription: appState.activeSubscription
        )
    }
}
