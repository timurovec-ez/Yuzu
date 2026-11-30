import AppIntents
import Foundation

public struct ToggleTunnelIntent: AppIntent {
    public static var title: LocalizedStringResource = "Переключить туннель Yuzu"
    public static var description = IntentDescription("Мгновенное переключение туннеля Yuzu. Разработано для Action Button (кнопки действия iPhone 15 Pro / iPhone 16) и быстрых команд.")
    
    public static var openAppWhenRun: Bool = false
    public static var isDiscoverable: Bool = true
    
    public init() {}
    
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let storage = StorageManager.shared
        let subs = storage.loadSubscriptions()
        let activeSubId = storage.getActiveSubscriptionId()
        let activeSub = subs.first(where: { $0.id == activeSubId }) ?? subs.first
        
        let activeNodeId = storage.getActiveNodeId()
        let activeNode = activeSub?.nodes.first(where: { $0.id == activeNodeId }) ?? activeSub?.nodes.first
        
        let wasConnected = await MainActor.run {
            TunnelManager.shared.status.isConnected
        }
        
        await MainActor.run {
            let tunnel = TunnelManager.shared
            tunnel.toggleTunnel(with: activeNode, subscription: activeSub)
        }
        
        let stateMsg = wasConnected ? "Туннель Yuzu отключен" : "Туннель Yuzu запущен"
        return .result(dialog: IntentDialog(stringLiteral: stateMsg))
    }
}

public struct StartTunnelIntent: AppIntent {
    public static var title: LocalizedStringResource = "Включить туннель Yuzu"
    public static var description = IntentDescription("Включает туннель правил Yuzu в фоновом режиме.")
    public static var openAppWhenRun: Bool = false
    
    public init() {}
    
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let storage = StorageManager.shared
        let subs = storage.loadSubscriptions()
        let activeSub = subs.first
        let activeNode = activeSub?.nodes.first
        
        await MainActor.run {
            let tunnel = TunnelManager.shared
            if !tunnel.status.isConnected {
                tunnel.toggleTunnel(with: activeNode, subscription: activeSub)
            }
        }
        
        return .result(dialog: "Туннель Yuzu подключен")
    }
}

public struct StopTunnelIntent: AppIntent {
    public static var title: LocalizedStringResource = "Отключить туннель Yuzu"
    public static var description = IntentDescription("Останавливает туннель правил Yuzu.")
    public static var openAppWhenRun: Bool = false
    
    public init() {}
    
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        await MainActor.run {
            let tunnel = TunnelManager.shared
            if tunnel.status.isConnected {
                tunnel.toggleTunnel()
            }
        }
        
        return .result(dialog: "Туннель Yuzu остановлен")
    }
}
