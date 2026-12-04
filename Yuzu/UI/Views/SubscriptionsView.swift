import SwiftUI

public struct SubscriptionsView: View {
    @ObservedObject var appState: AppState
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) var colorScheme
    
    private let isTabRoot: Bool
    @State private var inputUrl: String = ""
    @State private var customName: String = ""
    @State private var errorMessage: String?
    
    public init(appState: AppState, isTabRoot: Bool = false) {
        self.appState = appState
        self.isTabRoot = isTabRoot
    }
    
    public var body: some View {
        let t = theme.tokens(for: colorScheme)
        return NavigationView {
            ZStack {
                t.background
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        // Add Subscription Card (Material 3)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Добавить подписку")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(t.onSurface)
                            
                            TextField("Ссылка на подписку (URL)...", text: $inputUrl)
                                .font(.system(size: 14))
                                .foregroundColor(t.onSurface)
                                .keyboardType(.URL)
                                .textContentType(.URL)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(t.surfaceContainerHigh)
                                .cornerRadius(14)
                            
                            TextField("Название (необязательно)", text: $customName)
                                .font(.system(size: 14))
                                .foregroundColor(t.onSurface)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(t.surfaceContainerHigh)
                                .cornerRadius(14)
                            
                            if let error = errorMessage {
                                Text(error)
                                    .font(.system(size: 12))
                                    .foregroundColor(YuzuTheme.dangerRed)
                            }
                            
                            HStack(spacing: 10) {
                                Button(action: importFromClipboard) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "doc.on.clipboard")
                                            .font(.system(size: 13, weight: .semibold))
                                        Text("Вставить")
                                            .font(.system(size: 13, weight: .semibold))
                                    }
                                    .foregroundColor(t.onSurface)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(t.surfaceContainerHigh)
                                    .clipShape(Capsule())
                                }
                                
                                Spacer()
                                
                                Button(action: addSubscription) {
                                    HStack(spacing: 6) {
                                        if appState.subManager.isUpdating {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: t.onPrimary))
                                                .scaleEffect(0.85)
                                        } else {
                                            Image(systemName: "plus")
                                                .font(.system(size: 13, weight: .bold))
                                            Text("Импорт")
                                                .font(.system(size: 13, weight: .semibold))
                                        }
                                    }
                                    .foregroundColor(t.onPrimary)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(inputUrl.isEmpty ? t.primary.opacity(0.45) : t.primary)
                                    .clipShape(Capsule())
                                }
                                .disabled(inputUrl.isEmpty || appState.subManager.isUpdating)
                            }
                        }
                        .padding(18)
                        .background(t.surfaceContainerLow)
                        .cornerRadius(24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(t.outlineVariant.opacity(0.3), lineWidth: 1)
                        )
                        
                        // Subscriptions List
                        Text("Ваши подписки")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(t.onSurfaceVariant)
                            .padding(.horizontal, 4)
                        
                        if appState.subManager.subscriptions.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "tray")
                                    .font(.system(size: 32))
                                    .foregroundColor(t.onSurfaceVariant.opacity(0.6))
                                Text("Нет добавленных подписок")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(t.onSurfaceVariant)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 32)
                            .background(t.surfaceContainerLow)
                            .cornerRadius(24)
                        } else {
                            ForEach(appState.subManager.subscriptions) { sub in
                                subscriptionCard(sub, tokens: t)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                }
            }
            .navigationTitle("Подписки")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing: Group {
                if !isTabRoot {
                    Button("Готово") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(t.primary)
                }
            })
        }
    }
    
    private func subscriptionCard(_ sub: Subscription, tokens t: M3ColorTokens) -> some View {
        let isActive = (appState.activeSubscription?.id == sub.id)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isActive ? t.primaryContainer : t.surfaceContainerHigh)
                        .frame(width: 40, height: 40)
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isActive ? t.onPrimaryContainer : t.onSurfaceVariant)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(sub.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(t.onSurface)
                        .lineLimit(1)
                    
                    Text("Узлов: \(sub.nodes.count) · \(sub.formattedExpire)")
                        .font(.system(size: 12))
                        .foregroundColor(t.onSurfaceVariant)
                }
                
                Spacer()
                
                Button(action: {
                    appState.subManager.deleteSubscription(id: sub.id)
                    if appState.activeSubscription?.id == sub.id {
                        appState.activeSubscription = appState.subManager.subscriptions.first
                        appState.selectedNode = appState.activeSubscription?.nodes.first
                    }
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(t.onSurfaceVariant)
                        .padding(8)
                        .background(t.surfaceContainerHigh)
                        .clipShape(Circle())
                }
            }
            
            HStack {
                if isActive {
                    Text("Используется")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(t.onSecondaryContainer)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(t.secondaryContainer)
                        .clipShape(Capsule())
                } else {
                    Button(action: {
                        appState.selectSubscription(sub)
                    }) {
                        Text("Активировать")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(t.onPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(t.primary)
                            .clipShape(Capsule())
                    }
                }
                
                Spacer()
                
                if sub.totalBytes > 0 {
                    Text("\(sub.formattedUsed) / \(sub.formattedTotal)")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(t.onSurfaceVariant)
                } else {
                    Text("\(sub.formattedUsed) / Безлимит")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(t.onSurfaceVariant)
                }
            }
            
            if sub.totalBytes > 0 {
                ProgressView(value: sub.usagePercentage)
                    .accentColor(t.primary)
                    .frame(height: 4)
                    .clipShape(Capsule())
            }
        }
        .padding(16)
        .background(isActive ? t.secondaryContainer.opacity(colorScheme == .dark ? 0.35 : 0.45) : t.surfaceContainer)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(isActive ? t.primary.opacity(0.4) : t.outlineVariant.opacity(0.25), lineWidth: 1)
        )
    }
    
    private func importFromClipboard() {
        errorMessage = nil
        let pb = UIPasteboard.general
        if let str = pb.string?.trimmingCharacters(in: .whitespacesAndNewlines), !str.isEmpty {
            self.inputUrl = str
        } else if let urlStr = pb.url?.absoluteString.trimmingCharacters(in: .whitespacesAndNewlines), !urlStr.isEmpty {
            self.inputUrl = urlStr
        } else if let first = pb.strings?.first?.trimmingCharacters(in: .whitespacesAndNewlines), !first.isEmpty {
            self.inputUrl = first
        } else {
            self.errorMessage = "Буфер обмена пуст или доступ к нему ограничен в Настройках iOS → Yuzu."
        }
    }
    
    private func addSubscription() {
        errorMessage = nil
        Task {
            do {
                try await appState.subManager.addSubscription(url: inputUrl, customName: customName)
                await MainActor.run {
                    inputUrl = ""
                    customName = ""
                    if let first = appState.subManager.subscriptions.first {
                        appState.selectSubscription(first)
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
