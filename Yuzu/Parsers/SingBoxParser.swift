import Foundation

public final class SingBoxParser {
    public static func parseConfig(jsonString: String) -> [ProxyNode] {
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let outbounds = json["outbounds"] as? [[String: Any]] else {
            return []
        }
        
        var nodes: [ProxyNode] = []
        for out in outbounds {
            guard let tag = out["tag"] as? String,
                  let typeStr = out["type"] as? String else {
                continue
            }
            
            // Skip direct/block/dns outbounds
            if ["direct", "block", "dns"].contains(typeStr) { continue }
            
            let server = out["server"] as? String ?? ""
            let port = out["server_port"] as? Int ?? 443
            guard !server.isEmpty else { continue }
            
            let type: ProxyProtocolType
            switch typeStr {
            case "vless": type = .vless
            case "vmess": type = .vmess
            case "trojan": type = .trojan
            case "shadowsocks": type = .shadowsocks
            case "hysteria2": type = .hysteria2
            case "tuic": type = .tuic
            case "wireguard": type = .wireguard
            default: type = .unknown
            }
            
            nodes.append(ProxyNode(name: tag, type: type, server: server, port: port))
        }
        
        return nodes
    }
}

