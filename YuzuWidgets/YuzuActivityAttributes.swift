import ActivityKit
import Foundation

@available(iOS 16.1, *)
public struct YuzuActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var isConnected: Bool
        public var statusText: String
        public var nodeName: String
        public var nodeFlag: String
        public var downloadSpeed: String
        public var uploadSpeed: String
        public var ipAddress: String
        public var connectedDuration: String
        
        public init(
            isConnected: Bool,
            statusText: String,
            nodeName: String,
            nodeFlag: String,
            downloadSpeed: String,
            uploadSpeed: String,
            ipAddress: String,
            connectedDuration: String
        ) {
            self.isConnected = isConnected
            self.statusText = statusText
            self.nodeName = nodeName
            self.nodeFlag = nodeFlag
            self.downloadSpeed = downloadSpeed
            self.uploadSpeed = uploadSpeed
            self.ipAddress = ipAddress
            self.connectedDuration = connectedDuration
        }
    }
    
    public var tunnelName: String
    
    public init(tunnelName: String = "Yuzu Tunnel") {
        self.tunnelName = tunnelName
    }
}
