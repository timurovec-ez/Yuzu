import Foundation

public enum IyokanConstants {
    public static let appName = "Iyokan"
    public static let appSubTitle = "Citrus-powered rule tunnel"
    public static let version = "1.0.0"
    public static let buildNumber = "1"
    
    public static let appGroupId = "group.org.iyokan.app"
    public static let tunnelBundleId = "org.iyokan.app.tunnel"
    public static let tunnelServerAddress = "198.18.0.1"
    public static let tunnelSubnetMask = "255.255.0.0"
    
    public static let defaultDnsServers = ["1.1.1.1", "8.8.8.8", "9.9.9.9"]
    public static let defaultMixedPort: UInt16 = 7890
    public static let defaultControllerPort: UInt16 = 9090
    public static let defaultDelayTestUrl = "http://cp.cloudflare.com/generate_204"
    public static let defaultDelayTimeoutSeconds: TimeInterval = 4.0
}
