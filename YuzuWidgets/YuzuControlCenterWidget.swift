import WidgetKit
import SwiftUI
import AppIntents

#if canImport(WidgetKit) && compiler(>=6.0)
@available(iOS 18.0, *)
public struct YuzuControlCenterWidget: ControlWidget {
    public static let kind: String = "org.yuzu.app.controlcenter.toggle"
    
    public init() {}
    
    public var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: ToggleTunnelIntent()) {
                Label("Yuzu Tunnel", systemImage: "shield.lefthalf.filled")
            }
        }
        .displayName("Yuzu VPN")
        .description("Quick toggle for Yuzu rule proxy tunnel.")
    }
}
#endif
