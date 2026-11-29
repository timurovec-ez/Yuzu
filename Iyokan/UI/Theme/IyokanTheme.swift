import SwiftUI

public struct IyokanTheme {
    // Citrus-inspired palette
    public static let primaryOrange = Color(red: 1.0, green: 0.44, blue: 0.21) // #FF7036 (Iyokan Orange)
    public static let primaryOrangeDark = Color(red: 0.92, green: 0.35, blue: 0.14)
    public static let accentAmber = Color(red: 1.0, green: 0.72, blue: 0.0) // #FFB800
    public static let successGreen = Color(red: 0.16, green: 0.76, blue: 0.51) // #29C282
    public static let warningYellow = Color(red: 0.98, green: 0.75, blue: 0.18)
    public static let dangerRed = Color(red: 0.94, green: 0.27, blue: 0.27)
    
    // Backgrounds & Surfaces (Material 3 Dark / Expressive)
    public static let backgroundDark = Color(red: 0.06, green: 0.07, blue: 0.09) // #0F1217
    public static let cardSurfaceDark = Color(red: 0.11, green: 0.13, blue: 0.17) // #1C212B
    public static let cardSurfaceElevated = Color(red: 0.15, green: 0.18, blue: 0.24) // #262E3D
    public static let borderDark = Color(red: 0.22, green: 0.25, blue: 0.32)
    
    // Gradients
    public static let citrusGradient = LinearGradient(
        colors: [primaryOrange, accentAmber],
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
            .background(colorScheme == .dark ? IyokanTheme.cardSurfaceDark : Color.white)
            .cornerRadius(elevation)
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.06), radius: 8, x: 0, y: 4)
    }
}

public extension View {
    func iyokanCard(elevation: CGFloat = 16) -> some View {
        modifier(CardModifier(elevation: elevation))
    }
}
