import WidgetKit
import SwiftUI
import AppIntents

public struct YuzuWidgetEntry: TimelineEntry {
    public let date: Date
    public let isConnected: Bool
    public let nodeName: String
    public let nodeFlag: String
    public let usedData: String
    public let totalData: String
    public let usagePercentage: Double
    
    public init(
        date: Date = Date(),
        isConnected: Bool = false,
        nodeName: String = "Frankfurt 01",
        nodeFlag: String = "🇩🇪",
        usedData: String = "12.4 GB",
        totalData: String = "200 GB",
        usagePercentage: Double = 0.25
    ) {
        self.date = date
        self.isConnected = isConnected
        self.nodeName = nodeName
        self.nodeFlag = nodeFlag
        self.usedData = usedData
        self.totalData = totalData
        self.usagePercentage = usagePercentage
    }
}

public struct YuzuTimelineProvider: TimelineProvider {
    public init() {}
    
    public func placeholder(in context: Context) -> YuzuWidgetEntry {
        YuzuWidgetEntry()
    }
    
    public func getSnapshot(in context: Context, completion: @escaping (YuzuWidgetEntry) -> Void) {
        completion(fetchCurrentEntry())
    }
    
    public func getTimeline(in context: Context, completion: @escaping (Timeline<YuzuWidgetEntry>) -> Void) {
        let entry = fetchCurrentEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func fetchCurrentEntry() -> YuzuWidgetEntry {
        let defaults = UserDefaults(suiteName: "group.org.yuzu.app")
        let isConnected = defaults?.bool(forKey: "yuzu_tunnel_is_connected") ?? false
        let nodeName = defaults?.string(forKey: "yuzu_active_node_name") ?? "Frankfurt - Fast"
        let nodeFlag = defaults?.string(forKey: "yuzu_active_node_flag") ?? "🇩🇪"
        
        return YuzuWidgetEntry(
            date: Date(),
            isConnected: isConnected,
            nodeName: nodeName,
            nodeFlag: nodeFlag
        )
    }
}

public struct YuzuHomeWidget: Widget {
    public static let kind: String = "org.yuzu.app.widget.home"
    
    public init() {}
    
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: YuzuTimelineProvider()) { entry in
            YuzuWidgetView(entry: entry)
        }
        .configurationDisplayName("Yuzu Tunnel")
        .description("Quick VPN status and connection toggle.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

public struct YuzuWidgetView: View {
    @Environment(\.widgetFamily) var family
    public let entry: YuzuWidgetEntry
    
    public init(entry: YuzuWidgetEntry) {
        self.entry = entry
    }
    
    public var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        case .accessoryCircular:
            circularAccessory
        case .accessoryRectangular:
            rectangularAccessory
        default:
            smallWidget
        }
    }
    
    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("🍋")
                    .font(.system(size: 20))
                Spacer()
                Circle()
                    .fill(entry.isConnected ? Color(red: 0.16, green: 0.76, blue: 0.51) : Color.gray)
                    .frame(width: 8, height: 8)
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(entry.nodeFlag)
                    Text(entry.nodeName)
                        .font(.system(size: 13, weight: .bold))
                        .lineLimit(1)
                }
                
                Text(entry.isConnected ? "Connected" : "Disconnected")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            
            Button(intent: ToggleTunnelIntent()) {
                HStack {
                    Image(systemName: "power")
                        .font(.system(size: 10, weight: .bold))
                    Text(entry.isConnected ? "Stop" : "Connect")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(entry.isConnected ? Color.red.opacity(0.85) : Color(red: 0.98, green: 0.78, blue: 0.12))
                .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color(red: 0.08, green: 0.09, blue: 0.12))
    }
    
    private var mediumWidget: some View {
        HStack(spacing: 16) {
            smallWidget
                .frame(width: 140)
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Data Usage")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.secondary)
                
                ProgressView(value: entry.usagePercentage)
                    .tint(Color(red: 0.98, green: 0.78, blue: 0.12))
                
                HStack {
                    Text("\(entry.usedData) used")
                        .font(.system(size: 11, design: .monospaced))
                    Spacer()
                    Text(entry.totalData)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack {
                    Label("Rule Mode", systemImage: "arrow.triangle.branch")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
            .padding(.vertical, 6)
        }
        .padding(12)
        .background(Color(red: 0.08, green: 0.09, blue: 0.12))
    }
    
    private var circularAccessory: some View {
        ZStack {
            AccessoryWidgetBackground()
            Image(systemName: entry.isConnected ? "shield.lefthalf.filled" : "shield")
                .font(.system(size: 20))
        }
    }
    
    private var rectangularAccessory: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("YUZU VPN")
                    .font(.system(size: 10, weight: .bold))
                Text(entry.isConnected ? "\(entry.nodeFlag) Connected" : "Off")
                    .font(.system(size: 12, weight: .semibold))
            }
            Spacer()
        }
    }
}
