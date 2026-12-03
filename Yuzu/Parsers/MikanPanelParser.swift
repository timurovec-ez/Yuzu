import Foundation

public final class MikanPanelParser {
    public struct UserInfo {
        public var upload: Int64
        public var download: Int64
        public var total: Int64
        public var expire: Date?
    }
    
    /// Parses standard subscription-userinfo header:
    /// "upload=1234567; download=7654321; total=107374182400; expire=1735689600"
    public static func parseUserInfoHeader(_ header: String) -> UserInfo {
        var upload: Int64 = 0
        var download: Int64 = 0
        var total: Int64 = 0
        var expire: Date? = nil
        
        let pairs = header.split(separator: ";")
        for pair in pairs {
            let item = pair.trimmingCharacters(in: .whitespaces)
            let kv = item.split(separator: "=", maxSplits: 1)
            guard kv.count == 2 else { continue }
            let key = kv[0].lowercased()
            let val = String(kv[1])
            
            switch key {
            case "upload":
                upload = Int64(val) ?? 0
            case "download":
                download = Int64(val) ?? 0
            case "total":
                total = Int64(val) ?? 0
            case "expire":
                if let sec = TimeInterval(val), sec > 0 {
                    expire = Date(timeIntervalSince1970: sec)
                }
            default:
                break
            }
        }
        
        return UserInfo(upload: upload, download: download, total: total, expire: expire)
    }
    
    /// Parses Mikan / Citrus JSON response or base64 raw profile
    public static func parseContent(_ content: String, defaultName: String, url: String, userInfo: UserInfo?) -> Subscription {
        var nodes: [ProxyNode] = []
        
        // 1. Try Base64 decode (standard v2ray/shadowsocks format)
        if let base64Data = Data(base64Encoded: content.trimmingCharacters(in: .whitespacesAndNewlines)),
           let decodedString = String(data: base64Data, encoding: .utf8) {
            nodes = UriParser.parseMultiple(text: decodedString)
        }
        
        // 2. If not base64 or failed, try direct URI lines
        if nodes.isEmpty {
            nodes = UriParser.parseMultiple(text: content)
        }
        
        // 3. Fallback: Parse Clash/Citrus YAML proxies
        var rawYaml: String? = nil
        if nodes.isEmpty {
            nodes = ClashYamlParser.parseProxies(content: content)
            if !nodes.isEmpty {
                rawYaml = content
            }
        }
        
        return Subscription(
            name: defaultName,
            sourceUrl: url,
            uploadBytes: userInfo?.upload ?? 0,
            downloadBytes: userInfo?.download ?? 0,
            totalBytes: userInfo?.total ?? 0,
            expireDate: userInfo?.expire,
            resetDay: nil,
            nodes: nodes,
            lastUpdated: Date(),
            rawYamlConfig: rawYaml
        )
    }
}

