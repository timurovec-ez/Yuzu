import Foundation

public enum ProxyProtocolType: String, Codable, CaseIterable {
    case vless = "vless"
    case vmess = "vmess"
    case trojan = "trojan"
    case shadowsocks = "ss"
    case hysteria2 = "hysteria2"
    case tuic = "tuic"
    case anytls = "anytls"
    case wireguard = "wireguard"
    case socks5 = "socks5"
    case http = "http"
    case unknown = "unknown"
    
    public var displayName: String {
        switch self {
        case .vless: return "VLESS"
        case .vmess: return "VMess"
        case .trojan: return "Trojan"
        case .shadowsocks: return "Shadowsocks"
        case .hysteria2: return "Hysteria 2"
        case .tuic: return "TUIC"
        case .anytls: return "AnyTLS"
        case .wireguard: return "WireGuard"
        case .socks5: return "SOCKS5"
        case .http: return "HTTP"
        case .unknown: return "Proxy"
        }
    }
}

public struct ProxyNode: Identifiable, Codable, Hashable {
    public let id: UUID
    public var name: String
    public var type: ProxyProtocolType
    public var server: String
    public var port: Int
    public var latency: Int? // in ms
    public var isTesting: Bool
    public var details: [String: String]
    
    public init(
        id: UUID = UUID(),
        name: String,
        type: ProxyProtocolType,
        server: String,
        port: Int,
        latency: Int? = nil,
        isTesting: Bool = false,
        details: [String: String] = [:]
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.server = server
        self.port = port
        self.latency = latency
        self.isTesting = isTesting
        self.details = details
    }
    
    /// Auto-detects flag emoji from node name (e.g. 🇩🇪, 🇺🇸, 🇯🇵, 🇳🇱)
    public var flagEmoji: String {
        let flagMap: [String: String] = [
            "de": "🇩🇪", "germany": "🇩🇪", "германия": "🇩🇪", "frankfurt": "🇩🇪",
            "us": "🇺🇸", "usa": "🇺🇸", "united states": "🇺🇸", "сша": "🇺🇸", "new york": "🇺🇸", "los angeles": "🇺🇸",
            "nl": "🇳🇱", "netherlands": "🇳🇱", "нидерланды": "🇳🇱", "amsterdam": "🇳🇱",
            "fi": "🇫🇮", "finland": "🇫🇮", "финляндия": "🇫🇮", "helsinki": "🇫🇮",
            "fr": "🇫🇷", "france": "🇫🇷", "франция": "🇫🇷", "paris": "🇫🇷",
            "gb": "🇬🇧", "uk": "🇬🇧", "united kingdom": "🇬🇧", "london": "🇬🇧",
            "jp": "🇯🇵", "japan": "🇯🇵", "япония": "🇯🇵", "tokyo": "🇯🇵",
            "sg": "🇸🇬", "singapore": "🇸🇬", "сингапур": "🇸🇬",
            "tr": "🇹🇷", "turkey": "🇹🇷", "турция": "🇹🇷", "istanbul": "🇹🇷",
            "kz": "🇰🇿", "kazakhstan": "🇰🇿", "казахстан": "🇰🇿", "almaty": "🇰🇿",
            "se": "🇸🇪", "sweden": "🇸🇪", "швеция": "🇸🇪", "stockholm": "🇸🇪",
            "ru": "🇷🇺", "russia": "🇷🇺", "россия": "🇷🇺", "moscow": "🇷🇺",
            "pl": "🇵🇱", "poland": "🇵🇱", "польша": "🇵🇱", "warsaw": "🇵🇱",
            "es": "🇪🇸", "spain": "🇪🇸", "испания": "🇪🇸", "madrid": "🇪🇸"
        ]
        
        let lower = name.lowercased()
        for (key, flag) in flagMap {
            if lower.contains(key) {
                return flag
            }
        }
        return "🌐"
    }
}

