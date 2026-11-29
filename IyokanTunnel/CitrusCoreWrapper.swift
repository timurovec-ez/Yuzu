import Foundation
import NetworkExtension

/// Wrapper bridging the Go-based Citrus / Mihomo core to Apple's NEPacketTunnelFlow
public final class CitrusCoreWrapper {
    private var isRunning: Bool = false
    private weak var packetFlow: NEPacketTunnelFlow?
    
    public init() {}
    
    public func start(configYaml: String, packetFlow: NEPacketTunnelFlow) {
        self.packetFlow = packetFlow
        self.isRunning = true
        
        // Write config file to shared directory
        if let sharedDir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.org.iyokan.app") {
            let configFile = sharedDir.appendingPathComponent("config.yaml")
            try? configYaml.write(to: configFile, atomically: true, encoding: .utf8)
        }
        
        // Start packet reading loop for TUN
        readPacketsLoop()
    }
    
    public func stop() {
        self.isRunning = false
    }
    
    private func readPacketsLoop() {
        guard isRunning, let packetFlow = packetFlow else { return }
        
        packetFlow.readPackets { [weak self] packets, protocols in
            guard let self = self, self.isRunning else { return }
            
            // Forward packets to Citrus core TUN driver
            // In CGO / Gomobile build: CitrusProcessPackets(packets)
            
            // Continue loop
            self.readPacketsLoop()
        }
    }
}
