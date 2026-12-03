import Foundation

public final class ClashYamlParser {
    /// Extracts proxy nodes from a Clash / Citrus / Mihomo YAML file
    public static func parseProxies(content: String) -> [ProxyNode] {
        var nodes: [ProxyNode] = []
        let lines = content.components(separatedBy: .newlines)
        
        var inProxiesSection = false
        var currentNodeDict: [String: String] = [:]
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.starts(with: "proxies:") {
                inProxiesSection = true
                continue
            }
            
            // Check if we reached another top-level section
            if inProxiesSection && !line.starts(with: " ") && !line.starts(with: "\t") && trimmed.contains(":") {
                // End of proxies section
                if !currentNodeDict.isEmpty {
                    if let node = buildNode(from: currentNodeDict) {
                        nodes.append(node)
                    }
                    currentNodeDict.removeAll()
                }
                inProxiesSection = false
                break
            }
            
            guard inProxiesSection else { continue }
            
            if trimmed.starts(with: "- ") {
                if !currentNodeDict.isEmpty {
                    if let node = buildNode(from: currentNodeDict) {
                        nodes.append(node)
                    }
                    currentNodeDict.removeAll()
                }
                
                // Parse line "- name: ..." or "- {name: ...}"
                let entry = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                if entry.starts(with: "{") && entry.hasSuffix("}") {
                    parseInlineDict(entry, into: &currentNodeDict)
                    if let node = buildNode(from: currentNodeDict) {
                        nodes.append(node)
                    }
                    currentNodeDict.removeAll()
                } else {
                    parseKeyValue(entry, into: &currentNodeDict)
                }
            } else if trimmed.contains(":") {
                parseKeyValue(trimmed, into: &currentNodeDict)
            }
        }
        
        if !currentNodeDict.isEmpty {
            if let node = buildNode(from: currentNodeDict) {
                nodes.append(node)
            }
        }
        
        return nodes
    }
    
    private static func parseKeyValue(_ line: String, into dict: inout [String: String]) {
        let parts = line.split(separator: ":", maxSplits: 1)
        guard parts.count == 2 else { return }
        let key = parts[0].trimmingCharacters(in: .whitespaces)
        let val = parts[1].trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        dict[key] = val
    }
    
    private static func parseInlineDict(_ line: String, into dict: inout [String: String]) {
        var clean = line
        if clean.hasPrefix("{") { clean.removeFirst() }
        if clean.hasSuffix("}") { clean.removeLast() }
        
        let pairs = clean.split(separator: ",")
        for pair in pairs {
            let kv = pair.split(separator: ":", maxSplits: 1)
            guard kv.count == 2 else { continue }
            let k = kv[0].trimmingCharacters(in: .whitespaces)
            let v = kv[1].trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
            dict[k] = v
        }
    }
    
    private static func buildNode(from dict: [String: String]) -> ProxyNode? {
        guard let name = dict["name"], let server = dict["server"] else { return nil }
        let port = Int(dict["port"] ?? "443") ?? 443
        let typeStr = dict["type"]?.lowercased() ?? "vless"
        
        let type: ProxyProtocolType
        switch typeStr {
        case "vless": type = .vless
        case "vmess": type = .vmess
        case "trojan": type = .trojan
        case "ss", "shadowsocks": type = .shadowsocks
        case "hysteria2", "hy2": type = .hysteria2
        case "tuic": type = .tuic
        case "anytls": type = .anytls
        case "wireguard": type = .wireguard
        case "socks5": type = .socks5
        case "http": type = .http
        default: type = .unknown
        }
        
        return ProxyNode(name: name, type: type, server: server, port: port, details: dict)
    }
}

