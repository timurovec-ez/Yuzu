import SwiftUI

public struct ConnectionSwitchCard: View {
    @ObservedObject var tunnel: TunnelManager
    @ObservedObject var speed: SpeedMonitor
    public let onToggle: () -> Void
    
    public init(tunnel: TunnelManager, speed: SpeedMonitor, onToggle: @escaping () -> Void) {
        self.tunnel = tunnel
        self.speed = speed
        self.onToggle = onToggle
    }
    
    public var body: some View {
        HStack(spacing: 16) {
            // Status and details
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(tunnel.status.isConnected ? IyokanTheme.successGreen : Color.gray.opacity(0.5))
                        .frame(width: 10, height: 10)
                        .scaleEffect(tunnel.status.isConnected ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: tunnel.status.isConnected)
                    
                    Text(tunnel.status.rawValue)
                        .font(.system(size: 18, weight: .bold))
                }
                
                HStack(spacing: 12) {
                    if tunnel.status.isConnected {
                        Label(tunnel.ipAddress, systemImage: "network")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.secondary)
                        
                        Label(speed.formattedDuration, systemImage: "clock")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.secondary)
                    } else {
                        Text("Tap to connect rule tunnel")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Big tactile power switch button
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .fill(tunnel.status.isConnected ? IyokanTheme.successGreen : IyokanTheme.primaryOrange)
                        .frame(width: 58, height: 58)
                        .shadow(
                            color: (tunnel.status.isConnected ? IyokanTheme.successGreen : IyokanTheme.primaryOrange).opacity(0.4),
                            radius: 10,
                            x: 0,
                            y: 5
                        )
                    
                    if tunnel.isStartingOrStopping {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "power")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(18)
        .iyokanCard()
    }
}

public struct ScaleButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
