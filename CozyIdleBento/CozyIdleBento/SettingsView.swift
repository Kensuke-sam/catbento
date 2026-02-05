import SwiftUI

struct SettingsView: View {
    var gameState: GameState
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // 統計セクション
                Section("統計") {
                    LabeledContent {
                        Text(formattedCoins)
                            .foregroundStyle(.primary)
                    } label: {
                        Label("総コイン数", systemImage: "circle.fill")
                            .foregroundStyle(.yellow)
                    }

                    LabeledContent {
                        Text("レベル \(gameState.kitchenLevel)")
                    } label: {
                        Label("キッチンレベル", systemImage: "arrow.up.circle")
                    }

                    LabeledContent {
                        Text(currentCatName)
                    } label: {
                        Label("選択中の猫", systemImage: "cat")
                    }
                }

                // サウンド
                Section("サウンド") {
                    Toggle(isOn: Binding(
                        get: { gameState.isBGMEnabled },
                        set: { gameState.isBGMEnabled = $0 }
                    )) {
                        Label("BGM", systemImage: "music.note")
                    }

                    Toggle(isOn: Binding(
                        get: { gameState.isSEEnabled },
                        set: { gameState.isSEEnabled = $0 }
                    )) {
                        Label("効果音", systemImage: "speaker.wave.2")
                    }
                }

                // データ管理
                Section("データ") {
                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label("データを初期化", systemImage: "trash")
                    }
                }

                // アプリ情報
                Section("アプリについて") {
                    LabeledContent("バージョン", value: "1.0.0")
                    LabeledContent("開発", value: "CozyIdleBento")
                }

                // ヒント
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("ヒント", systemImage: "lightbulb")
                            .font(.headline)
                            .foregroundStyle(.yellow)

                        Text("• キッチンをタップするとブーストがかかります")
                        Text("• 図鑑で猫・具材・弁当箱を変更できます")
                        Text("• キッチンレベルを上げると収益がアップ!")
                        Text("• アプリを閉じている間も猫が稼いでくれます（最大8時間）")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 4)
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
                    // 触覚フィードバック
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.warning)
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                Text("コイン・強化レベル・図鑑の選択など、すべてのデータが削除されます。この操作は取り消せません。")
            }
        }
    }

    private var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    private var currentCatName: String {
        CatalogData.cats.first { $0.id == gameState.selectedCat }?.name ?? "たま"
    }
}

#Preview {
    SettingsView(gameState: GameState())
}
