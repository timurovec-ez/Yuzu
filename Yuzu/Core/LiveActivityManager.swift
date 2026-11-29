import Foundation
import ActivityKit
import Combine

@available(iOS 16.1, *)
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
            if #available(iOS 16.2, *) {
                let content = ActivityContent(state: initialState, staleDate: nil)
                self.currentActivity = try Activity.request(attributes: attributes, content: content, pushType: nil)
            } else {
                self.currentActivity = try Activity.request(attributes: attributes, contentState: initialState, pushType: nil)
            }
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
            if #available(iOS 16.2, *) {
                await activity.update(ActivityContent(state: updatedState, staleDate: nil))
            } else {
                await activity.update(using: updatedState)
            }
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
            if #available(iOS 16.2, *) {
                await activity.end(ActivityContent(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
            } else {
                await activity.end(using: finalState, dismissalPolicy: .immediate)
            }
            self.currentActivity = nil
        }
    }
}
