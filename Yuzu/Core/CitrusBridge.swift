import Foundation

public final class CitrusBridge {
    public static let shared = CitrusBridge()
    
    private let baseURL = URL(string: "http://127.0.0.1:\(YuzuConstants.defaultControllerPort)")!
    private let session = URLSession(configuration: .default)
    
    /// Generates a valid Citrus/Mihomo YAML config for the active subscription and routing rules
    public func generateCitrusConfig(
        subscription: Subscription?,
        activeNode: ProxyNode?,
        mode: TunnelRoutingMode,
        dnsServers: [String] = YuzuConstants.defaultDnsServers
    ) -> String {
        if let raw = subscription?.rawYamlConfig, !raw.isEmpty {
            var lines = raw.components(separatedBy: .newlines)
            var hasMode = false
            var hasController = false
            for i in lines.indices {
                let t = lines[i].trimmingCharacters(in: .whitespaces)
                if t.hasPrefix("mode:") {
                    lines[i] = "mode: \(mode.rawValue)"
                    hasMode = true
                } else if t.hasPrefix("external-controller:") {
                    lines[i] = "external-controller: 127.0.0.1:\(YuzuConstants.defaultControllerPort)"
                    hasController = true
                }
            }
            var prefix = ""
            if !hasMode { prefix += "mode: \(mode.rawValue)\n" }
            if !hasController { prefix += "external-controller: 127.0.0.1:\(YuzuConstants.defaultControllerPort)\n" }
            return prefix + lines.joined(separator: "\n")
        }
        var yaml = """
        mixed-port: \(YuzuConstants.defaultMixedPort)
        allow-lan: false
        mode: \(mode.rawValue)
        log-level: info
        ipv6: false
        external-controller: 127.0.0.1:\(YuzuConstants.defaultControllerPort)
        
        dns:
          enable: true
          listen: 127.0.0.1:1053
          enhanced-mode: fake-ip
          fake-ip-range: 198.18.0.1/16
          nameserver:
        """
        
        for dns in dnsServers {
            yaml += "\n    - \(dns)"
        }
        
        yaml += "\n\nproxies:"
        
        let nodes = subscription?.nodes ?? (activeNode != nil ? [activeNode!] : [])
        if nodes.isEmpty {
            // Default placeholder direct proxy
            yaml += "\n  - name: DIRECT\n    type: direct"
        } else {
            for node in nodes {
                yaml += "\n  - name: \"\(node.name.replacingOccurrences(of: "\"", with: "\\\""))\""
                yaml += "\n    type: \(node.type.rawValue)"
                yaml += "\n    server: \(node.server)"
                yaml += "\n    port: \(node.port)"
                
                for (k, v) in node.details {
                    guard k != "name" && k != "type" && k != "server" && k != "port" else { continue }
                    if let intVal = Int(v) {
                        yaml += "\n    \(k): \(intVal)"
                    } else if v.lowercased() == "true" || v.lowercased() == "false" {
                        yaml += "\n    \(k): \(v.lowercased())"
                    } else {
                        yaml += "\n    \(k): \"\(v)\""
                    }
                }
            }
        }
        
        // Proxy Groups
        yaml += "\n\nproxy-groups:"
        yaml += "\n  - name: PROXY"
        yaml += "\n    type: select"
        yaml += "\n    proxies:"
        if nodes.isEmpty {
            yaml += "\n      - DIRECT"
        } else {
            for node in nodes {
                yaml += "\n      - \"\(node.name.replacingOccurrences(of: "\"", with: "\\\""))\""
            }
        }
        
        // Auto Fallback Group
        yaml += "\n  - name: AUTO"
        yaml += "\n    type: url-test"
        yaml += "\n    url: http://cp.cloudflare.com/generate_204"
        yaml += "\n    interval: 300"
        yaml += "\n    proxies:"
        if nodes.isEmpty {
            yaml += "\n      - DIRECT"
        } else {
            for node in nodes {
                yaml += "\n      - \"\(node.name.replacingOccurrences(of: "\"", with: "\\\""))\""
            }
        }
        
        // Rules
        yaml += """
        
        rules:
          - DOMAIN-KEYWORD,google,PROXY
          - DOMAIN-KEYWORD,telegram,PROXY
          - DOMAIN-KEYWORD,twitter,PROXY
          - DOMAIN-KEYWORD,x.com,PROXY
          - DOMAIN-KEYWORD,youtube,PROXY
          - DOMAIN-KEYWORD,instagram,PROXY
          - DOMAIN-KEYWORD,facebook,PROXY
          - DOMAIN-KEYWORD,github,PROXY
          - GEOIP,CN,DIRECT
          - GEOIP,RU,DIRECT
          - MATCH,PROXY
        """
        
        return yaml
    }
    
    // MARK: - REST API Calls
    public func fetchVersion() async throws -> String {
        let url = baseURL.appendingPathComponent("version")
        let (data, _) = try await session.data(from: url)
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let ver = json["version"] as? String {
            return ver
        }
        return "Citrus Core (Embedded)"
    }
    
    public func changeProxy(group: String, proxyName: String) async throws {
        let encodedGroup = group.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? group
        let url = baseURL.appendingPathComponent("proxies").appendingPathComponent(encodedGroup)
        var req = URLRequest(url: url)
        req.httpMethod = "PUT"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: String] = ["name": proxyName]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        _ = try await session.data(for: req)
    }
    
    public func closeAllConnections() async throws {
        let url = baseURL.appendingPathComponent("connections")
        var req = URLRequest(url: url)
        req.httpMethod = "DELETE"
        _ = try await session.data(for: req)
    }
}

