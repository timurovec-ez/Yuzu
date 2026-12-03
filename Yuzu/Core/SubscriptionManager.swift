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
        
        LogManager.shared.log("Fetching subscription: \(finalUrl.absoluteString)")
        var request = URLRequest(url: finalUrl)
        DeviceIdentity.shared.applyHeaders(to: &request)
        
        let (data, response) = try await session.data(for: request)
        let content = String(data: data, encoding: .utf8) ?? ""
        
        var userInfo: MikanPanelParser.UserInfo?
        var profileTitle: String?
        if let httpRes = response as? HTTPURLResponse {
            LogManager.shared.log("Subscription HTTP \(httpRes.statusCode), bytes=\(data.count)")
            if let userHeader = httpRes.allHeaderFields["subscription-userinfo"] as? String ??
                                httpRes.allHeaderFields["Subscription-Userinfo"] as? String {
                userInfo = MikanPanelParser.parseUserInfoHeader(userHeader)
            }
            if let titleHeader = httpRes.allHeaderFields["profile-title"] as? String ??
                                 httpRes.allHeaderFields["Profile-Title"] as? String {
                profileTitle = Self.decodeProfileTitle(titleHeader)
            }
        }
        
        let trimmedCustom = customName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let name = !trimmedCustom.isEmpty ? trimmedCustom : (profileTitle ?? finalUrl.host ?? "Профиль")
            
        let sub = MikanPanelParser.parseContent(content, defaultName: name, url: urlString, userInfo: userInfo)
        LogManager.shared.log("Parsed subscription '\(sub.name)': \(sub.nodes.count) nodes")
        
        await MainActor.run {
            self.subscriptions.removeAll(where: { $0.sourceUrl == urlString })
            self.subscriptions.insert(sub, at: 0)
            self.storage.saveSubscriptions(self.subscriptions)
        }
    }
    
    private static func decodeProfileTitle(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.lowercased().hasPrefix("base64:") {
            let b64 = String(trimmed.dropFirst(7))
            if let data = Data(base64Encoded: b64),
               let decoded = String(data: data, encoding: .utf8),
               !decoded.isEmpty {
                return decoded
            }
        }
        return trimmed
    }
    
    public func updateSubscription(_ subscription: Subscription) async throws {
        try await addSubscription(url: subscription.sourceUrl, customName: subscription.name)
    }
    
    public func deleteSubscription(id: UUID) {
        subscriptions.removeAll(where: { $0.id == id })
        storage.saveSubscriptions(subscriptions)
    }
}
