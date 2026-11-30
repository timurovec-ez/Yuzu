import SwiftUI

public struct SettingsView: View {
    @ObservedObject var appState: AppState
    @State private var bypassLAN = true
    @State private var blockIPv6 = true
    @State private var dnsServer = "1.1.1.1, 8.8.8.8"
    @State private var isHwidCopied = false
    
    private let identity = DeviceIdentity.shared
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            List {
                // 1. Идентификация устройства (HWID)
                Section(header: Text("Идентификация устройства (HWID)")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("HWID устройства")
                                .font(.system(size: 14, weight: .bold))
                            
                            Spacer()
                            
                            Button(action: {
                                UIPasteboard.general.string = identity.hwid
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation {
                                    isHwidCopied = true
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                    withAnimation {
                                        isHwidCopied = false
                                    }
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: isHwidCopied ? "checkmark" : "doc.on.doc")
                                        .font(.system(size: 11, weight: .bold))
                                    Text(isHwidCopied ? "Скопировано" : "Копировать")
                                        .font(.system(size: 12, weight: .bold))
                                }
                                .foregroundColor(isHwidCopied ? YuzuTheme.successGreen : YuzuTheme.primaryYuzu)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    (isHwidCopied ? YuzuTheme.successGreen : YuzuTheme.primaryYuzu).opacity(0.12)
                                )
                                .cornerRadius(8)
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
                        
                        Text("Стабильный SHA-256 отпечаток устройства по стандарту Mikan Panel. Автоматически передается в заголовке x-hwid при загрузке подписок и запросах к серверу.")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                    
                    HStack {
                        Text("Модель устройства")
                        Spacer()
                        Text(identity.deviceModel)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Операционная система")
                        Spacer()
                        Text("\(identity.deviceOS) \(identity.osVersion)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
                
                // 2. Кнопка действия (Action Button) и Быстрые команды
                Section(header: Text("Кнопка действия (Action Button)")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(YuzuTheme.primaryYuzu.opacity(0.15))
                                    .frame(width: 36, height: 36)
                                Image(systemName: "button.programmable")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(YuzuTheme.primaryYuzu)
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Action Button (iPhone 15 Pro / 16)")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Мгновенное переключение туннеля физической кнопкой")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Divider().padding(.vertical, 2)
                        
                        Text("Как настроить:")
                            .font(.system(size: 12, weight: .bold))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .top, spacing: 6) {
                                Text("1.")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Откройте «Настройки iOS» → «Кнопка действия».")
                                    .font(.system(size: 11))
                            }
                            HStack(alignment: .top, spacing: 6) {
                                Text("2.")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Пролистайте до карточки «Быстрая команда».")
                                    .font(.system(size: 11))
                            }
                            HStack(alignment: .top, spacing: 6) {
                                Text("3.")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Нажмите выбор команды → найдите «Yuzu» → выберите «Переключить туннель Yuzu».")
                                    .font(.system(size: 11))
                            }
                        }
                        .foregroundColor(.secondary)
                        
                        HStack(spacing: 10) {
                            Button(action: {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "gearshape.fill")
                                    Text("Настройки iOS")
                                }
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.gray.opacity(0.12))
                                .cornerRadius(10)
                            }
                            
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                appState.tunnel.toggleTunnel(with: appState.selectedNode, subscription: appState.activeSubscription)
                            }) {
                                HStack {
                                    Image(systemName: "bolt.fill")
                                    Text("Тест кнопки")
                                }
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(YuzuTheme.primaryYuzu)
                                .cornerRadius(10)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 4)
                }
                
                // 3. Маршрутизация и сеть
                Section(header: Text("Маршрутизация и сеть")) {
                    Toggle("Обход локальной сети (LAN)", isOn: $bypassLAN)
                    Toggle("Блокировка IPv6 (Защита от утечек)", isOn: $blockIPv6)
                    
                    HStack {
                        Text("Пользовательский DNS")
                        Spacer()
                        TextField("1.1.1.1, 8.8.8.8", text: $dnsServer)
                            .multilineTextAlignment(.trailing)
                            .font(.system(size: 14, design: .monospaced))
                    }
                }
                
                // 4. Ядро Citrus Proxy
                Section(header: Text("Ядро Citrus Proxy")) {
                    HStack {
                        Text("Версия ядра")
                        Spacer()
                        Text("Citrus v1.18.0 (Встроенное)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Локальный Mixed порт")
                        Spacer()
                        Text("\(YuzuConstants.defaultMixedPort)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("REST контроллер")
                        Spacer()
                        Text("127.0.0.1:\(YuzuConstants.defaultControllerPort)")
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
                
                // 5. О клиенте
                Section(header: Text("О приложении")) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text(YuzuConstants.appName)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(YuzuTheme.primaryYuzu)
                            
                            Text("Неофициальный клиент")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(YuzuTheme.primaryYuzu)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(YuzuTheme.primaryYuzu.opacity(0.15))
                                .cornerRadius(6)
                        }
                        
                        Text("Yuzu — независимый iOS-клиент на базе экосистемы ядра Citrus с открытым исходным кодом. Полностью совместим с Mikan Panel, Action Button и Dynamic Island.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                        
                        Text("Назван в гармонии с японской цитрусовой традицией (Yuzu, Mikan, Kabosu), с оригинальным кодом и собственным брендингом.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                    
                    HStack {
                        Text("Версия")
                        Spacer()
                        Text("\(YuzuConstants.version) (\(YuzuConstants.buildNumber))")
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
