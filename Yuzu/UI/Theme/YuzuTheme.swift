import SwiftUI

public struct YuzuTheme {
    // Yuzu (柚子) iconic citrus palette
    public static let primaryYuzu = Color(red: 0.98, green: 0.78, blue: 0.12) // #FACC15 (Vibrant Yuzu Gold)
    public static let primaryYuzuDark = Color(red: 0.88, green: 0.65, blue: 0.08)
    public static let citrusLime = Color(red: 0.52, green: 0.82, blue: 0.22) // #85D138
    public static let successGreen = Color(red: 0.16, green: 0.76, blue: 0.51) // #29C282
    public static let warningAmber = Color(red: 0.98, green: 0.60, blue: 0.10)
    public static let warningYellow = Color(red: 0.98, green: 0.75, blue: 0.18)
    public static let dangerRed = Color(red: 0.94, green: 0.27, blue: 0.27)
    
    // Backgrounds & Surfaces (Material 3 Dark / Expressive)
    public static let backgroundDark = Color(red: 0.06, green: 0.07, blue: 0.09) // #0F1217
    public static let cardSurfaceDark = Color(red: 0.11, green: 0.13, blue: 0.17) // #1C212B
    public static let cardSurfaceElevated = Color(red: 0.15, green: 0.18, blue: 0.24) // #262E3D
    public static let borderDark = Color(red: 0.22, green: 0.25, blue: 0.32)
    
    // Gradients
    public static let citrusGradient = LinearGradient(
        colors: [primaryYuzu, citrusLime],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    public static let activeGlow = LinearGradient(
        colors: [successGreen.opacity(0.8), successGreen.opacity(0.2)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

public struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var elevation: CGFloat = 16
    
    public func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? YuzuTheme.cardSurfaceDark : Color.white)
            .cornerRadius(elevation)
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.06), radius: 8, x: 0, y: 4)
    }
}

public extension View {
    func yuzuCard(elevation: CGFloat = 16) -> some View {
        modifier(CardModifier(elevation: elevation))
    }
}

