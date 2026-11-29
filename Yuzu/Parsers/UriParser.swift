import Foundation

public final class UriParser {
    public static func parse(urlString: String) -> ProxyNode? {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed) else { return nil }
        
        let scheme = url.scheme?.lowercased() ?? ""
        let fragmentName = url.fragment?.removingPercentEncoding ?? "Node"
        
        switch scheme {
        case "vless":
            return parseVless(url: url, fallbackName: fragmentName)
        case "trojan":
            return parseTrojan(url: url, fallbackName: fragmentName)
        case "ss":
            return parseShadowsocks(urlString: trimmed, fallbackName: fragmentName)
        case "vmess":
            return parseVmess(urlString: trimmed)
        case "hysteria2", "hy2":
            return parseHysteria2(url: url, fallbackName: fragmentName)
        default:
            return nil
        }
    }
    
    public static func parseMultiple(text: String) -> [ProxyNode] {
        var result: [ProxyNode] = []
        let lines = text.components(separatedBy: .newlines)
        for line in lines {
            let t = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !t.isEmpty else { continue }
            if let node = parse(urlString: t) {
                result.append(node)
            }
        }
        return result
    }
    
    private static func parseVless(url: URL, fallbackName: String) -> ProxyNode? {
        guard let host = url.host, let port = url.port ?? (url.scheme == "https" ? 443 : nil) else { return nil }
        var details: [String: String] = [:]
        
        if let query = url.query {
            let components = URLComponents(string: "?" + query)?.queryItems ?? []
            for item in components {
                details[item.name] = item.value ?? ""
            }
        }
        
        return ProxyNode(
            name: fallbackName.isEmpty ? "VLESS-\(host):\(port)" : fallbackName,
            type: .vless,
            server: host,
            port: port,
            details: details
        )
    }
    
    private static func parseTrojan(url: URL, fallbackName: String) -> ProxyNode? {
        guard let host = url.host else { return nil }
        let port = url.port ?? 443
        return ProxyNode(
            name: fallbackName.isEmpty ? "Trojan-\(host):\(port)" : fallbackName,
            type: .trojan,
            server: host,
            port: port,
            details: [:]
        )
    }
    
    private static func parseShadowsocks(urlString: String, fallbackName: String) -> ProxyNode? {
        guard let url = URL(string: urlString), let host = url.host, let port = url.port else {
            // Check SIP002 base64 format ss://BASE64#name
            let withoutPrefix = urlString.replacingOccurrences(of: "ss://", with: "")
            let parts = withoutPrefix.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: true)
            guard let encoded = parts.first else { return nil }
            let name = parts.count > 1 ? String(parts[1]).removingPercentEncoding ?? fallbackName : fallbackName
            
            if let decodedData = Data(base64Encoded: String(encoded)),
               let decoded = String(data: decodedData, encoding: .utf8),
               let atIdx = decoded.lastIndex(of: "@") {
                let hostPort = String(decoded[decoded.index(after: atIdx)...])
                let hpParts = hostPort.split(separator: ":")
                if hpParts.count == 2, let port = Int(hpParts[1]) {
                    return ProxyNode(name: name, type: .shadowsocks, server: String(hpParts[0]), port: port)
                }
            }
            return nil
        }
        
        return ProxyNode(
            name: fallbackName.isEmpty ? "SS-\(host):\(port)" : fallbackName,
            type: .shadowsocks,
            server: host,
            port: port
        )
    }
    
    private static func parseVmess(urlString: String) -> ProxyNode? {
        let b64 = urlString.replacingOccurrences(of: "vmess://", with: "")
        guard let data = Data(base64Encoded: b64),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        let ps = json["ps"] as? String ?? "VMess"
        let add = json["add"] as? String ?? ""
        let portInt: Int
        if let p = json["port"] as? Int {
            portInt = p
        } else if let pStr = json["port"] as? String, let p = Int(pStr) {
            portInt = p
        } else {
            portInt = 443
        }
        
        guard !add.isEmpty else { return nil }
        return ProxyNode(name: ps, type: .vmess, server: add, port: portInt)
    }
    
    private static func parseHysteria2(url: URL, fallbackName: String) -> ProxyNode? {
        guard let host = url.host else { return nil }
        let port = url.port ?? 443
        return ProxyNode(
            name: fallbackName.isEmpty ? "Hy2-\(host):\(port)" : fallbackName,
            type: .hysteria2,
            server: host,
            port: port
        )
    }
}

