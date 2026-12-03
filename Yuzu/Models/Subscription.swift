import Foundation

public struct Subscription: Identifiable, Codable, Hashable {
    public let id: UUID
    public var name: String
    public var sourceUrl: String
    public var uploadBytes: Int64
    public var downloadBytes: Int64
    public var totalBytes: Int64 // Quota in bytes. If 0, unlimited
    public var expireDate: Date?
    public var resetDay: Int? // day of month when traffic resets
    public var nodes: [ProxyNode]
    public var lastUpdated: Date
    public var autoUpdateIntervalHours: Int
    public var rawYamlConfig: String?
    
    public init(
        id: UUID = UUID(),
        name: String,
        sourceUrl: String,
        uploadBytes: Int64 = 0,
        downloadBytes: Int64 = 0,
        totalBytes: Int64 = 0,
        expireDate: Date? = nil,
        resetDay: Int? = nil,
        nodes: [ProxyNode] = [],
        lastUpdated: Date = Date(),
        autoUpdateIntervalHours: Int = 24,
        rawYamlConfig: String? = nil
    ) {
        self.id = id
        self.name = name
        self.sourceUrl = sourceUrl
        self.uploadBytes = uploadBytes
        self.downloadBytes = downloadBytes
        self.totalBytes = totalBytes
        self.expireDate = expireDate
        self.resetDay = resetDay
        self.nodes = nodes
        self.lastUpdated = lastUpdated
        self.autoUpdateIntervalHours = autoUpdateIntervalHours
        self.rawYamlConfig = rawYamlConfig
    }
    
    public var usedBytes: Int64 {
        return uploadBytes + downloadBytes
    }
    
    public var usagePercentage: Double {
        guard totalBytes > 0 else { return 0.0 }
        let pct = Double(usedBytes) / Double(totalBytes)
        return min(max(pct, 0.0), 1.0)
    }
    
    public var formattedUsed: String {
        ByteCountFormatter.string(fromByteCount: usedBytes, countStyle: .file)
    }
    
    public var formattedTotal: String {
        if totalBytes <= 0 {
            return "Безлимит"
        }
        return ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file)
    }
    
    public var formattedRemaining: String {
        if totalBytes <= 0 {
            return "Безлимит"
        }
        let rem = max(0, totalBytes - usedBytes)
        return ByteCountFormatter.string(fromByteCount: rem, countStyle: .file)
    }
    
    public var formattedExpire: String {
        guard let exp = expireDate else { return "Без ограничений" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .medium
        return "Истекает: " + formatter.string(from: exp)
    }
}

