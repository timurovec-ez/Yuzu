import Foundation

public enum TunnelRoutingMode: String, Codable, CaseIterable {
    case rule = "rule"
    case global = "global"
    case direct = "direct"
    
    public var title: String {
        switch self {
        case .rule: return "Правила"
        case .global: return "Глобальный"
        case .direct: return "Прямой"
        }
    }
    
    public var titleEn: String {
        switch self {
        case .rule: return "Rule"
        case .global: return "Global"
        case .direct: return "Direct"
        }
    }
    
    public var displayName: String { title }
    
    public var subtitle: String {
        switch self {
        case .rule: return "Умная маршрутизация по правилам и GeoIP"
        case .global: return "Весь трафик через выбранный узел"
        case .direct: return "Прямое подключение без прокси"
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

public typealias TunnelMode = TunnelRoutingMode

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
            dnsServers: YuzuConstants.defaultDnsServers,
            bypassLAN: true,
            blockIPv6: true,
            mixedPort: YuzuConstants.defaultMixedPort,
            testUrl: YuzuConstants.defaultDelayTestUrl
        )
    }
}

