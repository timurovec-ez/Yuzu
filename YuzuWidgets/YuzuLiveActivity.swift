import ActivityKit
import WidgetKit
import SwiftUI
import AppIntents

public struct YuzuLiveActivity: Widget {
    public init() {}
    
    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: YuzuActivityAttributes.self) { context in
            // Lock Screen / Notification Center Banner
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.98, green: 0.78, blue: 0.12).opacity(0.2))
                            .frame(width: 36, height: 36)
                        Text("🍋")
                            .font(.system(size: 18))
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(context.state.nodeFlag)
                            Text(context.state.nodeName)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                        
                        HStack(spacing: 8) {
                            Circle()
                                .fill(context.state.isConnected ? Color(red: 0.16, green: 0.76, blue: 0.51) : Color.gray)
                                .frame(width: 7, height: 7)
                            Text(context.state.statusText)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            Text("•")
                                .foregroundColor(.white.opacity(0.4))
                            Text(context.state.ipAddress)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    // Quick Action Button
                    Button(intent: ToggleTunnelIntent()) {
                        Image(systemName: "power")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.red.opacity(0.8))
                            .clipShape(Circle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // Speed & Duration metrics
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(red: 0.16, green: 0.76, blue: 0.51))
                        Text(context.state.downloadSpeed)
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(red: 0.98, green: 0.78, blue: 0.12))
                        Text(context.state.uploadSpeed)
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.6))
                        Text(context.state.connectedDuration)
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.08))
                .cornerRadius(10)
            }
            .padding(14)
            .background(Color(red: 0.08, green: 0.09, blue: 0.12))
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded View (Long Press)
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Text("🍋")
                            .font(.system(size: 16))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(context.state.nodeFlag + " " + context.state.nodeName)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Text(context.state.ipAddress)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding(.leading, 4)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Button(intent: ToggleTunnelIntent()) {
                        Text("Stop")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.85))
                            .cornerRadius(12)
                    }
                    .padding(.trailing, 4)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(Color(red: 0.16, green: 0.76, blue: 0.51))
                            Text(context.state.downloadSpeed)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(Color(red: 0.98, green: 0.78, blue: 0.12))
                            Text(context.state.uploadSpeed)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        Text(context.state.connectedDuration)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.horizontal, 6)
                    .padding(.top, 4)
                }
            } compactLeading: {
                HStack(spacing: 3) {
                    Text("🍋")
                        .font(.system(size: 12))
                    Circle()
                        .fill(context.state.isConnected ? Color(red: 0.16, green: 0.76, blue: 0.51) : Color.gray)
                        .frame(width: 5, height: 5)
                }
            } compactTrailing: {
                Text(context.state.downloadSpeed)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.16, green: 0.76, blue: 0.51))
            } minimal: {
                Text("🍋")
                    .font(.system(size: 12))
            }
        }
    }
}
