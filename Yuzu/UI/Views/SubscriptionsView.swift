import SwiftUI

public struct SubscriptionsView: View {
    @ObservedObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    private let isTabRoot: Bool
    @State private var inputUrl: String = ""
    @State private var customName: String = ""
    @State private var errorMessage: String?
    
    public init(appState: AppState, isTabRoot: Bool = false) {
        self.appState = appState
        self.isTabRoot = isTabRoot
    }
    
    public var body: some View {
        NavigationView {
            List {
                Section(header: Text("Добавить подписку")) {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("Ссылка на подписку (URL)...", text: $inputUrl)
                            .font(.system(size: 14))
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        TextField("Пользовательское название (необязательно)", text: $customName)
                            .font(.system(size: 14))
                        
                        if let error = errorMessage {
                            Text(error)
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                        }
                        
                        HStack(spacing: 12) {
                            Button(action: importFromClipboard) {
                                Label("Вставить из буфера", systemImage: "doc.on.clipboard")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            
                            Spacer()
                            
                            Button(action: addSubscription) {
                                HStack {
                                    if appState.subManager.isUpdating {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Импорт")
                                            .font(.system(size: 13, weight: .bold))
                                    }
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(YuzuTheme.primaryYuzu)
                                .cornerRadius(10)
                            }
                            .disabled(inputUrl.isEmpty || appState.subManager.isUpdating)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Ваши подписки")) {
                    if appState.subManager.subscriptions.isEmpty {
                        Text("Нет добавленных подписок")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        ForEach(appState.subManager.subscriptions) { sub in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(sub.name)
                                            .font(.system(size: 15, weight: .bold))
                                        Text("Доступно узлов: \(sub.nodes.count)")
                                            .font(.system(size: 12))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    if appState.activeSubscription?.id == sub.id {
                                        Text("Активна")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(YuzuTheme.successGreen)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(YuzuTheme.successGreen.opacity(0.12))
                                            .cornerRadius(6)
                                    } else {
                                        Button("Активировать") {
                                            appState.selectSubscription(sub)
                                        }
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(YuzuTheme.primaryYuzu)
                                    }
                                }
                                
                                if sub.totalBytes > 0 {
                                    ProgressView(value: sub.usagePercentage)
                                        .accentColor(YuzuTheme.primaryYuzu)
                                    
                                    HStack {
                                        Text("\(sub.formattedUsed) / \(sub.formattedTotal)")
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(.secondary)
                                        Spacer()
                                        Text(sub.formattedExpire)
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { indexSet in
                            for idx in indexSet {
                                let sub = appState.subManager.subscriptions[idx]
                                appState.subManager.deleteSubscription(id: sub.id)
                                if appState.activeSubscription?.id == sub.id {
                                    appState.activeSubscription = appState.subManager.subscriptions.first
                                    appState.selectedNode = appState.activeSubscription?.nodes.first
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Подписки")
            .navigationBarItems(trailing: Group {
                if !isTabRoot {
                    Button("Готово") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            })
        }
    }
    
    private func importFromClipboard() {
        if let clip = UIPasteboard.general.string {
            self.inputUrl = clip.trimmingCharacters(in: .whitespacesAndNewlines)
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
