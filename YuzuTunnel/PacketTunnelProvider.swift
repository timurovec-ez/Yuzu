import Foundation
import NetworkExtension

open class PacketTunnelProvider: NEPacketTunnelProvider {
    
    private var citrusWrapper: CitrusCoreWrapper?
    
    open override func startTunnel(options: [String : NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        let configYaml = options?["configYaml"] as? String ?? ""
        LogManager.shared.log("[TunnelExt] startTunnel called, config bytes=\(configYaml.utf8.count)")
        
        // 1. Setup IPv4 TUN Network Settings
        let tunnelNetworkSettings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "198.18.0.1")
        
        let ipv4Settings = NEIPv4Settings(addresses: ["198.18.0.2"], subnetMasks: ["255.255.255.252"])
        ipv4Settings.includedRoutes = [NEIPv4Route.default()]
        
        // Exclude local area networks
        ipv4Settings.excludedRoutes = [
            NEIPv4Route(destinationAddress: "10.0.0.0", subnetMask: "255.0.0.0"),
            NEIPv4Route(destinationAddress: "172.16.0.0", subnetMask: "255.240.0.0"),
            NEIPv4Route(destinationAddress: "192.168.0.0", subnetMask: "255.255.0.0"),
            NEIPv4Route(destinationAddress: "127.0.0.0", subnetMask: "255.0.0.0")
        ]
        tunnelNetworkSettings.ipv4Settings = ipv4Settings
        
        // 2. DNS Settings (routed into TUN so Citrus DNS/Fake-IP handles queries)
        let dnsSettings = NEDNSSettings(servers: ["198.18.0.1"])
        dnsSettings.matchDomains = [""]
        tunnelNetworkSettings.dnsSettings = dnsSettings
        
        // 3. Set MTU
        tunnelNetworkSettings.mtu = 4096
        
        setTunnelNetworkSettings(tunnelNetworkSettings) { [weak self] error in
            if let error = error {
                LogManager.shared.log("[TunnelExt] setTunnelNetworkSettings error: \(error.localizedDescription)", level: "ERROR")
                completionHandler(error)
                return
            }
            
            LogManager.shared.log("[TunnelExt] Tunnel network settings applied, starting Citrus core...")
            self?.startCitrusCore(configYaml: configYaml)
            completionHandler(nil)
        }
    }
    
    private func startCitrusCore(configYaml: String) {
        citrusWrapper = CitrusCoreWrapper()
        citrusWrapper?.start(
            configYaml: configYaml,
            packetFlow: self.packetFlow
        )
    }
    
    open override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        LogManager.shared.log("[TunnelExt] stopTunnel called, reason=\(reason.rawValue)")
        citrusWrapper?.stop()
        citrusWrapper = nil
        completionHandler()
    }
    
    open override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        guard let message = String(data: messageData, encoding: .utf8) else {
            completionHandler?(nil)
            return
        }
        
        if message == "status" {
            let response = "running".data(using: .utf8)
            completionHandler?(response)
        } else if message == "logs" {
            let text = LogManager.shared.entries.suffix(150).joined(separator: "\n")
            completionHandler?(text.data(using: .utf8))
        } else {
            completionHandler?(nil)
        }
    }
}
