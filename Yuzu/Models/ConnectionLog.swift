import Foundation

public struct ConnectionLog: Identifiable, Codable, Hashable {
    public let id: UUID
    public let host: String
    public let port: Int
    public let network: String // tcp, udp
    public let rule: String
    public let outbound: String
    public let uploadBytes: Int64
    public let downloadBytes: Int64
    public let timestamp: Date
    public var isClosed: Bool
    
    public init(
        id: UUID = UUID(),
        host: String,
        port: Int,
        network: String = "tcp",
        rule: String,
        outbound: String,
        uploadBytes: Int64 = 0,
        downloadBytes: Int64 = 0,
        timestamp: Date = Date(),
        isClosed: Bool = false
    ) {
        self.id = id
        self.host = host
        self.port = port
        self.network = network
        self.rule = rule
        self.outbound = outbound
        self.uploadBytes = uploadBytes
        self.downloadBytes = downloadBytes
        self.timestamp = timestamp
        self.isClosed = isClosed
    }
}

