import Foundation
import ActivityKit
import Combine

public final class LiveActivityManager {
    public static let shared = LiveActivityManager()
    
    private var currentActivity: Activity<YuzuActivityAttributes>?
    
    public init() {}
    
    public func startLiveActivity(node: ProxyNode?, ipAddress: String) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        // End any existing activity first
        endLiveActivity()
        
        let attributes = YuzuActivityAttributes(tunnelName: "Yuzu Proxy")
        let initialState = YuzuActivityAttributes.ContentState(
            isConnected: true,
            statusText: "Connected",
            nodeName: node?.name ?? "Auto Proxy",
            nodeFlag: node?.flagEmoji ?? "🍋",
            downloadSpeed: "0 B/s",
            uploadSpeed: "0 B/s",
            ipAddress: ipAddress,
            connectedDuration: "00:00"
        )
        
        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil),
                pushType: nil
            )
            self.currentActivity = activity
        } catch {
            print("Failed to start Live Activity: \(error.localizedDescription)")
        }
    }
    
    public func updateLiveActivity(
        downloadSpeed: String,
        uploadSpeed: String,
        duration: String,
        ipAddress: String,
        node: ProxyNode?
    ) {
        guard let activity = currentActivity else { return }
        
        let updatedState = YuzuActivityAttributes.ContentState(
            isConnected: true,
            statusText: "Connected",
            nodeName: node?.name ?? "Auto Proxy",
            nodeFlag: node?.flagEmoji ?? "🍋",
            downloadSpeed: downloadSpeed,
            uploadSpeed: uploadSpeed,
            ipAddress: ipAddress,
            connectedDuration: duration
        )
        
        Task {
            await activity.update(.init(state: updatedState, staleDate: nil))
        }
    }
    
    public func endLiveActivity() {
        guard let activity = currentActivity else { return }
        let finalState = YuzuActivityAttributes.ContentState(
            isConnected: false,
            statusText: "Disconnected",
            nodeName: "Yuzu",
            nodeFlag: "🍋",
            downloadSpeed: "0 B/s",
            uploadSpeed: "0 B/s",
            ipAddress: "---",
            connectedDuration: "00:00"
        )
        
        Task {
            await activity.end(.init(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
            self.currentActivity = nil
        }
    }
}
