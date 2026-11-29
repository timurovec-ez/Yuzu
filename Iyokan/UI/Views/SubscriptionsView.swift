import SwiftUI

public struct SubscriptionsView: View {
    @ObservedObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    @State private var inputUrl: String = ""
    @State private var customName: String = ""
    @State private var showingAddAlert = false
    @State private var errorMessage: String?
    
    public init(appState: AppState) {
        self.appState = appState
    }
    
    public var body: some View {
        NavigationView {
            List {
                Section(header: Text("Add Subscription")) {
                    VStack(alignment: .leading, spacing: 10) {
                        TextField("https://mikan... or clash/sing-box URL", text: $inputUrl)
                            .font(.system(size: 14))
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        TextField("Custom Name (optional)", text: $customName)
                            .font(.system(size: 14))
                        
                        HStack(spacing: 12) {
                            Button(action: importFromClipboard) {
                                Label("Paste Clipboard", systemImage: "doc.on.clipboard")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            
                            Spacer()
                            
                            Button(action: addSubscription) {
                                HStack {
                                    if appState.subManager.isUpdating {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Import")
                                            .font(.system(size: 13, weight: .bold))
                                    }
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(IyokanTheme.primaryOrange)
                                .cornerRadius(10)
                            }
                            .disabled(inputUrl.isEmpty || appState.subManager.isUpdating)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Your Profiles")) {
                    ForEach(appState.subManager.subscriptions) { sub in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sub.name)
                                        .font(.system(size: 15, weight: .bold))
                                    Text("\(sub.nodes.count) nodes available")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if appState.activeSubscription?.id == sub.id {
                                    Text("Active")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(IyokanTheme.successGreen)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(IyokanTheme.successGreen.opacity(0.12))
                                        .cornerRadius(6)
                                } else {
                                    Button("Activate") {
                                        appState.selectSubscription(sub)
                                    }
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(IyokanTheme.primaryOrange)
                                }
                            }
                            
                            if sub.totalBytes > 0 {
                                ProgressView(value: sub.usagePercentage)
                                    .accentColor(IyokanTheme.primaryOrange)
                                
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
                        }
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Subscriptions")
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
    
    private func importFromClipboard() {
        if let clip = UIPasteboard.general.string {
            self.inputUrl = clip.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
    
    private func addSubscription() {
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
