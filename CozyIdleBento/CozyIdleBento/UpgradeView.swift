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
                        Text("\(Int(gameState.coins)) coins")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.1f/sec", gameState.currentRate))
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Kitchen Level") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Level \(gameState.kitchenLevel)")
                                .font(.title3.bold())
                            Spacer()
                            Text("+\(Int(Double(gameState.kitchenLevel) * 15))% speed")
                                .foregroundStyle(.green)
                        }

                        HStack {
                            Text("Next level: \(Int(gameState.upgradeCost)) coins")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button {
                                _ = gameState.purchaseUpgrade()
                            } label: {
                                Text("Upgrade")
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

                Section("Current Bonuses") {
                    LabeledContent("Cat", value: String(format: "x%.1f", gameState.catMultiplier))
                    LabeledContent("Bento Box", value: String(format: "x%.1f", gameState.boxMultiplier))
                    if gameState.isBuffActive {
                        LabeledContent("Tap Boost", value: "x1.5")
                            .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Upgrade")
        }
    }
}

#Preview {
    UpgradeView(gameState: GameState())
}
