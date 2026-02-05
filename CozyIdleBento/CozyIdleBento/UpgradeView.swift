import SwiftUI

struct UpgradeView: View {
    var gameState: GameState

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "circle.fill")
                            .foregroundStyle(.yellow)
                        Text("\(Int(gameState.coins)) コイン")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.1f/秒", gameState.currentRate))
                            .foregroundStyle(.secondary)
                    }
                }

                Section("キッチンレベル") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("レベル \(gameState.kitchenLevel)")
                                .font(.title3.bold())
                            Spacer()
                            Text("+\(Int(Double(gameState.kitchenLevel) * 15))% スピード")
                                .foregroundStyle(.green)
                        }

                        HStack {
                            Text("次のレベル: \(Int(gameState.upgradeCost)) コイン")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button {
                                _ = gameState.purchaseUpgrade()
                            } label: {
                                Text("強化する")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(gameState.coins >= gameState.upgradeCost ? Color.blue : Color.gray)
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                            .disabled(gameState.coins < gameState.upgradeCost)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("現在のボーナス") {
                    LabeledContent("猫", value: String(format: "x%.1f", gameState.catMultiplier))
                    LabeledContent("具材", value: String(format: "x%.1f", gameState.ingredientMultiplier))
                    LabeledContent("弁当箱", value: String(format: "x%.1f", gameState.boxMultiplier))
                    if gameState.isBuffActive {
                        LabeledContent("タップブースト", value: "x1.5")
                            .foregroundStyle(.orange)
                    }
                }

                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.secondary)
                        Text("オフライン収益は最大8時間分です")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("強化")
        }
    }
}

#Preview {
    UpgradeView(gameState: GameState())
}
