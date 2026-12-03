import SwiftUI

public struct SettingsView: View {
    @ObservedObject var appState: AppState
    @ObservedObject private var theme = ThemeManager.shared
    @State private var bypassLAN = true
    @State private var blockIPv6 = true
    @State private var dnsServer = "1.1.1.1, 8.8.8.8"
    @State private var isHwidCopied = false
    @Environment(\.colorScheme) var colorScheme
    
    private let identity = DeviceIdentity.shared
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return NavigationView {
            List {
                // 1. Приложение (Тема и Диагностика)
                Section(header: Text("Приложение")) {
                    NavigationLink(destination: ThemeAppearanceView()) {
                        HStack(spacing: 12) {
                            Image(systemName: "paintpalette.fill")
                                .foregroundColor(t.primary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Тема")
                                    .font(.system(size: 15, weight: .medium))
                                Text("\(theme.palette.titleRu) · \(theme.darkMode.titleRu)\(theme.trueBlack ? " · AMOLED" : "")")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    
                    NavigationLink(destination: ConnectionsView(appState: appState)) {
                        HStack(spacing: 12) {
                            Image(systemName: "waveform.path.ecg")
                                .foregroundColor(t.primary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Журнал и диагностика")
                                    .font(.system(size: 15, weight: .medium))
                                Text("Логи ядра, туннеля и активные сокеты")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                
                // 2. Идентификация устройства (HWID)
                Section(header: Text("HWID устройства")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Идентификатор (x-hwid)")
                                .font(.system(size: 14, weight: .semibold))
                            
                            Spacer()
                            
                            Button(action: {
                                UIPasteboard.general.string = identity.hwid
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation { isHwidCopied = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                    withAnimation { isHwidCopied = false }
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: isHwidCopied ? "checkmark" : "doc.on.doc")
                                        .font(.system(size: 11, weight: .bold))
                                    Text(isHwidCopied ? "Скопировано" : "Копировать")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .foregroundColor(isHwidCopied ? YuzuTheme.successGreen : t.onSecondaryContainer)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(isHwidCopied ? YuzuTheme.successGreen.opacity(0.15) : t.secondaryContainer)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(BorderlessButtonStyle())
                        }
                        
                        Text(identity.hwid)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.gray.opacity(0.08))
                            .cornerRadius(8)
                    }
                    .padding(.vertical, 4)
                    
                    HStack {
                        Text("Модель")
                        Spacer()
                        Text(identity.deviceModel)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Система")
                        Spacer()
                        Text("\(identity.deviceOS) \(identity.osVersion)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
                
                // 3. Маршрутизация и сеть
                Section(header: Text("Параметры VPN")) {
                    Toggle("Обход локальной сети (LAN)", isOn: $bypassLAN)
                    Toggle("Блокировка IPv6", isOn: $blockIPv6)
                    
                    HStack {
                        Text("DNS серверы")
                        Spacer()
                        TextField("1.1.1.1, 8.8.8.8", text: $dnsServer)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 14, design: .monospaced))
                    }
                }
                
                // 4. О приложении
                Section(header: Text("О приложении")) {
                    HStack {
                        Text("Приложение")
                        Spacer()
                        Text("\(YuzuConstants.appName) \(YuzuConstants.version) (\(YuzuConstants.buildNumber))")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Ядро")
                        Spacer()
                        Text("Citrus (Mihomo)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Mikan-Style Appearance / Theme Screen
public struct ThemeAppearanceView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.colorScheme) var colorScheme
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                // 1. Dark Mode 3-Segment Pill (Авто | Светлая | Тёмная)
                HStack(spacing: 0) {
                    ForEach(AppDarkMode.allCases) { mode in
                        let selected = (theme.darkMode == mode)
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                theme.darkMode = mode
                            }
                        }) {
                            Text(mode == .system ? "Авто" : mode.titleRu)
                                .font(.system(size: 14, weight: selected ? .semibold : .regular))
                                .foregroundColor(selected ? t.onSecondaryContainer : t.onSurface)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(selected ? t.secondaryContainer : Color.clear)
                        }
                    }
                }
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(t.outlineVariant, lineWidth: 1)
                )
                
                // 2. Palette Section
                VStack(alignment: .leading, spacing: 6) {
                    Text("Цвет темы")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(t.onSurface)
                    Text("Палитра: \(theme.palette.titleRu)")
                        .font(.system(size: 12))
                        .foregroundColor(t.onSurfaceVariant)
                }
                
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(AppThemePalette.allCases) { pal in
                        paletteCard(pal, tokens: t)
                    }
                }
                
                // 3. True Black AMOLED Toggle
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Чисто чёрный режим")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(t.onSurface)
                        Text("Использует чёрные поверхности в тёмной теме для OLED-экранов.")
                            .font(.system(size: 12))
                            .foregroundColor(t.onSurfaceVariant)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $theme.trueBlack)
                        .labelsHidden()
                }
                .padding(16)
                .background(t.surfaceContainer)
                .cornerRadius(20)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 110)
        }
        .background(t.background.ignoresSafeArea())
        .navigationTitle("Тема")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private func paletteCard(_ pal: AppThemePalette, tokens t: M3ColorTokens) -> some View {
        let isSelected = (theme.palette == pal)
        let palDark = paletteColors(pal)
        return Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.2)) {
                theme.palette = pal
            }
        }) {
            VStack(spacing: 10) {
                // 4-quadrant Mikan pie swatch
                ZStack {
                    Circle()
                        .fill(palDark.bg)
                        .frame(width: 44, height: 44)
                    
                    HStack(spacing: 0) {
                        VStack(spacing: 0) {
                            palDark.light.frame(width: 22, height: 22)
                            palDark.container.frame(width: 22, height: 22)
                        }
                        VStack(spacing: 0) {
                            palDark.accent.frame(width: 22, height: 22)
                            palDark.dark.frame(width: 22, height: 22)
                        }
                    }
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                }
                
                Text(pal.titleRu)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(t.onSurface)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(palDark.cardBg.opacity(colorScheme == .dark ? 0.28 : 0.7))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? t.primary : t.outlineVariant.opacity(0.35), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func paletteColors(_ pal: AppThemePalette) -> (light: Color, accent: Color, dark: Color, container: Color, bg: Color, cardBg: Color) {
        switch pal {
        case .clash:
            return (Color(hex: 0xCBEAD4), Color(hex: 0x914600), Color(hex: 0xFFB779), Color(hex: 0xE3EAE0), Color(hex: 0x101813), Color(hex: 0xEBF0E8))
        case .blue:
            return (Color(hex: 0xD9E2FF), Color(hex: 0x2563EB), Color(hex: 0x0E479A), Color(hex: 0xEAF0FF), Color(hex: 0x11131A), Color(hex: 0xF0F4FF))
        case .violet:
            return (Color(hex: 0xEADDFF), Color(hex: 0x7C3AED), Color(hex: 0x4F378B), Color(hex: 0xF0E9FA), Color(hex: 0x141218), Color(hex: 0xF8F1FF))
        case .rose:
            return (Color(hex: 0xFFD9E2), Color(hex: 0xC0265A), Color(hex: 0x94003E), Color(hex: 0xF9E9ED), Color(hex: 0x1A1114), Color(hex: 0xFFF0F4))
        case .amber:
            return (Color(hex: 0xFFDFA3), Color(hex: 0x8A5A00), Color(hex: 0x684000), Color(hex: 0xF2E9D6), Color(hex: 0x18130B), Color(hex: 0xFBF2DF))
        case .mint:
            return (Color(hex: 0xA8F2DF), Color(hex: 0x00856F), Color(hex: 0x005345), Color(hex: 0xE5F1ED), Color(hex: 0x0E1513), Color(hex: 0xEDF8F4))
        case .graphite:
            return (Color(hex: 0xD8E5F5), Color(hex: 0x54616F), Color(hex: 0x3D4855), Color(hex: 0xEAEEF2), Color(hex: 0x121417), Color(hex: 0xF0F3F7))
        }
    }
}
