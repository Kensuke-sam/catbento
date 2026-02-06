import SwiftUI

struct UpgradeView: View {
    var gameState: GameState
    @State private var showUpgradeEffect = false
    @State private var showGemUpgradeEffect = false

    private static let coinFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter
    }()

    private var totalMultiplier: Double {
        gameState.catMultiplier * gameState.ingredientMultiplier * gameState.boxMultiplier
    }

    private var formattedCoins: String {
        formatCoins(gameState.coins)
    }

    private var actualUpgradeCost: Double {
        gameState.upgradeCost.rounded(.up)
    }

    private var formattedUpgradeCost: String {
        formatCoins(actualUpgradeCost)
    }

    private var upgradeProgress: Double {
        min(gameState.coins / actualUpgradeCost, 1.0)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                CozyBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        // MARK: - コイン残高
                        HStack {
                            HStack(spacing: 6) {
                                CatEmoji(.coin, size: 20)
                                Text(formattedCoins)
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                    .foregroundStyle(CozyColor.warmBrown)
                                    .contentTransition(.numericText())
                            }

                            Spacer()

                            Text(String(format: "%.1f/秒", gameState.currentRate))
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(CozyColor.lightBrown)
                        }
                        .cozyCard()

                        // MARK: - キッチンレベル
                        VStack(spacing: 14) {
                            // レベルヘッダー
                            HStack(alignment: .bottom) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("キッチンレベル")
                                        .font(.caption)
                                        .foregroundStyle(CozyColor.lightBrown)
                                    Text("Lv.\(gameState.kitchenLevel)")
                                        .font(.system(size: 28, weight: .bold, design: .rounded))
                                        .foregroundStyle(CozyColor.warmBrown)
                                }
                                Spacer()
                                Text("+\(Int(Double(gameState.kitchenLevel) * 15))%")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(CozyColor.mutedGreen)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(CozyColor.mutedGreen.opacity(0.15))
                                    .clipShape(Capsule())
                            }

                            // 進捗バー
                            VStack(spacing: 4) {
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule()
                                            .fill(CozyColor.softPink.opacity(0.2))
                                        Capsule()
                                            .fill(
                                                LinearGradient(
                                                    colors: upgradeProgress >= 1
                                                        ? [CozyColor.warmOrange, .yellow]
                                                        : [CozyColor.softPink, CozyColor.accent],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(width: geo.size.width * upgradeProgress)
                                            .animation(.easeOut(duration: 0.3), value: upgradeProgress)
                                    }
                                }
                                .frame(height: 10)

                                HStack {
                                    Text("次: \(formattedUpgradeCost)")
                                        .font(.system(size: 11))
                                        .foregroundStyle(CozyColor.lightBrown)
                                    Spacer()
                                    Text("\(Int(upgradeProgress * 100))%")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(upgradeProgress >= 1 ? CozyColor.warmOrange : CozyColor.lightBrown)
                                }
                            }

                            // アクションボタン
                            HStack(spacing: 10) {
                                // コイン強化
                                Button {
                                    if gameState.purchaseUpgrade() {
                                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                        showUpgradeEffect = true
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                            showUpgradeEffect = false
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 5) {
                                        if showUpgradeEffect {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .bold))
                                        }
                                        Text(showUpgradeEffect ? "完了!" : "強化する")
                                            .font(.system(size: 14, weight: .bold))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        gameState.coins >= actualUpgradeCost
                                            ? (showUpgradeEffect
                                                ? LinearGradient(colors: [CozyColor.mutedGreen, .green], startPoint: .leading, endPoint: .trailing)
                                                : LinearGradient(colors: [CozyColor.accent, CozyColor.warmOrange], startPoint: .leading, endPoint: .trailing))
                                            : LinearGradient(colors: [.gray.opacity(0.4), .gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                                }
                                .disabled(gameState.coins < actualUpgradeCost)
                                .animation(.easeInOut(duration: 0.2), value: showUpgradeEffect)

                                // ジェム強化
                                if gameState.upgradeGemCost > 0 {
                                    Button {
                                        if gameState.purchaseUpgradeWithGems() {
                                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                            showGemUpgradeEffect = true
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                                showGemUpgradeEffect = false
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 4) {
                                            if showGemUpgradeEffect {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 13, weight: .bold))
                                            } else {
                                                CatEmoji(.gem, size: 14)
                                            }
                                            Text(showGemUpgradeEffect ? "完了!" : "\(gameState.upgradeGemCost)")
                                                .font(.system(size: 13, weight: .bold))
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(
                                            gameState.gems >= gameState.upgradeGemCost
                                                ? (showGemUpgradeEffect
                                                    ? LinearGradient(colors: [CozyColor.mutedGreen, .green], startPoint: .leading, endPoint: .trailing)
                                                    : LinearGradient(colors: [.cyan.opacity(0.8), .blue.opacity(0.7)], startPoint: .leading, endPoint: .trailing))
                                                : LinearGradient(colors: [.gray.opacity(0.4), .gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .foregroundStyle(.white)
                                        .clipShape(Capsule())
                                    }
                                    .disabled(gameState.gems < gameState.upgradeGemCost)
                                    .animation(.easeInOut(duration: 0.2), value: showGemUpgradeEffect)
                                }
                            }
                        }
                        .cozyCard(padding: 16)

                        // MARK: - ボーナス一覧
                        VStack(spacing: 10) {
                            Text("ボーナス")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(CozyColor.lightBrown)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            bonusRow(icon: "cat", label: "猫", value: gameState.catMultiplier, color: CozyColor.softPink)
                            bonusRow(icon: "fork.knife", label: "具材", value: gameState.ingredientMultiplier, color: CozyColor.warmOrange)
                            bonusRow(icon: "shippingbox", label: "弁当箱", value: gameState.boxMultiplier, color: CozyColor.lightBrown)

                            if gameState.isBuffActive {
                                bonusRow(icon: "flame.fill", label: "タップブースト", value: 1.5, color: .orange)
                            }

                            Divider()
                                .padding(.vertical, 2)

                            // 合計
                            HStack {
                                Text("合計ボーナス")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(CozyColor.warmBrown)
                                Spacer()
                                Text(String(format: "x%.2f", totalMultiplier * (gameState.isBuffActive ? 1.5 : 1.0)))
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundStyle(CozyColor.mutedGreen)
                            }
                        }
                        .cozyCard(padding: 14)

                        // フッター
                        Text("オフライン収益は最大8時間分です")
                            .font(.system(size: 11))
                            .foregroundStyle(CozyColor.lightBrown.opacity(0.7))
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("強化")
        }
    }

    @ViewBuilder
    private func bonusRow(icon: String, label: String, value: Double, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(color)
                .frame(width: 24)
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(CozyColor.warmBrown)
            Spacer()
            Text(String(format: "x%.1f", value))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(color.opacity(0.1))
                .clipShape(Capsule())
        }
    }

    private func formatCoins(_ value: Double) -> String {
        Self.coinFormatter.string(from: NSNumber(value: Int(value))) ?? "\(Int(value))"
    }
}

#Preview {
    UpgradeView(gameState: GameState())
}
