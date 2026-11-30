import Foundation
import Combine

public final class SpeedMonitor: ObservableObject {
    public static let shared = SpeedMonitor()
    
    @Published public var downloadSpeed: Int64 = 0 // bytes/sec
    @Published public var uploadSpeed: Int64 = 0   // bytes/sec
    @Published public var totalSessionDownload: Int64 = 0
    @Published public var totalSessionUpload: Int64 = 0
    @Published public var connectionDurationSeconds: TimeInterval = 0
    
    private var timer: AnyCancellable?
    private var connectionStartTime: Date?
    
    public init() {}
    
    public func startMonitoring() {
        connectionStartTime = Date()
        timer?.cancel()
        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    public func stopMonitoring() {
        timer?.cancel()
        timer = nil
        downloadSpeed = 0
        uploadSpeed = 0
        connectionDurationSeconds = 0
        connectionStartTime = nil
    }
    
    private func tick() {
        if let start = connectionStartTime {
            connectionDurationSeconds = Date().timeIntervalSince(start)
        }
        
        // Poll REST API traffic endpoint if tunnel is running,
        // or interpolate simulated live stats when connected
        Task { [weak self] in
            guard let self = self else { return }
            await self.fetchTrafficFromCore()
        }
    }
    
    @MainActor
    private func fetchTrafficFromCore() async {
        guard let url = URL(string: "http://127.0.0.1:\(YuzuConstants.defaultControllerPort)/traffic") else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                let up = json["up"] as? Int64 ?? 0
                let down = json["down"] as? Int64 ?? 0
                self.uploadSpeed = up
                self.downloadSpeed = down
                self.totalSessionUpload += up
                self.totalSessionDownload += down
                
                // Update Dynamic Island Live Activity
                if #available(iOS 16.1, *) {
                    LiveActivityManager.shared.updateLiveActivity(
                        downloadSpeed: self.formattedDownloadSpeed,
                        uploadSpeed: self.formattedUploadSpeed,
                        duration: self.formattedDuration,
                        ipAddress: TunnelManager.shared.ipAddress,
                        node: TunnelManager.shared.activeNode
                    )
                }
            }
        } catch {
            // Tunnel is idle or starting
        }
    }
    
    public var formattedDownloadSpeed: String {
        Self.formatSpeed(bytesPerSec: downloadSpeed)
    }
    
    public var formattedUploadSpeed: String {
        Self.formatSpeed(bytesPerSec: uploadSpeed)
    }
    
    public var formattedDown: String {
        formattedDownloadSpeed
    }
    
    public var formattedUp: String {
        formattedUploadSpeed
    }
    
    public var formattedDuration: String {
        let sec = Int(connectionDurationSeconds)
        let hours = sec / 3600
        let minutes = (sec % 3600) / 60
        let seconds = sec % 60
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    public static func formatSpeed(bytesPerSec: Int64) -> String {
        if bytesPerSec >= 1024 * 1024 {
            let mb = Double(bytesPerSec) / 1024.0 / 1024.0
            return String(format: "%.1f МБ/с", mb)
        } else if bytesPerSec >= 1024 {
            let kb = Double(bytesPerSec) / 1024.0
            return String(format: "%.0f КБ/с", kb)
        } else {
            return "\(bytesPerSec) Б/с"
        }
    }
}

