import Foundation
import Combine
import UIKit

public final class SubscriptionManager: NSObject, ObservableObject, URLSessionTaskDelegate {
    public static let shared = SubscriptionManager()
    
    @Published public var subscriptions: [Subscription] = []
    @Published public var isUpdating: Bool = false
    @Published public var lastErrorMessage: String?
    
    private let storage = StorageManager.shared
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20.0
        config.timeoutIntervalForResource = 30.0
        return URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }()
    
    public override init() {
        super.init()
        self.subscriptions = storage.loadSubscriptions()
        if self.subscriptions.isEmpty {
            loadDefaultDemoData()
        }
    }
    
    // MARK: - URLSessionTaskDelegate (Preserve HWID on HTTP Redirects)
    public func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        var mutableRequest = request
        DeviceIdentity.shared.applyHeaders(to: &mutableRequest)
        completionHandler(mutableRequest)
    }
    
    /// Prepare request URL with optional query parameter `hwid` if not present
    public static func enrichUrlWithHWID(_ urlString: String) -> URL? {
        guard var components = URLComponents(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            return URL(string: urlString)
        }
        
        let hwid = DeviceIdentity.shared.hwid
        var queryItems = components.queryItems ?? []
        
        // If URL has query params (typical for subscription links) and no hwid yet, append it
        if !queryItems.contains(where: { $0.name.lowercased() == "hwid" }) {
            queryItems.append(URLQueryItem(name: "hwid", value: hwid))
            components.queryItems = queryItems
        }
        
        return components.url ?? URL(string: urlString)
    }
    
    public func addSubscription(url urlString: String, customName: String? = nil) async throws {
        guard let finalUrl = Self.enrichUrlWithHWID(urlString) else {
            throw URLError(.badURL)
        }
        
        await MainActor.run { isUpdating = true }
        defer { Task { @MainActor in isUpdating = false } }
        
        var request = URLRequest(url: finalUrl)
        DeviceIdentity.shared.applyHeaders(to: &request)
        
        let (data, response) = try await session.data(for: request)
        let content = String(data: data, encoding: .utf8) ?? ""
        
        var userInfo: MikanPanelParser.UserInfo?
        if let httpRes = response as? HTTPURLResponse {
            if let userHeader = httpRes.allHeaderFields["subscription-userinfo"] as? String ??
                                httpRes.allHeaderFields["Subscription-Userinfo"] as? String {
                userInfo = MikanPanelParser.parseUserInfoHeader(userHeader)
            }
        }
        
        let name = (customName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ?
            customName! : (finalUrl.host ?? "Mikan Profile")
            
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
            sourceUrl: "https://mikan.example.com/api/v1/client/subscribe?token=demo_yuzu",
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
