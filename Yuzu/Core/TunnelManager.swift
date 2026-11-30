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
    
    private func loadTunnelProviderManager() {
        NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let existing = managers?.first {
                    self.providerManager = existing
                    self.updateStatusFromManager(existing)
                } else {
                    let newManager = NETunnelProviderManager()
                    let proto = NETunnelProviderProtocol()
                    proto.providerBundleIdentifier = YuzuConstants.tunnelBundleId
                    proto.serverAddress = YuzuConstants.tunnelServerAddress
                    newManager.protocolConfiguration = proto
                    newManager.localizedDescription = YuzuConstants.appName
                    newManager.isEnabled = true
                    newManager.saveToPreferences { _ in
                        self.providerManager = newManager
                    }
                }
            }
        }
    }
    
    private func handleStatusChanged(_ notification: Notification) {
        guard let connection = notification.object as? NEVPNConnection else { return }
        updateStatusFromNEStatus(connection.status)
    }
    
    private func updateStatusFromManager(_ manager: NETunnelProviderManager) {
        updateStatusFromNEStatus(manager.connection.status)
    }
    
    private func updateStatusFromNEStatus(_ neStatus: NEVPNStatus) {
        switch neStatus {
        case .connected:
            status = .connected
            SpeedMonitor.shared.startMonitoring()
            fetchPublicIP()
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
            SpeedMonitor.shared.stopMonitoring()
            ipAddress = "---"
            updateWidgetSharedState(connected: false)
            if #available(iOS 16.1, *) {
                LiveActivityManager.shared.endLiveActivity()
            }
        @unknown default:
            status = .disconnected
            SpeedMonitor.shared.stopMonitoring()
            updateWidgetSharedState(connected: false)
            if #available(iOS 16.1, *) {
                LiveActivityManager.shared.endLiveActivity()
            }
        }
    }
    
    public func toggleTunnel() {
        toggleTunnel(with: activeNode, subscription: nil)
    }
    
    public func toggleTunnel(with node: ProxyNode?, subscription: Subscription?) {
        if status.isConnected {
            stopTunnel()
        } else {
            startTunnel(with: node, subscription: subscription)
        }
    }
    
    public func startTunnel(with node: ProxyNode?, subscription: Subscription?) {
        guard let manager = providerManager else { return }
        self.activeNode = node
        isStartingOrStopping = true
        
        let configYaml = CitrusBridge.shared.generateCitrusConfig(
            subscription: subscription,
            activeNode: node,
            mode: currentMode
        )
        
        manager.isEnabled = true
        manager.saveToPreferences { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                print("Failed to save tunnel preferences: \(error.localizedDescription)")
                DispatchQueue.main.async { self.isStartingOrStopping = false }
                return
            }
            
            manager.loadFromPreferences { error in
                let options: [String: NSObject] = [
                    "configYaml": configYaml as NSString,
                    "mode": self.currentMode.rawValue as NSString
                ]
                
                do {
                    try manager.connection.startVPNTunnel(options: options)
                    DispatchQueue.main.async {
                        self.isStartingOrStopping = false
                        // For preview/simulator demo fallback:
                        #if targetEnvironment(simulator)
                        self.status = .connected
                        SpeedMonitor.shared.startMonitoring()
                        self.ipAddress = node?.server ?? "198.18.0.1"
                        #endif
                    }
                } catch {
                    print("Start tunnel error: \(error.localizedDescription)")
                    DispatchQueue.main.async {
                        self.isStartingOrStopping = false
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
        guard let manager = providerManager else {
            #if targetEnvironment(simulator)
            self.status = .disconnected
            SpeedMonitor.shared.stopMonitoring()
            self.ipAddress = "---"
            #endif
            return
        }
        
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

