import SwiftUI

struct GachaView: View {
    var gameState: GameState
    @State private var isAnimating = false
    @State private var gachaResult: CatalogItem?
    @State private var showResult = false

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景グラデーション
                LinearGradient(
                    colors: [
                        Color(red: 0.15, green: 0.1, blue: 0.3),
                        Color(red: 0.3, green: 0.15, blue: 0.4)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    // タイトル
                    Text("🎰 ガチャ")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    // ガチャマシン風
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.purple.opacity(0.6), .blue.opacity(0.3)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 120
                                )
                            )
                            .frame(width: 240, height: 240)

                        if isAnimating {
                            // アニメーション中
                            Text("🎲")
                                .font(.system(size: 80))
                                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                                .animation(
                                    .linear(duration: 0.5).repeatCount(4, autoreverses: false),
                                    value: isAnimating
                                )
                        } else {
                            Text("🐱")
                                .font(.system(size: 80))
                        }
                    }

                    // ボタンエリア
                    VStack(spacing: 16) {
                        // 無料ガチャ
                        Button {
                            pullGacha(free: true)
                        } label: {
                            HStack {
                                Text("🎁")
                                Text("デイリー無料ガチャ")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                gameState.canUseFreeGacha
                                    ? LinearGradient(colors: [.green, .teal], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.gray, .gray.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(!gameState.canUseFreeGacha || isAnimating)

                        // コインガチャ
                        Button {
                            pullGacha(free: false)
                        } label: {
                            HStack {
                                Text("💰")
                                Text("コインガチャ (100コイン)")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                gameState.coins >= 100
                                    ? LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.gray, .gray.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(gameState.coins < 100 || isAnimating)
                    }
                    .padding(.horizontal)

                    // 確率表示
                    VStack(spacing: 4) {
                        Text("排出確率")
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.8))
                        HStack(spacing: 12) {
                            rarityBadge("ノーマル", "65%", .gray)
                            rarityBadge("レア", "25%", .blue)
                            rarityBadge("Sレア", "9%", .purple)
                            rarityBadge("伝説", "1%", .orange)
                        }
                    }
                    .padding(.top)

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showResult) {
            if let result = gachaResult {
                GachaResultSheet(item: result)
            }
        }
    }

    @ViewBuilder
    private func rarityBadge(_ name: String, _ rate: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(name)
                .font(.caption2)
            Text(rate)
                .font(.caption.bold())
        }
        .foregroundStyle(color)
    }

    private func pullGacha(free: Bool) {
        isAnimating = true

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if free {
                gachaResult = gameState.pullFreeGacha()
            } else {
                gachaResult = gameState.pullCoinGacha()
            }

            isAnimating = false

            if gachaResult != nil {
                let successGenerator = UINotificationFeedbackGenerator()
                successGenerator.notificationOccurred(.success)
                showResult = true
            }
        }
    }
}

// MARK: - ガチャ結果シート

struct GachaResultSheet: View {
    let item: CatalogItem
    @Environment(\.dismiss) private var dismiss
    @State private var showContent = false

    var body: some View {
        ZStack {
            // 背景
            rarityBackground

            VStack(spacing: 20) {
                Spacer()

                // レアリティ表示
                Text(item.rarity.displayName)
                    .font(.title3.bold())
                    .foregroundStyle(rarityColor)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(rarityColor.opacity(0.2))
                    .clipShape(Capsule())
                    .scaleEffect(showContent ? 1 : 0)
                    .animation(.spring(response: 0.4).delay(0.2), value: showContent)

                // 猫名
                Text(item.name)
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.3), radius: 4)
                    .scaleEffect(showContent ? 1 : 0.5)
                    .opacity(showContent ? 1 : 0)
                    .animation(.spring(response: 0.5).delay(0.4), value: showContent)

                // 猫アイコン（絵文字代用）
                Text("🐱")
                    .font(.system(size: 100))
                    .scaleEffect(showContent ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3), value: showContent)

                // 説明
                Text(item.description)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.9))
                    .opacity(showContent ? 1 : 0)
                    .animation(.easeIn.delay(0.6), value: showContent)

                // 倍率
                HStack {
                    Text("コイン倍率")
                        .foregroundStyle(.white.opacity(0.7))
                    Text("x\(String(format: "%.1f", item.multiplier))")
                        .font(.title2.bold())
                        .foregroundStyle(.yellow)
                }
                .opacity(showContent ? 1 : 0)
                .animation(.easeIn.delay(0.7), value: showContent)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Text("OK!")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
                .opacity(showContent ? 1 : 0)
                .animation(.easeIn.delay(0.8), value: showContent)
            }
        }
        .onAppear {
            showContent = true
        }
    }

    private var rarityColor: Color {
        switch item.rarity {
        case .common: return .gray
        case .rare: return .blue
        case .superRare: return .purple
        case .legendary: return .orange
        }
    }

    private var rarityBackground: some View {
        Group {
            switch item.rarity {
            case .common:
                LinearGradient(colors: [.gray.opacity(0.8), .gray.opacity(0.4)], startPoint: .top, endPoint: .bottom)
            case .rare:
                LinearGradient(colors: [.blue.opacity(0.8), .cyan.opacity(0.4)], startPoint: .top, endPoint: .bottom)
            case .superRare:
                LinearGradient(colors: [.purple.opacity(0.9), .pink.opacity(0.5)], startPoint: .top, endPoint: .bottom)
            case .legendary:
                ZStack {
                    LinearGradient(colors: [.orange, .yellow.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                    // キラキラエフェクト
                    if showContent {
                        ForEach(0..<20, id: \.self) { i in
                            Circle()
                                .fill(.white.opacity(0.6))
                                .frame(width: CGFloat.random(in: 4...10))
                                .position(
                                    x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                                    y: CGFloat.random(in: 0...UIScreen.main.bounds.height)
                                )
                                .opacity(showContent ? 1 : 0)
                                .animation(.easeInOut(duration: Double.random(in: 0.5...1.5)).repeatForever(autoreverses: true).delay(Double(i) * 0.05), value: showContent)
                        }
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    GachaView(gameState: GameState())
}
