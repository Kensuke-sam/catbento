import SwiftUI

// MARK: - サプライズ演出オーバーレイ

struct SurpriseOverlay: View {
    let event: SurpriseEvent
    var onDismiss: () -> Void

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var showParticles = false

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            // パーティクル
            if showParticles {
                ParticleView(emoji: event.emoji)
            }

            // メインコンテンツ
            VStack(spacing: 20) {
                Text(event.emoji)
                    .font(.system(size: 80))
                    .scaleEffect(scale)

                Text("✨ サプライズ！ ✨")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                Text(event.message)
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                HStack(spacing: 16) {
                    Label("+\(Int(event.coinReward))", systemImage: "circle.fill")
                        .foregroundStyle(.yellow)
                    Label(event.rarity.rawValue.uppercased(), systemImage: "star.fill")
                        .foregroundStyle(rarityColor)
                }
                .font(.headline)
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(Capsule())

                Button {
                    onDismiss()
                } label: {
                    Text("わーい！")
                        .font(.headline)
                        .frame(width: 200)
                        .padding()
                        .background(
                            LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.top)
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.2
                opacity = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3)) {
                    scale = 1.0
                }
                showParticles = true
            }

            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }

    private var rarityColor: Color {
        switch event.rarity {
        case .common: return .gray
        case .rare: return .blue
        case .superRare: return .purple
        case .legendary: return .orange
        }
    }
}

// MARK: - フィーバーオーバーレイ

struct FeverOverlay: View {
    let multiplier: Double
    let timeRemaining: Int

    @State private var pulse = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.orange.opacity(0.25),
                    Color.pink.opacity(0.25),
                    Color.yellow.opacity(0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ParticleView(emoji: "✨")

            VStack(spacing: 6) {
                Text("🔥 FEVER TIME 🔥")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.25), radius: 4)

                Text("x\(String(format: "%.1f", multiplier))")
                    .font(.headline.bold())
                    .foregroundStyle(.yellow)

                if timeRemaining > 0 {
                    Text("\(timeRemaining)秒")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
            .scaleEffect(pulse ? 1.03 : 0.97)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
        }
        .allowsHitTesting(false)
        .onAppear {
            pulse = true
        }
    }
}

// MARK: - パーティクルビュー

struct ParticleView: View {
    let emoji: String
    @State private var particles: [(id: UUID, x: CGFloat, y: CGFloat, rotation: Double)] = []

    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Text(emoji)
                    .font(.system(size: 30))
                    .rotationEffect(.degrees(particle.rotation))
                    .position(x: particle.x, y: particle.y)
            }
        }
        .onAppear {
            for _ in 0..<15 {
                let particle = (
                    id: UUID(),
                    x: CGFloat.random(in: 50...350),
                    y: CGFloat.random(in: 100...600),
                    rotation: Double.random(in: 0...360)
                )
                particles.append(particle)
            }
        }
    }
}

// MARK: - 記念日シート

struct AnniversarySheet: View {
    let anniversary: Anniversary
    var onClaim: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var showConfetti = false

    var body: some View {
        VStack(spacing: 24) {
            Text(anniversary.emoji)
                .font(.system(size: 100))

            Text("🎉 \(anniversary.title) 🎉")
                .font(.title.bold())
                .foregroundStyle(.primary)

            Text("一緒に過ごした日: \(anniversary.days)日目")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(anniversary.message)
                .font(.body)
                .italic()
                .foregroundStyle(.pink)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(spacing: 12) {
                HStack {
                    Text("💰")
                    Text("+\(Int(anniversary.coinReward)) コイン")
                        .font(.headline)
                }
                HStack {
                    Text("❤️")
                    Text("+\(Int(anniversary.affinityReward)) 親密度")
                        .font(.headline)
                }
            }
            .padding()
            .background(Color.yellow.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                onClaim()
                dismiss()
            } label: {
                Text("受け取る！")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.orange, .pink], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

// MARK: - 特技練習ビュー

struct TrickPracticeView: View {
    var gameState: GameState
    @State private var selectedTrick: CatTrick?
    @State private var showResult = false
    @State private var resultMessage = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CatTrick.all) { trick in
                        TrickRow(
                            trick: trick,
                            gameState: gameState,
                            onTap: { trickAction(trick) }
                        )
                    }
                } header: {
                    Text("🎪 猫の特技")
                }
            }
            .navigationTitle("特技練習")
            .alert("結果", isPresented: $showResult) {
                Button("OK") { }
            } message: {
                Text(resultMessage)
            }
        }
    }

    private func trickAction(_ trick: CatTrick) {
        if gameState.learnedTricks.contains(trick.id) {
            // 習得済み→披露
            if gameState.performTrick(trick) {
                resultMessage = "🎉 \(trick.name)を披露！+\(Int(trick.coinReward * 0.5))コイン！"
                showResult = true
            }
        } else {
            // 未習得→練習
            if gameState.practiceTrick(trick) {
                let current = gameState.trickPractice[trick.id] ?? 0
                if gameState.learnedTricks.contains(trick.id) {
                    resultMessage = "🎊 \(trick.name)を習得！！"
                } else {
                    resultMessage = "練習中！(\(current)/\(trick.requiredPractice))"
                }
                showResult = true
            } else {
                resultMessage = "親密度Lv.\(trick.affinityRequired)が必要です"
                showResult = true
            }
        }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}

// MARK: - 特技行

private struct TrickRow: View {
    let trick: CatTrick
    let gameState: GameState
    let onTap: () -> Void

    private var isLearned: Bool {
        gameState.learnedTricks.contains(trick.id)
    }

    private var canLearn: Bool {
        gameState.affinityLevel >= trick.affinityRequired
    }

    private var progress: Double {
        let current = Double(gameState.trickPractice[trick.id] ?? 0)
        return current / Double(trick.requiredPractice)
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isLearned ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 50, height: 50)

                    Text(trick.emoji)
                        .font(.title)
                        .grayscale(canLearn ? 0 : 1)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(trick.name)
                            .font(.headline)
                            .foregroundStyle(canLearn ? .primary : .secondary)

                        if isLearned {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    }

                    Text(trick.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if !isLearned {
                        ProgressView(value: progress)
                            .tint(.orange)
                    }
                }

                Spacer()

                VStack(alignment: .trailing) {
                    if isLearned {
                        Text("披露")
                            .font(.caption.bold())
                            .foregroundStyle(.green)
                    } else if canLearn {
                        Text("練習")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                    } else {
                        Text("Lv.\(trick.affinityRequired)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text("💰 \(Int(trick.coinReward))")
                        .font(.caption2)
                        .foregroundStyle(.yellow)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ドーパミンショップ

struct DopamineShopView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var alertMessage = ""
    @State private var showAlert = false

    var body: some View {
        NavigationStack {
            List {
                Section("所持") {
                    statRow(title: "コイン", value: formattedCoins, emoji: "💰")
                    statRow(title: "ジェム", value: "\(gameState.gems)", emoji: "💎")
                    statRow(title: "チケット", value: "\(gameState.feverTickets)", emoji: "🎟️")

                    if gameState.isSupporter {
                        HStack {
                            Label("サポーター", systemImage: "star.fill")
                                .foregroundStyle(.orange)
                            Spacer()
                            Text("有効")
                                .foregroundStyle(.green)
                        }
                    }
                }

                Section("⚡️ フィーバー交換") {
                    ForEach(FeverExchange.all) { exchange in
                        Button {
                            purchaseExchange(exchange)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(exchange.name)
                                        .font(.headline)
                                    Text(exchange.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("💎 \(exchange.gemCost)")
                                        .font(.subheadline.bold())
                                    if exchange.tickets > 0 {
                                        Text("🎟️ +\(exchange.tickets)")
                                            .font(.caption2)
                                            .foregroundStyle(.orange)
                                    } else {
                                        Text("⚡️ +\(Int(exchange.dopamineBonus))")
                                            .font(.caption2)
                                            .foregroundStyle(.pink)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .disabled(gameState.gems < exchange.gemCost)
                    }
                } footer: {
                    Text("💎はサポーターパックで入手できます")
                }

                Section("💎 サポーターパック") {
                    ForEach(SupporterPack.all) { pack in
                        Button {
                            purchasePack(pack)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(pack.name)
                                            .font(.headline)
                                        if pack.isBestValue {
                                            Text("おすすめ")
                                                .font(.caption.bold())
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.orange.opacity(0.2))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    Text(pack.note)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(pack.priceLabel)
                                        .font(.subheadline.bold())
                                    Text("💎 +\(pack.gems) / 🎟️ +\(pack.tickets)")
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } footer: {
                    Text("※ 価格表示はモックです（StoreKit未接続）")
                }

                Section("サポーター特典") {
                    Text("・コイン獲得 +10%")
                    Text("・フィーバー倍率アップ")
                    Text("・フィーバー時間 +5秒")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .navigationTitle("ドーパミンショップ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .alert("ショップ", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
    }

    private func statRow(title: String, value: String, emoji: String) -> some View {
        HStack {
            Text(emoji)
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.headline)
        }
    }

    private var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    private func purchasePack(_ pack: SupporterPack) {
        gameState.purchaseSupporterPack(pack)
        alertMessage = "購入完了: \(pack.name)"
        showAlert = true
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func purchaseExchange(_ exchange: FeverExchange) {
        if gameState.purchaseFeverExchange(exchange) {
            alertMessage = "交換完了: \(exchange.name)"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } else {
            alertMessage = "💎が足りません"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
        showAlert = true
    }
}

#Preview {
    SurpriseOverlay(event: .rainbowCat) { }
}
