import Foundation
import UIKit
import CommonCrypto

public enum YuzuConstants {
    public static let appName = "Yuzu"
    public static let appSubTitle = "Citrus-powered rule tunnel"
    public static let appSubTitleRu = "Туннель правил на ядре Citrus"
    public static let version = "1.0.0"
    public static let buildNumber = "1"
    
    public static let appGroupId = "group.org.yuzu.app"
    public static let tunnelBundleId = "org.yuzu.app.tunnel"
    public static let tunnelServerAddress = "198.18.0.1"
    public static let tunnelSubnetMask = "255.255.0.0"
    
    public static let defaultDnsServers = ["1.1.1.1", "8.8.8.8", "9.9.9.9"]
    public static let defaultMixedPort: UInt16 = 7890
    public static let defaultControllerPort: UInt16 = 9090
    public static let defaultDelayTestUrl = "http://cp.cloudflare.com/generate_204"
    public static let defaultDelayTimeoutSeconds: TimeInterval = 4.0
}

/**
 * Stable device identifiers sent with subscription HTTP requests (Mikan panel / Pasar-style HWID contract).
 * Matches com.github.kr328.clash.common.util.SubscriptionDeviceHeaders
 */
public struct DeviceIdentity {
    public static let shared = DeviceIdentity()
    
    public static let headerHwid = "x-hwid"
    public static let headerDeviceOs = "x-device-os"
    public static let headerVerOs = "x-ver-os"
    public static let headerDeviceModel = "x-device-model"
    public static let headerAppVersion = "x-app-version"
    
    public let hwid: String
    public let deviceOS: String = "iOS"
    public let osVersion: String
    public let deviceModel: String
    public let appVersion: String = YuzuConstants.version
    
    private init() {
        let pkg = "org.yuzu.app"
        let defaults = UserDefaults.standard
        let rawId: String
        if let saved = defaults.string(forKey: "yuzu_device_stable_id"), !saved.isEmpty {
            rawId = saved
        } else {
            let vendor = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
            rawId = vendor
            defaults.set(rawId, forKey: "yuzu_device_stable_id")
        }
        
        let hwidRaw = "cf|\(pkg)|\(rawId)"
        self.hwid = Self.sha256Hex(hwidRaw)
        self.osVersion = UIDevice.current.systemVersion
        self.deviceModel = UIDevice.current.model
    }
    
    public var headerMap: [String: String] {
        [
            Self.headerHwid: hwid,
            "X-HWID": hwid,
            Self.headerDeviceOs: deviceOS,
            Self.headerVerOs: osVersion,
            Self.headerDeviceModel: deviceModel,
            Self.headerAppVersion: appVersion,
            "User-Agent": "MikanApp/1.0.0 (iOS \(osVersion); \(deviceModel); HWID \(hwid)) ClashMeta/1.18.0 Yuzu/\(appVersion)"
        ]
    }
    
    public func applyHeaders(to request: inout URLRequest) {
        for (header, value) in headerMap {
            request.setValue(value, forHTTPHeaderField: header)
        }
    }
    
    private static func sha256Hex(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return "" }
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &digest)
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
