import Foundation

public final class StorageManager {
    public static let shared = StorageManager()
    
    private let defaults: UserDefaults
    private let fileManager = FileManager.default
    
    private let subscriptionsKey = "iyokan_saved_subscriptions"
    private let activeSubIdKey = "iyokan_active_subscription_id"
    private let activeNodeIdKey = "iyokan_active_node_id"
    private let tunnelConfigKey = "iyokan_tunnel_config"
    
    public init() {
        if let sharedDefaults = UserDefaults(suiteName: IyokanConstants.appGroupId) {
            self.defaults = sharedDefaults
        } else {
            self.defaults = .standard
        }
    }
    
    public var sharedDirectory: URL? {
        fileManager.containerURL(forSecurityApplicationGroupIdentifier: IyokanConstants.appGroupId)
    }
    
    // MARK: - Subscriptions
    public func saveSubscriptions(_ list: [Subscription]) {
        if let data = try? JSONEncoder().encode(list) {
            defaults.set(data, forKey: subscriptionsKey)
        }
    }
    
    public func loadSubscriptions() -> [Subscription] {
        guard let data = defaults.data(forKey: subscriptionsKey),
              let list = try? JSONDecoder().decode([Subscription].self, from: data) else {
            return []
        }
        return list
    }
    
    // MARK: - Active Selection
    public func setActiveSubscriptionId(_ id: UUID?) {
        if let id = id {
            defaults.set(id.uuidString, forKey: activeSubIdKey)
        } else {
            defaults.removeObject(forKey: activeSubIdKey)
        }
    }
    
    public func getActiveSubscriptionId() -> UUID? {
        guard let str = defaults.string(forKey: activeSubIdKey) else { return nil }
        return UUID(uuidString: str)
    }
    
    public func setActiveNodeId(_ id: UUID?) {
        if let id = id {
            defaults.set(id.uuidString, forKey: activeNodeIdKey)
        } else {
            defaults.removeObject(forKey: activeNodeIdKey)
        }
    }
    
    public func getActiveNodeId() -> UUID? {
        guard let str = defaults.string(forKey: activeNodeIdKey) else { return nil }
        return UUID(uuidString: str)
    }
    
    // MARK: - Config
    public func saveTunnelConfig(_ config: TunnelConfig) {
        if let data = try? JSONEncoder().encode(config) {
            defaults.set(data, forKey: tunnelConfigKey)
        }
    }
    
    public func loadTunnelConfig() -> TunnelConfig {
        guard let data = defaults.data(forKey: tunnelConfigKey),
              let config = try? JSONDecoder().decode(TunnelConfig.self, from: data) else {
            return .default
        }
        return config
    }
}
