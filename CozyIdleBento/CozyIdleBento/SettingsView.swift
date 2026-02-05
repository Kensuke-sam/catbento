import SwiftUI

struct SettingsView: View {
    var gameState: GameState
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section("サウンド") {
                    Toggle("BGM", isOn: Binding(
                        get: { gameState.isBGMEnabled },
                        set: { gameState.isBGMEnabled = $0 }
                    ))
                    Toggle("効果音", isOn: Binding(
                        get: { gameState.isSEEnabled },
                        set: { gameState.isSEEnabled = $0 }
                    ))
                }

                Section("データ") {
                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label("データを初期化", systemImage: "trash")
                    }
                }

                Section("アプリについて") {
                    LabeledContent("バージョン", value: "1.0 (MVP)")
                }
            }
            .navigationTitle("設定")
            .confirmationDialog(
                "データを初期化しますか?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("初期化する", role: .destructive) {
                    gameState.resetAllData()
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("コイン・強化レベル・図鑑の選択など、すべてのデータが削除されます。この操作は取り消せません。")
            }
        }
    }
}

#Preview {
    SettingsView(gameState: GameState())
}
