import Foundation

public enum TunnelRoutingMode: String, Codable, CaseIterable {
    case rule = "rule"
    case global = "global"
    case direct = "direct"
    
    public var title: String {
        switch self {
        case .rule: return "Rule"
        case .global: return "Global"
        case .direct: return "Direct"
        }
    }
    
    public var subtitle: String {
        switch self {
        case .rule: return "Smart routing by domain & GeoIP"
        case .global: return "Route all traffic through active node"
        case .direct: return "Bypass proxy for all traffic"
        }
    }
    
    public var icon: String {
        switch self {
        case .rule: return "arrow.triangle.branch"
        case .global: return "globe.americas.fill"
        case .direct: return "bolt.horizontal.fill"
        }
    }
}

public struct TunnelConfig: Codable {
    public var mode: TunnelRoutingMode
    public var activeSubscriptionId: UUID?
    public var activeNodeId: UUID?
    public var dnsServers: [String]
    public var bypassLAN: Bool
    public var blockIPv6: Bool
    public var mixedPort: UInt16
    public var testUrl: String
    
    public static var `default`: TunnelConfig {
        TunnelConfig(
            mode: .rule,
            activeSubscriptionId: nil,
            activeNodeId: nil,
            dnsServers: IyokanConstants.defaultDnsServers,
            bypassLAN: true,
            blockIPv6: true,
            mixedPort: IyokanConstants.defaultMixedPort,
            testUrl: IyokanConstants.defaultDelayTestUrl
        )
    }
}
