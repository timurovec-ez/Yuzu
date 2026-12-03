import SwiftUI
import Combine

// MARK: - Hex Color Helper
public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - Mikan Material 3 Theme Models
public enum AppDarkMode: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    
    public var id: String { rawValue }
    
    public var titleRu: String {
        switch self {
        case .system: return "Системная"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }
    
    public var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

public enum AppThemePalette: String, CaseIterable, Identifiable {
    case clash = "clash"
    case rose = "rose"
    case violet = "violet"
    case blue = "blue"
    case amber = "amber"
    case mint = "mint"
    case graphite = "graphite"
    
    public var id: String { rawValue }
    
    public var titleRu: String {
        switch self {
        case .clash: return "Стандартная"
        case .rose: return "Розовая"
        case .violet: return "Фиолетовая"
        case .blue: return "Синяя"
        case .amber: return "Янтарная"
        case .mint: return "Мятная"
        case .graphite: return "Графитовая"
        }
    }
    
    public var previewColor: Color {
        switch self {
        case .clash: return Color(hex: 0xFFB779)
        case .rose: return Color(hex: 0xFFB1C8)
        case .violet: return Color(hex: 0xD0BCFF)
        case .blue: return Color(hex: 0xAFC6FF)
        case .amber: return Color(hex: 0xFFBC42)
        case .mint: return Color(hex: 0x70DCC4)
        case .graphite: return Color(hex: 0xBCC8D6)
        }
    }
}

public struct M3ColorTokens {
    public let background: Color
    public let surface: Color
    public let surfaceContainerLow: Color
    public let surfaceContainer: Color
    public let surfaceContainerHigh: Color
    public let primary: Color
    public let onPrimary: Color
    public let primaryContainer: Color
    public let onPrimaryContainer: Color
    public let secondary: Color
    public let secondaryContainer: Color
    public let onSecondaryContainer: Color
    public let onSurface: Color
    public let onSurfaceVariant: Color
    public let outlineVariant: Color
}

// MARK: - ThemeManager
public final class ThemeManager: ObservableObject {
    public static let shared = ThemeManager()
    
    @Published public var darkMode: AppDarkMode {
        didSet { UserDefaults.standard.set(darkMode.rawValue, forKey: "yuzu_theme_dark_mode") }
    }
    
    @Published public var palette: AppThemePalette {
        didSet { UserDefaults.standard.set(palette.rawValue, forKey: "yuzu_theme_palette") }
    }
    
    @Published public var trueBlack: Bool {
        didSet { UserDefaults.standard.set(trueBlack, forKey: "yuzu_theme_true_black") }
    }
    
    private init() {
        let dmRaw = UserDefaults.standard.string(forKey: "yuzu_theme_dark_mode") ?? AppDarkMode.dark.rawValue
        self.darkMode = AppDarkMode(rawValue: dmRaw) ?? .dark
        
        let palRaw = UserDefaults.standard.string(forKey: "yuzu_theme_palette") ?? AppThemePalette.clash.rawValue
        self.palette = AppThemePalette(rawValue: palRaw) ?? .clash
        
        self.trueBlack = UserDefaults.standard.bool(forKey: "yuzu_theme_true_black")
    }
    
    public func tokens(for colorScheme: ColorScheme) -> M3ColorTokens {
        let isDark: Bool
        switch darkMode {
        case .system: isDark = (colorScheme == .dark)
        case .light: isDark = false
        case .dark: isDark = true
        }
        
        var base = Self.baseTokens(palette: palette, isDark: isDark)
        if isDark && trueBlack {
            base = M3ColorTokens(
                background: Color(hex: 0x000000),
                surface: Color(hex: 0x050505),
                surfaceContainerLow: Color(hex: 0x080808),
                surfaceContainer: Color(hex: 0x0D0D0D),
                surfaceContainerHigh: Color(hex: 0x161616),
                primary: base.primary,
                onPrimary: base.onPrimary,
                primaryContainer: base.primaryContainer,
                onPrimaryContainer: base.onPrimaryContainer,
                secondary: base.secondary,
                secondaryContainer: Color(hex: 0x181818),
                onSecondaryContainer: base.onSecondaryContainer,
                onSurface: base.onSurface,
                onSurfaceVariant: base.onSurfaceVariant,
                outlineVariant: Color(hex: 0x1E1E1E)
            )
        }
        return base
    }
    
    private static func baseTokens(palette: AppThemePalette, isDark: Bool) -> M3ColorTokens {
        switch (palette, isDark) {
        // 1. Clash / Mikan Default (Obsidian-Emerald & Warm Apricot)
        case (.clash, true):
            return M3ColorTokens(
                background: Color(hex: 0x101813),
                surface: Color(hex: 0x101813),
                surfaceContainerLow: Color(hex: 0x17211B),
                surfaceContainer: Color(hex: 0x1E2B22),
                surfaceContainerHigh: Color(hex: 0x26352B),
                primary: Color(hex: 0xFFB779),
                onPrimary: Color(hex: 0x4F2500),
                primaryContainer: Color(hex: 0x6F3800),
                onPrimaryContainer: Color(hex: 0xFFDCBE),
                secondary: Color(hex: 0xA5D5B5),
                secondaryContainer: Color(hex: 0x2A3B30),
                onSecondaryContainer: Color(hex: 0xC1F1D0),
                onSurface: Color(hex: 0xE1EBE0),
                onSurfaceVariant: Color(hex: 0xBDCBBE),
                outlineVariant: Color(hex: 0x3F4D42)
            )
        case (.clash, false):
            return M3ColorTokens(
                background: Color(hex: 0xF7FAF5),
                surface: Color(hex: 0xF7FAF5),
                surfaceContainerLow: Color(hex: 0xF1F5EE),
                surfaceContainer: Color(hex: 0xECEFE9),
                surfaceContainerHigh: Color(hex: 0xE3E8DF),
                primary: Color(hex: 0x914600),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xFFDCBE),
                onPrimaryContainer: Color(hex: 0x2F1400),
                secondary: Color(hex: 0x3D664B),
                secondaryContainer: Color(hex: 0xCBEAD4),
                onSecondaryContainer: Color(hex: 0x102A1A),
                onSurface: Color(hex: 0x17211B),
                onSurfaceVariant: Color(hex: 0x455348),
                outlineVariant: Color(hex: 0xC4D0C5)
            )
            
        // 2. Rose (Розовая)
        case (.rose, true):
            return M3ColorTokens(
                background: Color(hex: 0x1A1114),
                surface: Color(hex: 0x1A1114),
                surfaceContainerLow: Color(hex: 0x22181C),
                surfaceContainer: Color(hex: 0x281D21),
                surfaceContainerHigh: Color(hex: 0x33262A),
                primary: Color(hex: 0xFFB1C8),
                onPrimary: Color(hex: 0x66002A),
                primaryContainer: Color(hex: 0x94003E),
                onPrimaryContainer: Color(hex: 0xFFD9E2),
                secondary: Color(hex: 0xE5BDC7),
                secondaryContainer: Color(hex: 0x5C3F48),
                onSecondaryContainer: Color(hex: 0xFFD9E2),
                onSurface: Color(hex: 0xF0DEE2),
                onSurfaceVariant: Color(hex: 0xD5C2C6),
                outlineVariant: Color(hex: 0x514347)
            )
        case (.rose, false):
            return M3ColorTokens(
                background: Color(hex: 0xFFF8F9),
                surface: Color(hex: 0xFFF8F9),
                surfaceContainerLow: Color(hex: 0xFFF0F4),
                surfaceContainer: Color(hex: 0xF9E9ED),
                surfaceContainerHigh: Color(hex: 0xF2E1E6),
                primary: Color(hex: 0xC0265A),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xFFD9E2),
                onPrimaryContainer: Color(hex: 0x3F0018),
                secondary: Color(hex: 0x76565F),
                secondaryContainer: Color(hex: 0xFFD9E2),
                onSecondaryContainer: Color(hex: 0x2C151C),
                onSurface: Color(hex: 0x22191C),
                onSurfaceVariant: Color(hex: 0x514347),
                outlineVariant: Color(hex: 0xD5C2C6)
            )
            
        // 3. Violet (Фиолетовая)
        case (.violet, true):
            return M3ColorTokens(
                background: Color(hex: 0x141218),
                surface: Color(hex: 0x141218),
                surfaceContainerLow: Color(hex: 0x1D1B22),
                surfaceContainer: Color(hex: 0x221F28),
                surfaceContainerHigh: Color(hex: 0x2B2832),
                primary: Color(hex: 0xD0BCFF),
                onPrimary: Color(hex: 0x381E72),
                primaryContainer: Color(hex: 0x4F378B),
                onPrimaryContainer: Color(hex: 0xEADDFF),
                secondary: Color(hex: 0xD0C1E9),
                secondaryContainer: Color(hex: 0x504260),
                onSecondaryContainer: Color(hex: 0xECDFFF),
                onSurface: Color(hex: 0xE6E0E9),
                onSurfaceVariant: Color(hex: 0xCAC4D0),
                outlineVariant: Color(hex: 0x49454F)
            )
        case (.violet, false):
            return M3ColorTokens(
                background: Color(hex: 0xFEF7FF),
                surface: Color(hex: 0xFEF7FF),
                surfaceContainerLow: Color(hex: 0xF8F1FF),
                surfaceContainer: Color(hex: 0xF0E9FA),
                surfaceContainerHigh: Color(hex: 0xE9E1F3),
                primary: Color(hex: 0x7C3AED),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xEADDFF),
                onPrimaryContainer: Color(hex: 0x260058),
                secondary: Color(hex: 0x68548A),
                secondaryContainer: Color(hex: 0xECDFFF),
                onSecondaryContainer: Color(hex: 0x23143B),
                onSurface: Color(hex: 0x1D1B20),
                onSurfaceVariant: Color(hex: 0x49454F),
                outlineVariant: Color(hex: 0xCAC4D0)
            )
            
        // 4. Blue (Синяя)
        case (.blue, true):
            return M3ColorTokens(
                background: Color(hex: 0x11131A),
                surface: Color(hex: 0x11131A),
                surfaceContainerLow: Color(hex: 0x191C25),
                surfaceContainer: Color(hex: 0x1E222D),
                surfaceContainerHigh: Color(hex: 0x282C39),
                primary: Color(hex: 0xAFC6FF),
                onPrimary: Color(hex: 0x002D6B),
                primaryContainer: Color(hex: 0x0E479A),
                onPrimaryContainer: Color(hex: 0xD9E2FF),
                secondary: Color(hex: 0xC4C8E8),
                secondaryContainer: Color(hex: 0x444A68),
                onSecondaryContainer: Color(hex: 0xE0E4FF),
                onSurface: Color(hex: 0xE2E2EC),
                onSurfaceVariant: Color(hex: 0xC4C6D4),
                outlineVariant: Color(hex: 0x444753)
            )
        case (.blue, false):
            return M3ColorTokens(
                background: Color(hex: 0xF9FAFF),
                surface: Color(hex: 0xF9FAFF),
                surfaceContainerLow: Color(hex: 0xF0F4FF),
                surfaceContainer: Color(hex: 0xEAF0FF),
                surfaceContainerHigh: Color(hex: 0xE1E8FA),
                primary: Color(hex: 0x2563EB),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xD9E2FF),
                onPrimaryContainer: Color(hex: 0x001A41),
                secondary: Color(hex: 0x5B6180),
                secondaryContainer: Color(hex: 0xE0E4FF),
                onSecondaryContainer: Color(hex: 0x161B36),
                onSurface: Color(hex: 0x1A1B22),
                onSurfaceVariant: Color(hex: 0x444753),
                outlineVariant: Color(hex: 0xC4C6D4)
            )
            
        // 5. Amber (Янтарная)
        case (.amber, true):
            return M3ColorTokens(
                background: Color(hex: 0x18130B),
                surface: Color(hex: 0x18130B),
                surfaceContainerLow: Color(hex: 0x211B11),
                surfaceContainer: Color(hex: 0x272015),
                surfaceContainerHigh: Color(hex: 0x322A1E),
                primary: Color(hex: 0xFFBC42),
                onPrimary: Color(hex: 0x482A00),
                primaryContainer: Color(hex: 0x684000),
                onPrimaryContainer: Color(hex: 0xFFDFA3),
                secondary: Color(hex: 0xDFC393),
                secondaryContainer: Color(hex: 0x574420),
                onSecondaryContainer: Color(hex: 0xFCDFAF),
                onSurface: Color(hex: 0xEDE1D2),
                onSurfaceVariant: Color(hex: 0xD1C5B4),
                outlineVariant: Color(hex: 0x4E4639)
            )
        case (.amber, false):
            return M3ColorTokens(
                background: Color(hex: 0xFFF9F0),
                surface: Color(hex: 0xFFF9F0),
                surfaceContainerLow: Color(hex: 0xFBF2DF),
                surfaceContainer: Color(hex: 0xF2E9D6),
                surfaceContainerHigh: Color(hex: 0xEAE1CF),
                primary: Color(hex: 0x8A5A00),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xFFDFA3),
                onPrimaryContainer: Color(hex: 0x2B1700),
                secondary: Color(hex: 0x705B36),
                secondaryContainer: Color(hex: 0xFCDFAF),
                onSecondaryContainer: Color(hex: 0x271900),
                onSurface: Color(hex: 0x201B13),
                onSurfaceVariant: Color(hex: 0x4E4639),
                outlineVariant: Color(hex: 0xD1C5B4)
            )
            
        // 6. Mint (Мятная)
        case (.mint, true):
            return M3ColorTokens(
                background: Color(hex: 0x0E1513),
                surface: Color(hex: 0x0E1513),
                surfaceContainerLow: Color(hex: 0x161E1B),
                surfaceContainer: Color(hex: 0x1C2522),
                surfaceContainerHigh: Color(hex: 0x252F2C),
                primary: Color(hex: 0x70DCC4),
                onPrimary: Color(hex: 0x00382E),
                primaryContainer: Color(hex: 0x005345),
                onPrimaryContainer: Color(hex: 0xA8F2DF),
                secondary: Color(hex: 0xB2CCC0),
                secondaryContainer: Color(hex: 0x344C43),
                onSecondaryContainer: Color(hex: 0xCDE9DC),
                onSurface: Color(hex: 0xDEE5E1),
                onSurfaceVariant: Color(hex: 0xBFC9C3),
                outlineVariant: Color(hex: 0x3F4944)
            )
        case (.mint, false):
            return M3ColorTokens(
                background: Color(hex: 0xF5FBF8),
                surface: Color(hex: 0xF5FBF8),
                surfaceContainerLow: Color(hex: 0xEDF8F4),
                surfaceContainer: Color(hex: 0xE5F1ED),
                surfaceContainerHigh: Color(hex: 0xDDE9E5),
                primary: Color(hex: 0x00856F),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xA8F2DF),
                onPrimaryContainer: Color(hex: 0x002019),
                secondary: Color(hex: 0x4B635A),
                secondaryContainer: Color(hex: 0xCDE9DC),
                onSecondaryContainer: Color(hex: 0x082018),
                onSurface: Color(hex: 0x171D1B),
                onSurfaceVariant: Color(hex: 0x3F4944),
                outlineVariant: Color(hex: 0xBFC9C3)
            )
            
        // 7. Graphite (Графитовая)
        case (.graphite, true):
            return M3ColorTokens(
                background: Color(hex: 0x121417),
                surface: Color(hex: 0x121417),
                surfaceContainerLow: Color(hex: 0x1A1C20),
                surfaceContainer: Color(hex: 0x202328),
                surfaceContainerHigh: Color(hex: 0x292C32),
                primary: Color(hex: 0xBCC8D6),
                onPrimary: Color(hex: 0x26323E),
                primaryContainer: Color(hex: 0x3D4855),
                onPrimaryContainer: Color(hex: 0xD8E5F5),
                secondary: Color(hex: 0xC2C7D1),
                secondaryContainer: Color(hex: 0x41474F),
                onSecondaryContainer: Color(hex: 0xDDE3ED),
                onSurface: Color(hex: 0xE3E4E8),
                onSurfaceVariant: Color(hex: 0xC4C6CC),
                outlineVariant: Color(hex: 0x44474E)
            )
        case (.graphite, false):
            return M3ColorTokens(
                background: Color(hex: 0xF8F9FB),
                surface: Color(hex: 0xF8F9FB),
                surfaceContainerLow: Color(hex: 0xF0F3F7),
                surfaceContainer: Color(hex: 0xEAEEF2),
                surfaceContainerHigh: Color(hex: 0xE3E8ED),
                primary: Color(hex: 0x54616F),
                onPrimary: Color(hex: 0xFFFFFF),
                primaryContainer: Color(hex: 0xD8E5F5),
                onPrimaryContainer: Color(hex: 0x111C27),
                secondary: Color(hex: 0x59606A),
                secondaryContainer: Color(hex: 0xDDE3ED),
                onSecondaryContainer: Color(hex: 0x161C24),
                onSurface: Color(hex: 0x1A1C1F),
                onSurfaceVariant: Color(hex: 0x44474E),
                outlineVariant: Color(hex: 0xC4C6CC)
            )
        }
    }
}

// MARK: - Dynamic Theme Compatibility Accessors
public struct YuzuTheme {
    public static var primaryYuzu: Color {
        ThemeManager.shared.palette.previewColor
    }
    public static let successGreen = Color(hex: 0x10C27D)
    public static let warningAmber = Color(hex: 0xF59E0B)
    public static let warningYellow = Color(hex: 0xFBBF24)
    public static let dangerRed = Color(hex: 0xEF4444)
    
    public static let canvasLight = Color(hex: 0xF7FAF5)
    public static let canvasDark = Color(hex: 0x101813)
    public static let cardSurfaceLight = Color(hex: 0xEBF0E8)
    public static let cardSurfaceDark = Color(hex: 0x1E2B22)
    public static let borderSubtleLight = Color.black.opacity(0.06)
    public static let borderSubtleDark = Color.white.opacity(0.08)
    
    public static var citrusGradient: LinearGradient {
        LinearGradient(
            colors: [primaryYuzu, primaryYuzu.opacity(0.75)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    public static let powerGreenGradient = LinearGradient(
        colors: [Color(hex: 0x10C27D), Color(hex: 0x059669)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    public static var powerIdleGradient: LinearGradient {
        LinearGradient(
            colors: [primaryYuzu, primaryYuzu.opacity(0.85)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

public struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    @ObservedObject private var theme = ThemeManager.shared
    var cornerRadius: CGFloat = 24
    
    public func body(content: Content) -> some View {
        let t = theme.tokens(for: colorScheme)
        return content
            .background(t.surfaceContainer)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(t.outlineVariant.opacity(0.35), lineWidth: 1)
            )
    }
}

public extension View {
    func yuzuCard(elevation: CGFloat = 24) -> some View {
        modifier(CardModifier(cornerRadius: elevation))
    }
}

// MARK: - Material 3 Expressive 12-Lobe Scallop / Cookie Shape
public struct M3ScallopCookieShape: Shape {
    public var lobes: Int = 12
    public var amplitude: CGFloat = 0.065
    
    public init(lobes: Int = 12, amplitude: CGFloat = 0.065) {
        self.lobes = lobes
        self.amplitude = amplitude
    }
    
    public func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let baseRadius = min(rect.width, rect.height) * 0.5 * (1.0 - amplitude)
        let amp = min(rect.width, rect.height) * 0.5 * amplitude
        let steps = 180
        var path = Path()
        for i in 0...steps {
            let theta = (Double(i) / Double(steps)) * 2.0 * Double.pi
            let r = baseRadius + amp * CGFloat(cos(Double(lobes) * theta))
            let pt = CGPoint(
                x: center.x + r * CGFloat(cos(theta)),
                y: center.y + r * CGFloat(sin(theta))
            )
            if i == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }
        }
        path.closeSubpath()
        return path
    }
}
