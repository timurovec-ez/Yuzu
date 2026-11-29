import AppIntents

public struct YuzuShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ToggleTunnelIntent(),
            phrases: [
                "Toggle \(.applicationName) Tunnel",
                "Connect \(.applicationName)",
                "Disconnect \(.applicationName)",
                "Switch \(.applicationName) VPN"
            ],
            shortTitle: "Toggle Yuzu",
            systemImageName: "shield.lefthalf.filled"
        )
    }
}
