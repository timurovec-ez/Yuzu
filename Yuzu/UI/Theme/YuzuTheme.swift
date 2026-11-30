import SwiftUI

public struct YuzuTheme {
    // Mikan / Citrus & Yuzu (柚子) iconic citrus palette
    public static let primaryYuzu = Color(red: 1.0, green: 0.58, blue: 0.0) // #FF9400 Vibrant Citrus Orange
    public static let primaryYuzuDark = Color(red: 0.90, green: 0.48, blue: 0.0)
    public static let citrusGold = Color(red: 0.98, green: 0.75, blue: 0.12) // #FACC1E Pomelo Yellow-Gold
    public static let citrusLime = Color(red: 0.52, green: 0.82, blue: 0.22) // #85D138
    public static let successGreen = Color(red: 0.06, green: 0.76, blue: 0.49) // #10C27D Emerald Connected
    public static let warningAmber = Color(red: 0.98, green: 0.60, blue: 0.10)
    public static let warningYellow = Color(red: 0.98, green: 0.75, blue: 0.18)
    public static let dangerRed = Color(red: 0.94, green: 0.27, blue: 0.27)
    
    // Expressive Surfaces (Material 3 Canvas & Containers)
    public static let canvasLight = Color(red: 0.965, green: 0.973, blue: 0.984) // #F6F8FB
    public static let canvasDark = Color(red: 0.07, green: 0.08, blue: 0.10) // #121419
    
    public static let cardSurfaceLight = Color(red: 1.0, green: 1.0, blue: 1.0)
    public static let cardSurfaceDark = Color(red: 0.11, green: 0.125, blue: 0.155) // #1C2028
    public static let cardSurfaceElevated = Color(red: 0.14, green: 0.16, blue: 0.20)
    
    public static let surfaceContainerLowLight = Color(red: 0.94, green: 0.95, blue: 0.97)
    public static let surfaceContainerLowDark = Color(red: 0.10, green: 0.11, blue: 0.14)
    
    public static let borderSubtleLight = Color.black.opacity(0.06)
    public static let borderSubtleDark = Color.white.opacity(0.08)
    
    // Gradients
    public static let citrusGradient = LinearGradient(
        colors: [primaryYuzu, citrusGold],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    public static let powerGreenGradient = LinearGradient(
        colors: [Color(red: 0.08, green: 0.82, blue: 0.52), Color(red: 0.02, green: 0.64, blue: 0.40)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    public static let powerIdleGradient = LinearGradient(
        colors: [Color(red: 0.98, green: 0.62, blue: 0.10), Color(red: 0.90, green: 0.45, blue: 0.05)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    public static let activeGlow = LinearGradient(
        colors: [successGreen.opacity(0.8), successGreen.opacity(0.2)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

public struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var cornerRadius: CGFloat = 24
    
    public func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : YuzuTheme.cardSurfaceLight)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(colorScheme == .dark ? YuzuTheme.borderSubtleDark : YuzuTheme.borderSubtleLight, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.04), radius: 10, x: 0, y: 4)
    }
}

public extension View {
    func yuzuCard(elevation: CGFloat = 24) -> some View {
        modifier(CardModifier(cornerRadius: elevation))
    }
}
