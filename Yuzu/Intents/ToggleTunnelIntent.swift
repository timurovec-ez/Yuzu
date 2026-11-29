import AppIntents
import Foundation

public struct ToggleTunnelIntent: AppIntent {
    public static var title: LocalizedStringResource = "Toggle Yuzu Tunnel"
    public static var description = IntentDescription("Quickly connect or disconnect the Yuzu rule proxy tunnel. Perfect for Action Button.")
    
    public static var openAppWhenRun: Bool = false
    public static var isDiscoverable: Bool = true
    
    public init() {}
    
    public func perform() async throws -> some IntentResult {
        let storage = StorageManager.shared
        let subs = storage.loadSubscriptions()
        let activeSubId = storage.getActiveSubscriptionId()
        let activeSub = subs.first(where: { $0.id == activeSubId }) ?? subs.first
        
        let activeNodeId = storage.getActiveNodeId()
        let activeNode = activeSub?.nodes.first(where: { $0.id == activeNodeId }) ?? activeSub?.nodes.first
        
        await MainActor.run {
            let tunnel = TunnelManager.shared
            tunnel.toggleTunnel(with: activeNode, subscription: activeSub)
        }
        
        return .result()
    }
}
