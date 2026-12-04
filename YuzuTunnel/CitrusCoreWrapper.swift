import Foundation
import NetworkExtension
#if canImport(CitrusCore)
import CitrusCore
#endif

/// Wrapper bridging the Go-based Citrus / Mihomo core to Apple's NEPacketTunnelFlow
public final class CitrusCoreWrapper: NSObject {
    private var isRunning: Bool = false
    private weak var packetFlow: NEPacketTunnelFlow?
    
    public override init() {
        super.init()
    }
    
    public func start(configYaml: String, packetFlow: NEPacketTunnelFlow) {
        self.packetFlow = packetFlow
        self.isRunning = true
        
        let homeDir: String
        if let sharedDir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.org.yuzu.app") {
            homeDir = sharedDir.path
            let configFile = sharedDir.appendingPathComponent("config.yaml")
            try? configYaml.write(to: configFile, atomically: true, encoding: .utf8)
            LogManager.shared.log("[CitrusCore] Saved config.yaml to \(configFile.path)")
        } else {
            homeDir = NSTemporaryDirectory()
            LogManager.shared.log("[CitrusCore] App Group container unavailable, using tmp", level: "WARN")
        }
        
        let tunFd = resolveTunnelFileDescriptor(packetFlow: packetFlow)
        LogManager.shared.log("[CitrusCore] Resolved TUN file descriptor: \(tunFd)")
        
        #if canImport(CitrusCore)
        let finalYaml = injectTunConfig(into: configYaml, fd: tunFd)
        CitruscoreSetLogCallback(GoLogAdapter())
        var err: NSError?
        CitruscoreStart(homeDir, finalYaml, &err)
        if let err = err {
            LogManager.shared.log("[CitrusCore] Start failed: \(err.localizedDescription)", level: "ERROR")
        } else {
            LogManager.shared.log("[CitrusCore] Go Citrus core started successfully!")
        }
        #else
        LogManager.shared.log("[CitrusCore] CitrusCore.xcframework is NOT linked! Packets cannot be forwarded.", level: "ERROR")
        readPacketsLoop()
        #endif
    }
    
    public func stop() {
        self.isRunning = false
        #if canImport(CitrusCore)
        CitruscoreStop()
        LogManager.shared.log("[CitrusCore] Go Citrus core stopped")
        #endif
    }
    
    private func resolveTunnelFileDescriptor(packetFlow: NEPacketTunnelFlow) -> Int32 {
        if let fd = packetFlow.value(forKeyPath: "socket.fileDescriptor") as? Int32, fd > 0 {
            return fd
        }
        // Fallback: scan open file descriptors for utun socket
        var buf = [CChar](repeating: 0, count: Int(IFNAMSIZ))
        for fd: Int32 in 3..<1024 {
            var len = socklen_t(buf.count)
            // SYSPROTO_CONTROL = 2, UTUN_OPT_IFNAME = 2
            if getsockopt(fd, 2, 2, &buf, &len) == 0 {
                let name = String(cString: buf)
                if name.hasPrefix("utun") {
                    return fd
                }
            }
        }
        return -1
    }
    
    private func injectTunConfig(into yaml: String, fd: Int32) -> String {
        guard fd > 0 else {
            LogManager.shared.log("[CitrusCore] Invalid TUN fd (\(fd))", level: "ERROR")
            return yaml
        }
        // Strip any existing top-level tun: block from subscription YAML
        var filtered: [String] = []
        var skippingTun = false
        for line in yaml.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if !line.hasPrefix(" ") && !line.hasPrefix("\t") && trimmed.hasPrefix("tun:") {
                skippingTun = true
                continue
            }
            if skippingTun {
                if !line.isEmpty && !line.hasPrefix(" ") && !line.hasPrefix("\t") {
                    skippingTun = false
                } else {
                    continue
                }
            }
            filtered.append(line)
        }
        let tunBlock = """
        tun:
          enable: true
          file-descriptor: \(fd)
          stack: gvisor
          auto-route: false
          auto-detect-interface: true
          dns-hijack:
            - any:53
        
        """
        return tunBlock + filtered.joined(separator: "\n")
    }
    
    private func readPacketsLoop() {
        guard isRunning, let packetFlow = packetFlow else { return }
        packetFlow.readPackets { [weak self] _, _ in
            guard let self = self, self.isRunning else { return }
            self.readPacketsLoop()
        }
    }
}

#if canImport(CitrusCore)
private final class GoLogAdapter: NSObject, CitruscoreLogCallbackProtocol {
    func onLog(_ level: String?, payload: String?) {
        let lvl = (level ?? "INFO").uppercased()
        let msg = payload ?? ""
        LogManager.shared.log("[Citrus] \(msg)", level: lvl)
    }
}
#endif
