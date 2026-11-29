import Foundation

public enum RoutingRuleType: String, Codable, CaseIterable {
    case domain = "DOMAIN"
    case domainSuffix = "DOMAIN-SUFFIX"
    case domainKeyword = "DOMAIN-KEYWORD"
    case ipCidr = "IP-CIDR"
    case ipCidr6 = "IP-CIDR6"
    case geoip = "GEOIP"
    case geosite = "GEOSITE"
    case match = "MATCH"
    
    public var icon: String {
        switch self {
        case .domain, .domainSuffix, .domainKeyword: return "globe"
        case .ipCidr, .ipCidr6: return "network"
        case .geoip: return "map"
        case .geosite: return "folder"
        case .match: return "arrow.triangle.merge"
        }
    }
}

public enum RoutingAction: String, Codable, CaseIterable {
    case proxy = "Proxy"
    case direct = "Direct"
    case reject = "Reject"
}

public struct RoutingRule: Identifiable, Codable, Hashable {
    public let id: UUID
    public var type: RoutingRuleType
    public var payload: String
    public var action: RoutingAction
    public var targetGroup: String?
    
    public init(
        id: UUID = UUID(),
        type: RoutingRuleType,
        payload: String,
        action: RoutingAction = .proxy,
        targetGroup: String? = nil
    ) {
        self.id = id
        self.type = type
        self.payload = payload
        self.action = action
        self.targetGroup = targetGroup
    }
}

