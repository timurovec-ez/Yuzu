import AppIntents

public struct YuzuShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ToggleTunnelIntent(),
            phrases: [
                "Переключить \(.applicationName)",
                "Включить \(.applicationName)",
                "Отключить \(.applicationName)",
                "Запустить туннель \(.applicationName)",
                "Остановить туннель \(.applicationName)",
                "Toggle \(.applicationName) Tunnel",
                "Connect \(.applicationName)",
                "Disconnect \(.applicationName)",
                "Switch \(.applicationName) VPN"
            ],
            shortTitle: "Переключить Yuzu",
            systemImageName: "shield.fill"
        )
    }
}
