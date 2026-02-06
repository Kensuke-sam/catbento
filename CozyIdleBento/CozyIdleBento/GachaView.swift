import SwiftUI

struct GachaView: View {
    var gameState: GameState
    @State private var isAnimating = false
    @State private var gachaResult: CatalogItem?
    @State private var showResult = false
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        NavigationStack {
            ZStack {
                // 暖色背景（ガチャ用 少しリッチ）
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.92, blue: 0.85),
                        CozyColor.softPink.opacity(0.3),
                        CozyColor.cream
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    // タイトル
                    Text("ガチャ")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(CozyColor.warmBrown)
                        .padding(.top, 20)

                    // ガチャマシン
                    ZStack {
                        // 外輪
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [CozyColor.softPink.opacity(0.4), CozyColor.warmOrange.opacity(0.15)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 130
                                )
                            )
                            .frame(width: 240, height: 240)
                            .overlay(
                                Circle()
                                    .stroke(CozyColor.accent.opacity(0.3), lineWidth: 3)
                            )
                            .scaleEffect(pulseScale)

                        if isAnimating {
                            CatEmoji(.gacha, size: 70)
                                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                                .animation(
                                    .linear(duration: 0.5).repeatCount(4, autoreverses: false),
                                    value: isAnimating
                                )
                        } else {
                            CatEmoji(.cat, size: 70)
                        }
                    }

                    // ボタンエリア
                    VStack(spacing: 12) {
                        // 無料ガチャ
                        Button {
                            pullGacha(free: true)
                        } label: {
                            HStack(spacing: 8) {
                                CatEmoji(.gift, size: 20)
                                Text("デイリー無料ガチャ")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                gameState.canUseFreeGacha
                                    ? LinearGradient(colors: [CozyColor.mutedGreen, CozyColor.mutedGreen.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.gray.opacity(0.3), .gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(gameState.canUseFreeGacha ? .white : .gray)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .shadow(color: gameState.canUseFreeGacha ? CozyColor.mutedGreen.opacity(0.3) : .clear, radius: 6, y: 2)
                        }
                        .disabled(!gameState.canUseFreeGacha || isAnimating)

                        // コインガチャ
                        Button {
                            pullGacha(free: false)
                        } label: {
                            HStack(spacing: 8) {
                                CatEmoji(.coin, size: 18)
                                Text("コインガチャ (100)")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                gameState.coins >= 100
                                    ? LinearGradient(colors: [CozyColor.warmOrange, CozyColor.softYellow], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.gray.opacity(0.3), .gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(gameState.coins >= 100 ? .white : .gray)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .shadow(color: gameState.coins >= 100 ? CozyColor.warmOrange.opacity(0.3) : .clear, radius: 6, y: 2)
                        }
                        .disabled(gameState.coins < 100 || isAnimating)
                    }
                    .padding(.horizontal, 24)

                    // 排出確率
                    HStack(spacing: 10) {
                        rarityBadge("ノーマル", "65%", .gray)
                        rarityBadge("レア", "25%", .blue)
                        rarityBadge("Sレア", "9%", .purple)
                        rarityBadge("伝説", "1%", CozyColor.warmOrange)
                    }
                    .padding(.top, 8)

                    Spacer()
                }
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
        VStack(spacing: 3) {
            Text(name)
                .font(.system(size: 10))
            Text(rate)
                .font(.system(size: 12, weight: .bold, design: .rounded))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func pullGacha(free: Bool) {
        isAnimating = true

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        withAnimation(.easeInOut(duration: 0.4).repeatCount(4, autoreverses: true)) {
            pulseScale = 1.08
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if free {
                gachaResult = gameState.pullFreeGacha()
            } else {
                gachaResult = gameState.pullCoinGacha()
            }

            isAnimating = false
            pulseScale = 1.0

            if gachaResult != nil {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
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
            rarityBackground

            VStack(spacing: 20) {
                Spacer()

                // レアリティ
                Text(item.rarity.displayName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(rarityColor)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(rarityColor.opacity(0.15))
                    .clipShape(Capsule())
                    .scaleEffect(showContent ? 1 : 0)
                    .animation(.spring(response: 0.4).delay(0.2), value: showContent)

                // 猫名
                Text(item.name)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(CozyColor.warmBrown)
                    .shadow(color: .white.opacity(0.5), radius: 4)
                    .scaleEffect(showContent ? 1 : 0.5)
                    .opacity(showContent ? 1 : 0)
                    .animation(.spring(response: 0.5).delay(0.4), value: showContent)

                // 猫アイコン
                CatEmoji(.cat, size: 90)
                    .scaleEffect(showContent ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3), value: showContent)

                // 説明
                Text(item.description)
                    .font(.body)
                    .foregroundStyle(CozyColor.warmBrown.opacity(0.8))
                    .opacity(showContent ? 1 : 0)
                    .animation(.easeIn.delay(0.6), value: showContent)

                // 倍率
                HStack(spacing: 6) {
                    Text("コイン倍率")
                        .foregroundStyle(CozyColor.lightBrown)
                    Text("x\(String(format: "%.1f", item.multiplier))")
                        .font(.title2.bold())
                        .foregroundStyle(CozyColor.warmOrange)
                }
                .opacity(showContent ? 1 : 0)
                .animation(.easeIn.delay(0.7), value: showContent)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Text("OK!")
                        .font(.system(size: 16, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(CozyColor.accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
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
        case .legendary: return CozyColor.warmOrange
        }
    }

    private var rarityBackground: some View {
        Group {
            switch item.rarity {
            case .common:
                LinearGradient(colors: [CozyColor.cream, Color.gray.opacity(0.15)], startPoint: .top, endPoint: .bottom)
            case .rare:
                LinearGradient(colors: [Color(red: 0.9, green: 0.93, blue: 1.0), CozyColor.cream], startPoint: .top, endPoint: .bottom)
            case .superRare:
                LinearGradient(colors: [Color(red: 0.95, green: 0.88, blue: 1.0), CozyColor.softPink.opacity(0.3)], startPoint: .top, endPoint: .bottom)
            case .legendary:
                ZStack {
                    LinearGradient(colors: [CozyColor.softYellow, CozyColor.warmOrange.opacity(0.4)], startPoint: .top, endPoint: .bottom)
                    if showContent {
                        ForEach(0..<20, id: \.self) { i in
                            Circle()
                                .fill(CozyColor.warmOrange.opacity(0.4))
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
