import Foundation
import Combine

public final class AppState: ObservableObject {
    public static let shared = AppState()
    
    @Published public var tunnel = TunnelManager.shared
    @Published public var speed = SpeedMonitor.shared
    @Published public var subManager = SubscriptionManager.shared
    @Published public var selectedNode: ProxyNode?
    @Published public var activeSubscription: Subscription?
    @Published public var activeConnections: [ConnectionLog] = []
    @Published public var routingRules: [RoutingRule] = []
    
    private let storage = StorageManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    public init() {
        self.activeSubscription = subManager.subscriptions.first
        
        if let savedNodeId = storage.getActiveNodeId(),
           let node = activeSubscription?.nodes.first(where: { $0.id == savedNodeId }) {
            self.selectedNode = node
        } else {
            self.selectedNode = activeSubscription?.nodes.first
        }
        
        tunnel.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        
        speed.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        
        subManager.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
        
        loadDefaultRules()
    }
    
    public func selectNode(_ node: ProxyNode) {
        self.selectedNode = node
        self.storage.setActiveNodeId(node.id)
        if tunnel.status.isConnected {
            tunnel.activeNode = node
            // Notify Citrus Core
            Task {
                try? await CitrusBridge.shared.changeProxy(group: "PROXY", proxyName: node.name)
            }
        }
    }
    
    public func selectSubscription(_ sub: Subscription) {
        self.activeSubscription = sub
        self.storage.setActiveSubscriptionId(sub.id)
        if let first = sub.nodes.first {
            selectNode(first)
        }
    }
    
    public func testAllLatencies() {
        guard let nodes = activeSubscription?.nodes else { return }
        Task {
            await LatencyTester.shared.testNodes(nodes) { [weak self] nodeId, delay in
                DispatchQueue.main.async {
                    guard let self = self, var sub = self.activeSubscription else { return }
                    if let idx = sub.nodes.firstIndex(where: { $0.id == nodeId }) {
                        sub.nodes[idx].latency = delay
                        self.activeSubscription = sub
                        if self.selectedNode?.id == nodeId {
                            self.selectedNode?.latency = delay
                        }
                    }
                }
            }
        }
    }
    
    private func loadDefaultRules() {
        self.routingRules = [
            RoutingRule(type: .domainKeyword, payload: "google", action: .proxy),
            RoutingRule(type: .domainKeyword, payload: "telegram", action: .proxy),
            RoutingRule(type: .domainKeyword, payload: "youtube", action: .proxy),
            RoutingRule(type: .domainKeyword, payload: "twitter", action: .proxy),
            RoutingRule(type: .domainKeyword, payload: "instagram", action: .proxy),
            RoutingRule(type: .domainKeyword, payload: "github", action: .proxy),
            RoutingRule(type: .geoip, payload: "RU", action: .direct),
            RoutingRule(type: .geoip, payload: "CN", action: .direct),
            RoutingRule(type: .match, payload: "Final Fallback", action: .proxy)
        ]
    }
}

