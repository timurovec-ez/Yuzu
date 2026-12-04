import Foundation
import NetworkExtension
import Combine

public enum TunnelConnectionStatus: String {
    case disconnected = "Disconnected"
    case connecting = "Connecting..."
    case connected = "Connected"
    case disconnecting = "Disconnecting..."
    case reasserting = "Reasserting..."
    
    public var isConnected: Bool { self == .connected }
    
    public var titleRu: String {
        switch self {
        case .connected: return "Подключено"
        case .connecting: return "Подключаем…"
        case .disconnected: return "Отключено"
        case .disconnecting: return "Отключение…"
        case .reasserting: return "Переподключение…"
        }
    }
}

public final class TunnelManager: ObservableObject {
    public static let shared = TunnelManager()
    
    @Published public var status: TunnelConnectionStatus = .disconnected
    @Published public var isStartingOrStopping: Bool = false
    @Published public var activeNode: ProxyNode?
    @Published public var currentMode: TunnelRoutingMode = .rule
    @Published public var ipAddress: String = "---"
    
    private var providerManager: NETunnelProviderManager?
    private var cancellables = Set<AnyCancellable>()
    private let storage = StorageManager.shared
    
    public init() {
        self.currentMode = storage.loadTunnelConfig().mode
        setupNotifications()
        loadTunnelProviderManager()
    }
    
    private func setupNotifications() {
        NotificationCenter.default.publisher(for: .NEVPNStatusDidChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notif in
                self?.handleStatusChanged(notif)
            }
            .store(in: &cancellables)
    }
    
    private var resolvedTunnelBundleId: String {
        if let plugInsURL = Bundle.main.builtInPlugInsURL,
           let contents = try? FileManager.default.contentsOfDirectory(at: plugInsURL, includingPropertiesForKeys: nil) {
            for url in contents where url.pathExtension == "appex" {
                if let extBundle = Bundle(url: url),
                   let nsExt = extBundle.infoDictionary?["NSExtension"] as? [String: Any],
                   (nsExt["NSExtensionPointIdentifier"] as? String) == "com.apple.networkextension.packet-tunnel",
                   let extId = extBundle.bundleIdentifier, !extId.isEmpty {
                    return extId
                }
            }
        }
        if let mainId = Bundle.main.bundleIdentifier, !mainId.isEmpty {
            return "\(mainId).tunnel"
        }
        return YuzuConstants.tunnelBundleId
    }
    
    private func loadTunnelProviderManager() {
        let appGroupAvailable = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: YuzuConstants.appGroupId) != nil
        LogManager.shared.log("App bundleId=\(Bundle.main.bundleIdentifier ?? "nil"), extId=\(resolvedTunnelBundleId), appGroup=\(appGroupAvailable)")
        
        NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let error = error {
                    LogManager.shared.log("loadAllFromPreferences error: \(error.localizedDescription)", level: "ERROR")
                }
                if let existing = managers?.first {
                    if let proto = existing.protocolConfiguration as? NETunnelProviderProtocol,
                       proto.providerBundleIdentifier != self.resolvedTunnelBundleId {
                        proto.providerBundleIdentifier = self.resolvedTunnelBundleId
                        existing.protocolConfiguration = proto
                        existing.saveToPreferences { _ in }
                    }
                    self.providerManager = existing
                    self.updateStatusFromManager(existing)
                    LogManager.shared.log("Loaded existing VPN profile: \(existing.localizedDescription ?? "Yuzu"), status=\(existing.connection.status.rawValue)")
                } else {
                    let newManager = NETunnelProviderManager()
                    let proto = NETunnelProviderProtocol()
                    proto.providerBundleIdentifier = self.resolvedTunnelBundleId
                    proto.serverAddress = YuzuConstants.tunnelServerAddress
                    newManager.protocolConfiguration = proto
                    newManager.localizedDescription = YuzuConstants.appName
                    newManager.isEnabled = true
                    newManager.saveToPreferences { saveError in
                        DispatchQueue.main.async {
                            if let saveError = saveError {
                                LogManager.shared.log("saveToPreferences (new) error: \(saveError.localizedDescription)", level: "ERROR")
                            } else {
                                LogManager.shared.log("Created new VPN profile (\(self.resolvedTunnelBundleId))")
                            }
                            self.providerManager = newManager
                        }
                    }
                }
            }
        }
    }
    
    private func handleStatusChanged(_ notification: Notification) {
        guard let connection = notification.object as? NEVPNConnection else { return }
        DispatchQueue.main.async {
            self.updateStatusFromNEStatus(connection.status)
        }
    }
    
    private func updateStatusFromManager(_ manager: NETunnelProviderManager) {
        updateStatusFromNEStatus(manager.connection.status)
    }
    
    private func updateStatusFromNEStatus(_ neStatus: NEVPNStatus) {
        LogManager.shared.log("NEVPNStatus -> \(neStatus.rawValue) (\(statusName(neStatus)))")
        switch neStatus {
        case .connected:
            status = .connected
            isStartingOrStopping = false
            SpeedMonitor.shared.startMonitoring()
            fetchPublicIP()
            fetchExtensionLogs()
            updateWidgetSharedState(connected: true)
            if #available(iOS 16.1, *) {
                LiveActivityManager.shared.startLiveActivity(node: activeNode, ipAddress: ipAddress)
            }
        case .connecting:
            status = .connecting
        case .disconnecting:
            status = .disconnecting
        case .reasserting:
            status = .reasserting
        case .disconnected, .invalid:
            status = .disconnected
            isStartingOrStopping = false
            SpeedMonitor.shared.stopMonitoring()
            ipAddress = "---"
            updateWidgetSharedState(connected: false)
            if #available(iOS 16.1, *) {
                LiveActivityManager.shared.endLiveActivity()
            }
            if #available(iOS 16.0, *), let conn = providerManager?.connection {
                conn.fetchLastDisconnectError { err in
                    if let err = err {
                        LogManager.shared.log("Last disconnect error: \(err.localizedDescription) (code=\((err as NSError).code))", level: "ERROR")
                    }
                }
            }
        @unknown default:
            status = .disconnected
            isStartingOrStopping = false
            SpeedMonitor.shared.stopMonitoring()
            updateWidgetSharedState(connected: false)
            if #available(iOS 16.1, *) {
                LiveActivityManager.shared.endLiveActivity()
            }
        }
    }
    
    private func statusName(_ s: NEVPNStatus) -> String {
        switch s {
        case .invalid: return "invalid"
        case .disconnected: return "disconnected"
        case .connecting: return "connecting"
        case .connected: return "connected"
        case .reasserting: return "reasserting"
        case .disconnecting: return "disconnecting"
        @unknown default: return "unknown"
        }
    }
    
    public func toggleTunnel() {
        toggleTunnel(with: activeNode, subscription: nil)
    }
    
    public func toggleTunnel(with node: ProxyNode?, subscription: Subscription?) {
        if status.isConnected || status == .connecting || status == .reasserting {
            stopTunnel()
        } else {
            startTunnel(with: node, subscription: subscription)
        }
    }
    
    public func startTunnel(with node: ProxyNode?, subscription: Subscription?) {
        guard let manager = providerManager else {
            LogManager.shared.log("providerManager is nil, reloading preferences...", level: "WARN")
            loadTunnelProviderManager()
            return
        }
        self.activeNode = node
        self.status = .connecting
        self.isStartingOrStopping = true
        LogManager.shared.log("Starting tunnel: node=\(node?.name ?? "nil"), mode=\(currentMode.rawValue), nodesInSub=\(subscription?.nodes.count ?? 0)")
        
        let configYaml = CitrusBridge.shared.generateCitrusConfig(
            subscription: subscription,
            activeNode: node,
            mode: currentMode
        )
        
        manager.isEnabled = true
        manager.saveToPreferences { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                LogManager.shared.log("Failed to save tunnel preferences: \(error.localizedDescription)", level: "ERROR")
                DispatchQueue.main.async {
                    self.isStartingOrStopping = false
                    self.status = .disconnected
                }
                return
            }
            
            manager.loadFromPreferences { loadError in
                if let loadError = loadError {
                    LogManager.shared.log("loadFromPreferences error: \(loadError.localizedDescription)", level: "WARN")
                }
                let options: [String: NSObject] = [
                    "configYaml": configYaml as NSString,
                    "mode": self.currentMode.rawValue as NSString
                ]
                
                do {
                    try manager.connection.startVPNTunnel(options: options)
                    LogManager.shared.log("startVPNTunnel called successfully")
                    DispatchQueue.main.async {
                        self.isStartingOrStopping = false
                        #if targetEnvironment(simulator)
                        self.status = .connected
                        SpeedMonitor.shared.startMonitoring()
                        self.ipAddress = node?.server ?? "198.18.0.1"
                        #endif
                    }
                } catch {
                    LogManager.shared.log("startVPNTunnel error: \(error.localizedDescription)", level: "ERROR")
                    DispatchQueue.main.async {
                        self.isStartingOrStopping = false
                        self.status = .disconnected
                        #if targetEnvironment(simulator)
                        self.status = .connected
                        SpeedMonitor.shared.startMonitoring()
                        self.ipAddress = node?.server ?? "198.18.0.1"
                        #endif
                    }
                }
            }
        }
    }
    
    public func stopTunnel() {
        LogManager.shared.log("Stopping tunnel...")
        guard let manager = providerManager else {
            #if targetEnvironment(simulator)
            self.status = .disconnected
            SpeedMonitor.shared.stopMonitoring()
            self.ipAddress = "---"
            #endif
            return
        }
        
        self.status = .disconnecting
        manager.connection.stopVPNTunnel()
        DispatchQueue.main.async {
            #if targetEnvironment(simulator)
            self.status = .disconnected
            SpeedMonitor.shared.stopMonitoring()
            self.ipAddress = "---"
            #endif
        }
    }
    
    public func setRoutingMode(_ mode: TunnelRoutingMode) {
        self.currentMode = mode
        var config = storage.loadTunnelConfig()
        config.mode = mode
        storage.saveTunnelConfig(config)
        
        // Notify running core
        if status.isConnected {
            Task {
                // Hot reload mode
            }
        }
    }
    
    public func fetchExtensionLogs(completion: (([String]) -> Void)? = nil) {
        guard let session = providerManager?.connection as? NETunnelProviderSession,
              let msg = "logs".data(using: .utf8) else {
            completion?([])
            return
        }
        try? session.sendProviderMessage(msg) { data in
            guard let data = data, let text = String(data: data, encoding: .utf8) else {
                completion?([])
                return
            }
            let lines = text.components(separatedBy: .newlines).filter { !$0.isEmpty }
            DispatchQueue.main.async {
                LogManager.shared.mergeExtensionLines(lines)
                completion?(lines)
            }
        }
    }
    
    private func updateWidgetSharedState(connected: Bool) {
        if let sharedDefaults = UserDefaults(suiteName: YuzuConstants.appGroupId) {
            sharedDefaults.set(connected, forKey: "yuzu_tunnel_is_connected")
            if let node = activeNode {
                sharedDefaults.set(node.name, forKey: "yuzu_active_node_name")
                sharedDefaults.set(node.flagEmoji, forKey: "yuzu_active_node_flag")
            }
        }
    }
    
    private func fetchPublicIP() {
        Task {
            guard let url = URL(string: "https://api.ipify.org") else { return }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if let ip = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) {
                    await MainActor.run { self.ipAddress = ip }
                }
            } catch {
                await MainActor.run { self.ipAddress = activeNode?.server ?? "Connected" }
            }
        }
    }
}

