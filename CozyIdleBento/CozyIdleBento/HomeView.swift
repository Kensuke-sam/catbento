import SwiftUI
import SpriteKit

struct HomeView: View {
    var gameState: GameState
    @State private var scene: KitchenScene?
    @State private var buffTimeRemaining: Int = 0
    @State private var treatBoostTimeRemaining: Int = 0
    @State private var buffTimer: Timer?
    @State private var showTreatSheet = false
    @State private var showLoginBonusSheet = false
    @State private var showSurprise = false
    @State private var currentSurprise: SurpriseEvent?
    @State private var showAnniversarySheet = false
    @State private var currentAnniversary: Anniversary?
    @State private var showShopSheet = false
    @State private var feverTimeRemaining: Int = 0

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // コイン表示
                HStack {
                    Image(systemName: "circle.fill")
                        .foregroundStyle(.yellow)
                    Text("\(formattedCoins) コイン")
                        .font(.title2.bold())
                        .contentTransition(.numericText())
                }
                .padding(.top)
                .padding(.bottom, 4)

                // レート表示
                Text(String(format: "%.1f コイン/秒", gameState.currentRate))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // 一緒の日数 & 季節挨拶
                HStack(spacing: 8) {
                    Text("📅 \(gameState.daysTogether)日目")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)

                    Text(SeasonEvent.current().greeting)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)

                // 親密度バー
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.pink)
                        .font(.caption)

                    // プログレスバー
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.pink.opacity(0.2))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.pink, .red],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * affinityProgress)
                                .animation(.easeOut(duration: 0.3), value: gameState.affinity)
                        }
                    }
                    .frame(height: 8)

                    Text("Lv.\(gameState.affinityLevel)")
                        .font(.caption.bold())
                        .foregroundStyle(.pink)
                }
                .padding(.horizontal, 40)
                .padding(.top, 8)

                // ブースト表示
                HStack(spacing: 8) {
                    // タップブースト
                    if gameState.isBuffActive {
                        boostBadge(
                            icon: "flame.fill",
                            text: "x1.5",
                            time: buffTimeRemaining,
                            color: .orange
                        )
                    }

                    // おやつブースト
                    if gameState.isTreatBoostActive {
                        boostBadge(
                            icon: "sparkles",
                            text: "x\(Int(gameState.treatBoostMultiplier))",
                            time: treatBoostTimeRemaining,
                            color: .purple
                        )
                    }

                    // フィーバー
                    if gameState.isFeverActive {
                        boostBadge(
                            icon: "bolt.fill",
                            text: "FEVER x\(String(format: "%.1f", gameState.feverMultiplier))",
                            time: feverTimeRemaining,
                            color: .pink
                        )
                    }
                }
                .padding(.top, 6)

                DopaminePanel(
                    gameState: gameState,
                    feverTimeRemaining: feverTimeRemaining,
                    onActivateFever: activateFever,
                    onOpenShop: { showShopSheet = true }
                )
                .padding(.horizontal)
                .padding(.top, 6)

                // 猫の気分表示
                CatMoodView(gameState: gameState)
                    .padding(.horizontal)
                    .padding(.top, 4)

                // ゲームシーン
                if let scene {
                    SpriteView(scene: scene)
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                        .padding(.top, 4)
                }

                // ヒント
                Text("🐱 猫を撫でて親密度UP!")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)

                // ボタンエリア
                HStack(spacing: 12) {
                    // おやつボタン
                    Button {
                        showTreatSheet = true
                    } label: {
                        HStack {
                            Text("🍖")
                            Text("おやつ")
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            LinearGradient(
                                colors: [.pink, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }

                    // ログボボタン
                    Button {
                        showLoginBonusSheet = true
                    } label: {
                        HStack {
                            Text("🎁")
                            Text("ログボ")
                                .font(.caption.bold())
                            if gameState.canClaimLoginBonus {
                                Circle()
                                    .fill(.red)
                                    .frame(width: 8, height: 8)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            gameState.canClaimLoginBonus
                                ? LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.gray.opacity(0.5), .gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                }
                .padding(.top, 8)

                Spacer()
            }

            if gameState.isFeverActive {
                FeverOverlay(multiplier: gameState.feverMultiplier, timeRemaining: feverTimeRemaining)
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $showTreatSheet) {
            TreatShopSheet(gameState: gameState)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showLoginBonusSheet) {
            LoginBonusSheet(gameState: gameState)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showShopSheet) {
            DopamineShopView(gameState: gameState)
                .presentationDetents([.medium, .large])
        }
        .alert("おかえりなさい!",
               isPresented: .init(
                   get: { gameState.pendingOfflineEarnings > 0 },
                   set: { if !$0 { gameState.pendingOfflineEarnings = 0 } }
               )) {
            Button("やったー!") {
                gameState.pendingOfflineEarnings = 0
            }
        } message: {
            Text("留守の間に猫が \(Int(gameState.pendingOfflineEarnings)) コイン稼ぎました!\n(最大8時間分)")
        }
        .onAppear {
            if scene == nil {
                let newScene = KitchenScene(size: CGSize(width: 400, height: 400))
                newScene.scaleMode = .aspectFill
                newScene.gameState = gameState
                scene = newScene
            }
            startBuffTimer()
        }
        .onDisappear {
            buffTimer?.invalidate()
            buffTimer = nil
        }
        .onChange(of: gameState.selectedCat) { _, _ in
            scene?.refreshCat()
        }
        .onChange(of: gameState.isBuffActive) { _, isActive in
            if isActive { startBuffTimer() }
        }
        .onChange(of: gameState.isTreatBoostActive) { _, isActive in
            if isActive { startBuffTimer() }
        }
        .onChange(of: gameState.feverEndTime) { _, _ in
            startBuffTimer()
        }
    }

    // MARK: - Helpers

    private var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    private var affinityProgress: Double {
        let current = gameState.affinity.truncatingRemainder(dividingBy: 10)
        return min(max(current / 10.0, 0), 1)
    }

    @ViewBuilder
    private func boostBadge(icon: String, text: String, time: Int, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
                .font(.caption.bold())
            if time > 0 {
                Text("(\(time)秒)")
                    .font(.caption2)
                    .opacity(0.8)
            }
        }
        .foregroundStyle(color)
        .padding(.vertical, 4)
        .padding(.horizontal, 10)
        .background(color.opacity(0.15))
        .clipShape(Capsule())
    }

    private func startBuffTimer() {
        buffTimer?.invalidate()
        updateBuffTime()
        buffTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            updateBuffTime()
        }
    }

    private func updateBuffTime() {
        buffTimeRemaining = max(0, Int(gameState.buffEndTime.timeIntervalSince(Date())))
        treatBoostTimeRemaining = max(0, Int(gameState.treatBoostEndTime.timeIntervalSince(Date())))
        feverTimeRemaining = max(0, Int(gameState.feverEndTime.timeIntervalSince(Date())))

        if buffTimeRemaining <= 0 && treatBoostTimeRemaining <= 0 && feverTimeRemaining <= 0 {
            buffTimer?.invalidate()
            buffTimer = nil
        }
    }

    private func activateFever() {
        guard !gameState.isFeverActive else { return }
        let useTicket = !gameState.isFeverReady
        if gameState.startFever(useTicket: useTicket) {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            startBuffTimer()
        } else {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }
}

// MARK: - ドーパミンパネル

private struct DopaminePanel: View {
    var gameState: GameState
    var feverTimeRemaining: Int
    var onActivateFever: () -> Void
    var onOpenShop: () -> Void

    private var canActivate: Bool {
        gameState.isFeverReady || gameState.feverTickets > 0
    }

    private var statusText: String {
        if gameState.isFeverActive {
            return "FEVER \(feverTimeRemaining)秒"
        }
        if gameState.isFeverReady {
            return "準備OK!"
        }
        return "\(Int(gameState.dopamineMeter))/100"
    }

    private var statusColor: Color {
        if gameState.isFeverActive {
            return .pink
        }
        if gameState.isFeverReady {
            return .orange
        }
        return .secondary
    }

    private var actionLabel: String {
        if gameState.isFeverActive {
            return "フィーバー中"
        }
        if gameState.isFeverReady {
            return "🔥 フィーバー開始"
        }
        if gameState.feverTickets > 0 {
            return "🎟️ 即発動"
        }
        return "ゲージため中"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("⚡️ ドーパミンゲージ")
                    .font(.caption.bold())
                Spacer()
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(statusColor)
            }

            ProgressView(value: min(gameState.dopamineMeter, 100), total: 100)
                .tint(gameState.isFeverReady ? .orange : .pink)

            HStack(spacing: 8) {
                Button {
                    onActivateFever()
                } label: {
                    Text(actionLabel)
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            canActivate
                                ? LinearGradient(colors: [.pink, .orange], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.gray.opacity(0.5), .gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .disabled(!canActivate || gameState.isFeverActive)

                Button {
                    onOpenShop()
                } label: {
                    Text("🛍️ ショップ")
                        .font(.caption.bold())
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color.blue.opacity(0.15))
                        .foregroundStyle(.blue)
                        .clipShape(Capsule())
                }
            }

            HStack(spacing: 12) {
                Text("🎟️ \(gameState.feverTickets)")
                    .font(.caption2)
                    .foregroundStyle(.orange)
                Text("💎 \(gameState.gems)")
                    .font(.caption2)
                    .foregroundStyle(.blue)
                if gameState.isSupporter {
                    Text("🌟 サポーター")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding(12)
        .background(Color.pink.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - おやつショップシート

struct TreatShopSheet: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var purchaseSuccess = false
    @State private var purchasedTreat: TreatType?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(TreatType.allCases) { treat in
                        Button {
                            if gameState.giveTreat(type: treat) {
                                purchasedTreat = treat
                                purchaseSuccess = true
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.success)

                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                    dismiss()
                                }
                            } else {
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.error)
                            }
                        } label: {
                            HStack {
                                Text(treat.icon)
                                    .font(.title)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(treat.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(treat.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(Int(treat.cost))")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(
                                            gameState.coins >= treat.cost ? .blue : .gray
                                        )
                                    Text("コイン")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .disabled(gameState.coins < treat.cost)
                    }
                } header: {
                    Text("猫が喜ぶおやつ")
                } footer: {
                    Text("おやつをあげると収益がアップ＆親密度が上がります")
                }
            }
            .navigationTitle("🍖 おやつ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .overlay {
                if purchaseSuccess, let treat = purchasedTreat {
                    VStack {
                        Text(treat.icon)
                            .font(.system(size: 60))
                        Text("あげた!")
                            .font(.headline)
                            .foregroundStyle(.pink)
                    }
                    .padding(30)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.3), value: purchaseSuccess)
        }
    }
}

#Preview {
    HomeView(gameState: GameState())
}
