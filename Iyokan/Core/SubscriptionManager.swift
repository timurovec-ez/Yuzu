import Foundation
import Combine

public final class SubscriptionManager: ObservableObject {
    public static let shared = SubscriptionManager()
    
    @Published public var subscriptions: [Subscription] = []
    @Published public var isUpdating: Bool = false
    @Published public var lastErrorMessage: String?
    
    private let storage = StorageManager.shared
    
    public init() {
        self.subscriptions = storage.loadSubscriptions()
        if self.subscriptions.isEmpty {
            loadDefaultDemoData()
        }
    }
    
    public func addSubscription(url urlString: String, customName: String? = nil) async throws {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw URLError(.badURL)
        }
        
        await MainActor.run { isUpdating = true }
        defer { Task { @MainActor in isUpdating = false } }
        
        var request = URLRequest(url: url)
        request.setValue("ClashMeta/1.18.0 Iyokan/1.0.0", forHTTPHeaderField: "User-Agent")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        let content = String(data: data, encoding: .utf8) ?? ""
        
        var userInfo: MikanPanelParser.UserInfo?
        if let httpRes = response as? HTTPURLResponse {
            if let userHeader = httpRes.allHeaderFields["subscription-userinfo"] as? String ??
                               httpRes.allHeaderFields["Subscription-Userinfo"] as? String {
                userInfo = MikanPanelParser.parseUserInfoHeader(userHeader)
            }
        }
        
        let name = customName?.isEmpty == false ? customName! : (url.host ?? "Mikan Profile")
        let sub = MikanPanelParser.parseContent(content, defaultName: name, url: urlString, userInfo: userInfo)
        
        await MainActor.run {
            self.subscriptions.removeAll(where: { $0.sourceUrl == urlString })
            self.subscriptions.insert(sub, at: 0)
            self.storage.saveSubscriptions(self.subscriptions)
        }
    }
    
    public func updateSubscription(_ subscription: Subscription) async throws {
        try await addSubscription(url: subscription.sourceUrl, customName: subscription.name)
    }
    
    public func deleteSubscription(id: UUID) {
        subscriptions.removeAll(where: { $0.id == id })
        storage.saveSubscriptions(subscriptions)
    }
    
    private func loadDefaultDemoData() {
        let demoNodes: [ProxyNode] = [
            ProxyNode(name: "🇩🇪 Frankfurt - HighSpeed 01", type: .vless, server: "de1.citrus-node.net", port: 443, latency: 42),
            ProxyNode(name: "🇳🇱 Amsterdam - Premium 02", type: .vless, server: "nl1.citrus-node.net", port: 443, latency: 48),
            ProxyNode(name: "🇫🇮 Helsinki - Secure 03", type: .vless, server: "fi1.citrus-node.net", port: 443, latency: 39),
            ProxyNode(name: "🇹🇷 Istanbul - Direct 04", type: .vless, server: "tr1.citrus-node.net", port: 443, latency: 68),
            ProxyNode(name: "🇺🇸 New York - Ultra 05", type: .hysteria2, server: "us1.citrus-node.net", port: 443, latency: 115),
            ProxyNode(name: "🇯🇵 Tokyo - Gaming 06", type: .shadowsocks, server: "jp1.citrus-node.net", port: 8388, latency: 154)
        ]
        
        let demoSub = Subscription(
            name: "Mikan VIP Plan",
            sourceUrl: "https://mikan.example.com/api/v1/client/subscribe?token=demo_iyokan",
            uploadBytes: 12_884_901_888,   // 12 GB
            downloadBytes: 68_719_476_736, // 64 GB
            totalBytes: 214_748_364_800,   // 200 GB
            expireDate: Calendar.current.date(byAdding: .day, value: 24, to: Date()),
            resetDay: 1,
            nodes: demoNodes,
            lastUpdated: Date()
        )
        
        self.subscriptions = [demoSub]
        storage.saveSubscriptions(self.subscriptions)
    }
}
