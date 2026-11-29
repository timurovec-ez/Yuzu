import SwiftUI

public struct SettingsView: View {
    @ObservedObject var appState: AppState
    @State private var bypassLAN = true
    @State private var blockIPv6 = true
    @State private var dnsServer = "1.1.1.1, 8.8.8.8"
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            List {
                Section(header: Text("Routing & Tunneling")) {
                    Toggle("Bypass Local Area Network (LAN)", isOn: $bypassLAN)
                    Toggle("Block IPv6 (Leak Protection)", isOn: $blockIPv6)
                    
                    HStack {
                        Text("Custom DNS")
                        Spacer()
                        TextField("1.1.1.1, 8.8.8.8", text: $dnsServer)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 14, design: .monospaced))
                    }
                }
                
                Section(header: Text("Citrus Proxy Core")) {
                    HStack {
                        Text("Core Version")
                        Spacer()
                        Text("Citrus v1.18.0 (Embedded)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Local SOCKS5/HTTP Port")
                        Spacer()
                        Text("\(IyokanConstants.defaultMixedPort)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("REST Controller")
                        Spacer()
                        Text("127.0.0.1:\(IyokanConstants.defaultControllerPort)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("About & Independence")) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(IyokanConstants.appName)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(IyokanTheme.primaryOrange)
                        
                        Text("Iyokan is an independent, open-source rule-based tunnel client for iOS, compatible with Mikan Panel and the Citrus core ecosystem.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                        
                        Text("Named in harmony with Mikan and Kabosu, following the Japanese citrus tradition, while using original branding and code.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                    
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("\(IyokanConstants.version) (\(IyokanConstants.buildNumber))")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
