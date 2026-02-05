import SwiftUI

struct UpgradeView: View {
    var gameState: GameState
    @State private var showUpgradeEffect = false

    private var totalMultiplier: Double {
        gameState.catMultiplier * gameState.ingredientMultiplier * gameState.boxMultiplier
    }

    private var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    var body: some View {
        NavigationStack {
            List {
                // 現在のステータス
                Section {
                    HStack {
                        Image(systemName: "circle.fill")
                            .foregroundStyle(.yellow)
                        Text("\(formattedCoins) コイン")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.1f/秒", gameState.currentRate))
                            .foregroundStyle(.secondary)
                    }
                }

                // キッチンレベル
                Section("キッチンレベル") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("レベル \(gameState.kitchenLevel)")
                                .font(.title3.bold())
                            Spacer()
                            Text("+\(Int(Double(gameState.kitchenLevel) * 15))% スピード")
                                .foregroundStyle(.green)
                        }

                        // プログレスバー（次のレベルまで）
                        if gameState.coins < gameState.upgradeCost {
                            ProgressView(value: gameState.coins, total: gameState.upgradeCost)
                                .tint(.blue)
                        }

                        HStack {
                            Text("次のレベル: \(Int(gameState.upgradeCost)) コイン")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button {
                                if gameState.purchaseUpgrade() {
                                    // 触覚フィードバック
                                    let generator = UIImpactFeedbackGenerator(style: .medium)
                                    generator.impactOccurred()
                                    showUpgradeEffect = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        showUpgradeEffect = false
                                    }
                                }
                            } label: {
                                HStack {
                                    if showUpgradeEffect {
                                        Image(systemName: "checkmark")
                                    }
                                    Text(showUpgradeEffect ? "強化完了!" : "強化する")
                                }
                                .font(.subheadline.bold())
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    gameState.coins >= gameState.upgradeCost
                                        ? (showUpgradeEffect ? Color.green : Color.blue)
                                        : Color.gray
                                )
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                            }
                            .disabled(gameState.coins < gameState.upgradeCost)
                            .animation(.easeInOut(duration: 0.2), value: showUpgradeEffect)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // 現在のボーナス
                Section("現在のボーナス") {
                    LabeledContent {
                        Text(String(format: "x%.1f", gameState.catMultiplier))
                            .foregroundStyle(.blue)
                    } label: {
                        Label("猫", systemImage: "cat")
                    }

                    LabeledContent {
                        Text(String(format: "x%.1f", gameState.ingredientMultiplier))
                            .foregroundStyle(.blue)
                    } label: {
                        Label("具材", systemImage: "fork.knife")
                    }

                    LabeledContent {
                        Text(String(format: "x%.1f", gameState.boxMultiplier))
                            .foregroundStyle(.blue)
                    } label: {
                        Label("弁当箱", systemImage: "shippingbox")
                    }

                    if gameState.isBuffActive {
                        LabeledContent {
                            Text("x1.5")
                                .foregroundStyle(.orange)
                        } label: {
                            Label("タップブースト", systemImage: "flame.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                }

                // 合計ボーナス
                Section {
                    HStack {
                        Text("合計ボーナス")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "x%.2f", totalMultiplier * (gameState.isBuffActive ? 1.5 : 1.0)))
                            .font(.title3.bold())
                            .foregroundStyle(.green)
                    }
                } footer: {
                    Text("オフライン収益は最大8時間分です")
                }
            }
            .navigationTitle("強化")
        }
    }
}

#Preview {
    UpgradeView(gameState: GameState())
}
