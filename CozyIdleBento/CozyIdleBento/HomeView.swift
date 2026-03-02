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
    @State private var showMissionSheet = false
    @State private var showSpinSheet = false
    @State private var showFortuneSheet = false
    @State private var showRankingSheet = false
    @State private var showHiddenAchievementsSheet = false
    @State private var showTapChallenge = false
    @State private var currentTapChallenge: TapChallenge?
    @State private var tapChallengeResult: (success: Bool, coins: Int, gems: Int)?
    @State private var showTapChallengeResult = false
    @State private var newHiddenAchievement: HiddenAchievement?
    @State private var showHiddenAchievementUnlock = false
    @State private var comboDisplay: Int = 0
    @State private var showComboMilestone = false
    @State private var milestoneCombo: Int = 0
    @State private var showGiftBoxReward = false
    @State private var giftBoxReward: (coins: Int, gems: Int)?
    @State private var luckyTimeRemaining: Int = 0
    @State private var gemBoostTimeRemaining: Int = 0
    @State private var currentDialogue: CollectibleDialogue?
    @State private var showNewDialogueBadge = false
    @State private var showFeverDetail = false

    var body: some View {
        ZStack {
            // 暖色背景
            CozyBackground()

            VStack(spacing: 0) {
                // MARK: - コンパクトステータスバー
                statusBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // MARK: - アクティブブースト（ある時のみ）
                if hasAnyBoost {
                    activeBoostsRow
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                }

                // MARK: - SpriteKitシーン（拡大）
                ZStack(alignment: .bottom) {
                    if let scene {
                        SpriteView(scene: scene)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    // セリフ（シーンの下端にオーバーラップ）
                    if let dialogue = currentDialogue {
                        dialogueBubble(dialogue)
                            .padding(.horizontal, 12)
                            .padding(.bottom, 8)
                    }
                }
                .frame(height: sceneHeight)
                .padding(.horizontal, 12)
                .padding(.top, 6)

                // MARK: - アクションボタン（横スクロール）
                actionButtonsRow
                    .padding(.top, 10)

                // MARK: - フィーバーゲージ（コンパクト）
                compactFeverBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                Spacer(minLength: 4)
            }

            // MARK: - オーバーレイ群

            if gameState.isFeverActive {
                FeverOverlay(multiplier: gameState.feverMultiplier, timeRemaining: feverTimeRemaining)
                    .transition(.opacity)
            }

            if showComboMilestone {
                ComboMilestoneOverlay(combo: milestoneCombo)
                    .transition(.scale.combined(with: .opacity))
            }

            if let giftBox = gameState.pendingGiftBox, !giftBox.isExpired {
                GiftBoxView(giftBox: giftBox) {
                    if let reward = gameState.openGiftBox() {
                        giftBoxReward = reward
                        showGiftBoxReward = true
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showGiftBoxReward = false
                        }
                    }
                }
            }

            if showGiftBoxReward, let reward = giftBoxReward {
                GiftRewardOverlay(coins: reward.coins, gems: reward.gems)
                    .transition(.scale.combined(with: .opacity))
            }

            if gameState.isLuckyTimeActive && luckyTimeRemaining > 25 {
                LuckyTimeStartOverlay(multiplier: gameState.luckyTimeMultiplier)
                    .transition(.scale.combined(with: .opacity))
            }

            if let challenge = gameState.currentTapChallenge, !challenge.isExpired, !showTapChallenge {
                TapChallengeNotification(challenge: challenge) {
                    currentTapChallenge = challenge
                    showTapChallenge = true
                } onDismiss: {
                    gameState.cancelTapChallenge()
                }
            }

            if showTapChallengeResult, let result = tapChallengeResult {
                TapChallengeResultOverlay(success: result.success, coins: result.coins, gems: result.gems)
                    .transition(.scale.combined(with: .opacity))
            }

            if showHiddenAchievementUnlock, let achievement = newHiddenAchievement {
                HiddenAchievementUnlockOverlay(achievement: achievement)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        // MARK: - シート群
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
        .sheet(isPresented: $showMissionSheet) {
            DailyMissionView(gameState: gameState)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showSpinSheet) {
            LuckySpinView(gameState: gameState)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showFortuneSheet) {
            FortuneView(gameState: gameState)
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showRankingSheet) {
            RankingView(gameState: gameState)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showHiddenAchievementsSheet) {
            HiddenAchievementListView(gameState: gameState)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showTapChallenge) {
            if let challenge = currentTapChallenge {
                TapChallengeView(gameState: gameState, challenge: challenge) { success, coins, gems in
                    tapChallengeResult = (success, coins, gems)
                    showTapChallenge = false
                    showTapChallengeResult = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showTapChallengeResult = false
                    }
                }
            }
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
            updateDialogue()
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
        .onChange(of: gameState.isGemBoostActive) { _, isActive in
            if isActive { startBuffTimer() }
        }
        .onChange(of: gameState.feverEndTime) { _, _ in
            startBuffTimer()
        }
        .onChange(of: gameState.currentCombo) { _, newValue in
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                comboDisplay = newValue
            }
            if let milestone = gameState.comboMilestoneReached {
                milestoneCombo = milestone
                showComboMilestone = true
                gameState.comboMilestoneReached = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    showComboMilestone = false
                }
            }
        }
    }

    // MARK: - ステータスバー

    @State private var coinPulse = false

    private var statusBar: some View {
        HStack(spacing: 0) {
            // コイン（パルスアニメーション付き）
            HStack(spacing: 4) {
                CatEmoji(.coin, size: 18)
                    .scaleEffect(coinPulse ? 1.15 : 1.0)
                    .accessibilityHidden(true)
                Text(formattedCoins)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                    .foregroundStyle(gameState.isFeverActive ? CozyColor.warmOrange : .primary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("コイン残高")
            .accessibilityValue("\(Int(gameState.coins))コイン")
            .onChange(of: gameState.coins) { _, _ in
                // コイン増加時にパルス
                withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                    coinPulse = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                        coinPulse = false
                    }
                }
            }

            Spacer()

            // ジェム
            HStack(spacing: 3) {
                CatEmoji(.gem, size: 14)
                    .accessibilityHidden(true)
                Text("\(gameState.gems)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.cyan)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("ジェム")
            .accessibilityValue("\(gameState.gems)個")

            Spacer().frame(width: 12)

            // 気分アイコン + レート
            HStack(spacing: 4) {
                Text(gameState.catMood.emoji)
                    .font(.system(size: 14))
                Text(String(format: "%.1f/秒", gameState.currentRate))
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(gameState.isFeverActive ? CozyColor.warmOrange : CozyColor.lightBrown)
            }

            Spacer().frame(width: 12)

            // 日数（アニバーサリーでハイライト）
            Text("\(gameState.daysTogether)日目")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(CozyColor.warmOrange)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            ZStack {
                Color.white.opacity(0.7)
                // フィーバー中はキラキラ背景
                if gameState.isFeverActive {
                    LinearGradient(
                        colors: [.pink.opacity(0.15), .orange.opacity(0.1), .pink.opacity(0.15)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: CozyColor.warmBrown.opacity(0.06), radius: 3, y: 1)
    }

    // MARK: - アクティブブースト行

    private var hasAnyBoost: Bool {
        gameState.isBuffActive
            || gameState.isTreatBoostActive
            || gameState.isGemBoostActive
            || gameState.isFeverActive
            || (gameState.isComboActive && comboDisplay > 0)
            || gameState.isLuckyTimeActive
            || gameState.loginStreakMultiplier > 1.0
    }

    private var activeBoostsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                if gameState.isBuffActive {
                    miniBoost(icon: "flame.fill", text: "x1.5", time: buffTimeRemaining, color: .orange)
                }
                if gameState.isTreatBoostActive {
                    miniBoost(icon: "sparkles", text: "x\(Int(gameState.treatBoostMultiplier))", time: treatBoostTimeRemaining, color: .purple)
                }
                if gameState.isGemBoostActive {
                    miniBoost(icon: "bolt.circle.fill", text: "x\(String(format: "%.1f", gameState.gemBoostMultiplier))", time: gemBoostTimeRemaining, color: .teal)
                }
                if gameState.isFeverActive {
                    miniBoost(icon: "bolt.fill", text: "FEVER", time: feverTimeRemaining, color: .pink)
                }
                if gameState.isComboActive && comboDisplay > 0 {
                    HStack(spacing: 3) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 9))
                        Text("\(comboDisplay)")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .contentTransition(.numericText())
                    }
                    .foregroundStyle(.cyan)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 8)
                    .background(Color.cyan.opacity(0.12))
                    .clipShape(Capsule())
                }
                if gameState.isLuckyTimeActive {
                    miniBoost(icon: "sparkle", text: "LUCKY", time: luckyTimeRemaining, color: .yellow)
                }
                if gameState.loginStreakMultiplier > 1.0 {
                    HStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 9))
                        Text("\(gameState.loginStreak)日")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(.orange)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 8)
                    .background(Color.orange.opacity(0.1))
                    .clipShape(Capsule())
                }
            }
        }
    }

    @ViewBuilder
    private func miniBoost(icon: String, text: String, time: Int, color: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9))
            Text(text)
                .font(.system(size: 11, weight: .bold, design: .rounded))
            if time > 0 {
                Text("\(time)s")
                    .font(.system(size: 9))
                    .opacity(0.7)
            }
        }
        .foregroundStyle(color)
        .padding(.vertical, 3)
        .padding(.horizontal, 8)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }

    // MARK: - シーン高さ（動的）

    private var sceneHeight: CGFloat {
        let screenH = UIScreen.main.bounds.height
        if screenH > 900 { return 400 }       // Pro Max
        if screenH > 800 { return 360 }       // 標準サイズ
        return 300                              // SE/mini
    }

    // MARK: - セリフ吹き出し

    @ViewBuilder
    private func dialogueBubble(_ dialogue: CollectibleDialogue) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "bubble.left.fill")
                .font(.system(size: 10))
                .foregroundStyle(CozyColor.softPink)

            Text(dialogue.text)
                .font(.system(size: 12))
                .foregroundStyle(CozyColor.warmBrown)

            if showNewDialogueBadge {
                Text("NEW")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(CozyColor.accent)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .shadow(color: CozyColor.warmBrown.opacity(0.1), radius: 3, y: 1)
    }

    // MARK: - アクションボタングリッド

    private var actionButtonsRow: some View {
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10)
        ], spacing: 10) {
            CozyActionButton(icon: .treat, label: "おやつ") {
                showTreatSheet = true
            }

            CozyActionButton(icon: .gift, label: "ログボ", hasBadge: gameState.canClaimLoginBonus) {
                showLoginBonusSheet = true
            }

            CozyActionButton(icon: .list, label: "ミッション", hasBadge: hasPendingMissionReward) {
                showMissionSheet = true
            }

            CozyActionButton(icon: .gacha, label: "スピン", hasBadge: gameState.canFreeSpin) {
                showSpinSheet = true
            }

            CozyActionButton(icon: .sparkle, label: "占い", hasBadge: gameState.canViewFortune) {
                showFortuneSheet = true
            }

            CozyActionButton(icon: .trophy, label: "ランク") {
                showRankingSheet = true
            }

            CozyActionButton(icon: .star, label: "秘密") {
                showHiddenAchievementsSheet = true
            }

            CozyActionButton(icon: .bag, label: "ショップ") {
                showShopSheet = true
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - コンパクトフィーバーバー

    private var compactFeverBar: some View {
        VStack(spacing: 0) {
            // プログレスバー + ステータス
            Button {
                if canActivateFever {
                    activateFever()
                } else {
                    showFeverDetail.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    // フィーバーゲージ
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(CozyColor.softPink.opacity(0.2))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: gameState.isFeverReady ? [.orange, .yellow] : [CozyColor.softPink, CozyColor.accent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * min(gameState.dopamineMeter / 100, 1))
                                .animation(.easeOut(duration: 0.3), value: gameState.dopamineMeter)
                        }
                    }
                    .frame(height: 8)

                    // ステータスラベル
                    Text(feverStatusText)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(feverStatusColor)
                        .frame(minWidth: 60, alignment: .trailing)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)

            // 展開時の詳細
            if showFeverDetail {
                HStack(spacing: 12) {
                    HStack(spacing: 3) {
                        CatEmoji(.ticket, size: 12)
                        Text("\(gameState.feverTickets)")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(.orange)

                    HStack(spacing: 3) {
                        CatEmoji(.gem, size: 12)
                        Text("\(gameState.gems)")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(.blue)

                    Spacer()

                    if canActivateFever {
                        Button {
                            activateFever()
                        } label: {
                            Text(gameState.isFeverReady ? "フィーバー!" : "即発動")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(
                                    LinearGradient(colors: [CozyColor.softPink, CozyColor.accent], startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(Capsule())
                        }
                    }

                    if gameState.isSupporter {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9))
                            Text("サポーター")
                                .font(.system(size: 10))
                        }
                        .foregroundStyle(.orange)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeOut(duration: 0.2), value: showFeverDetail)
    }

    // MARK: - Helpers

    private static let coinFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        return f
    }()

    private var formattedCoins: String {
        Self.coinFormatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    private var hasPendingMissionReward: Bool {
        gameState.dailyMissions.contains { gameState.canClaimMission($0.id) }
    }

    private var canActivateFever: Bool {
        !gameState.isFeverActive && (gameState.isFeverReady || gameState.feverTickets > 0)
    }

    private var feverStatusText: String {
        if gameState.isFeverActive { return "FEVER \(feverTimeRemaining)秒" }
        if gameState.isFeverReady { return "準備OK!" }
        return "\(Int(gameState.dopamineMeter))%"
    }

    private var feverStatusColor: Color {
        if gameState.isFeverActive { return .pink }
        if gameState.isFeverReady { return .orange }
        return CozyColor.lightBrown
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
        gemBoostTimeRemaining = max(0, Int(gameState.gemBoostEndTime.timeIntervalSince(Date())))
        feverTimeRemaining = max(0, Int(gameState.feverEndTime.timeIntervalSince(Date())))
        luckyTimeRemaining = gameState.currentLuckyTime?.remainingSeconds ?? 0
        updateDialogue()

        if let achievement = gameState.checkHiddenAchievements() {
            newHiddenAchievement = achievement
            showHiddenAchievementUnlock = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showHiddenAchievementUnlock = false
            }
        }

        if buffTimeRemaining <= 0
            && treatBoostTimeRemaining <= 0
            && gemBoostTimeRemaining <= 0
            && feverTimeRemaining <= 0
            && luckyTimeRemaining <= 0 {
            buffTimer?.invalidate()
            buffTimer = nil
        }
    }

    private func updateDialogue() {
        let previousCount = gameState.unlockedDialogues.count
        if let dialogue = gameState.getDialogue() {
            currentDialogue = dialogue
            if gameState.unlockedDialogues.count > previousCount {
                showNewDialogueBadge = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    showNewDialogueBadge = false
                }
            }
        }
    }

    private func activateFever() {
        guard !gameState.isFeverActive else { return }
        let useTicket = !gameState.isFeverReady
        if gameState.startFever(useTicket: useTicket) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            startBuffTimer()
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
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
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                    dismiss()
                                }
                            } else {
                                UINotificationFeedbackGenerator().notificationOccurred(.error)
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
            .navigationTitle("おやつ")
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

// MARK: - プレゼントボックス

private struct GiftBoxView: View {
    let giftBox: GiftBox
    let onTap: () -> Void

    @State private var bounce: CGFloat = 0
    @State private var rotation: Double = 0

    var body: some View {
        Button {
            onTap()
        } label: {
            Text(giftBox.type.emoji)
                .font(.system(size: 50))
                .scaleEffect(1.0 + bounce * 0.2)
                .rotationEffect(.degrees(rotation))
        }
        .position(giftBox.position)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                bounce = 1
            }
            withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                rotation = 10
            }
        }
    }
}

private struct GiftRewardOverlay: View {
    let coins: Int
    let gems: Int

    @State private var scale: CGFloat = 0.5

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 4) {
                CatEmoji(.gift, size: 24)
                Text("プレゼント!")
                    .font(.title2.bold())
                    .foregroundStyle(CozyColor.warmOrange)
            }

            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    CatEmoji(.coin, size: 18)
                    Text("+\(coins)")
                        .font(.headline)
                }
                if gems > 0 {
                    HStack(spacing: 4) {
                        CatEmoji(.gem, size: 18)
                        Text("+\(gems)")
                            .font(.headline)
                    }
                }
            }
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .scaleEffect(scale)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
            }
        }
    }
}

private struct LuckyTimeStartOverlay: View {
    let multiplier: Double

    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: 12) {
            Text("LUCKY TIME!")
                .font(.largeTitle.bold())
                .foregroundStyle(
                    LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                )

            Text("x\(Int(multiplier)) 倍速!")
                .font(.title.bold())
                .foregroundStyle(.white)
        }
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom),
                            lineWidth: 3
                        )
                )
        )
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                scale = 1.0
                opacity = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation(.easeOut(duration: 0.5)) {
                    opacity = 0
                }
            }
        }
    }
}

// MARK: - コンボマイルストーンオーバーレイ

private struct ComboMilestoneOverlay: View {
    let combo: Int

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(.cyan)

                Text("\(combo) COMBO!")
                    .font(.largeTitle.bold())
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                    )

                if let reward = ComboConfig.milestoneReward(for: combo) {
                    HStack(spacing: 16) {
                        HStack(spacing: 4) {
                            CatEmoji(.coin, size: 18)
                            Text("+\(Int(reward.coins))")
                                .font(.headline)
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .foregroundStyle(.yellow)
                            Text("+\(Int(reward.dopamine))")
                                .font(.headline)
                        }
                    }
                    .foregroundStyle(.white)
                }
            }
            .padding(40)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - タップチャレンジ通知

private struct TapChallengeNotification: View {
    let challenge: TapChallenge
    let onAccept: () -> Void
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var countdown: Int = 5

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 4) {
                CatEmoji(.bolt, size: 24)
                Text("タップチャレンジ発生!")
                    .font(.title2.bold())
                    .foregroundStyle(.yellow)
            }

            Text("\(challenge.targetTaps)タップで報酬ゲット!")
                .font(.subheadline)

            HStack {
                HStack(spacing: 4) {
                    CatEmoji(.coin, size: 16)
                    Text("\(challenge.coinReward)")
                }
                if challenge.gemReward > 0 {
                    HStack(spacing: 4) {
                        CatEmoji(.gem, size: 16)
                        Text("\(challenge.gemReward)")
                    }
                }
            }
            .font(.headline)
            .foregroundStyle(.orange)

            HStack(spacing: 16) {
                Button {
                    onAccept()
                } label: {
                    Text("挑戦する!")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.yellow)
                        .clipShape(Capsule())
                }

                Button {
                    onDismiss()
                } label: {
                    Text("スキップ")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }

            Text("残り \(countdown) 秒")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(24)
        .background(Color.black.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            startCountdown()
        }
    }

    private func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            countdown -= 1
            if countdown <= 0 {
                timer.invalidate()
                withAnimation {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onDismiss()
                }
            }
        }
    }
}

// MARK: - タップチャレンジ結果オーバーレイ

private struct TapChallengeResultOverlay: View {
    let success: Bool
    let coins: Int
    let gems: Int

    @State private var scale: CGFloat = 0.5

    var body: some View {
        VStack(spacing: 16) {
            if success {
                CatEmoji(.confetti, size: 60)
            } else {
                CatEmoji(.catface, size: 60)
            }

            Text(success ? "チャレンジ成功!" : "チャレンジ失敗...")
                .font(.title2.bold())
                .foregroundStyle(success ? .green : .red)

            if success {
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        CatEmoji(.coin, size: 18)
                        Text("+\(coins)")
                            .font(.headline)
                    }
                    if gems > 0 {
                        HStack(spacing: 4) {
                            CatEmoji(.gem, size: 18)
                            Text("+\(gems)")
                                .font(.headline)
                        }
                    }
                }
            } else {
                Text("次は頑張ろう!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(32)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .scaleEffect(scale)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
            }
        }
    }
}

// MARK: - 隠し実績解除オーバーレイ

private struct HiddenAchievementUnlockOverlay: View {
    let achievement: HiddenAchievement

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                HStack(spacing: 4) {
                    CatEmoji(.confetti, size: 24)
                    Text("隠し実績解除!")
                        .font(.title2.bold())
                        .foregroundStyle(.orange)
                    CatEmoji(.confetti, size: 24)
                }

                Text(achievement.emoji)
                    .font(.system(size: 60))

                Text(achievement.name)
                    .font(.title3.bold())

                Text(achievement.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        CatEmoji(.coin, size: 18)
                        Text("+\(Int(achievement.coinReward))")
                            .font(.headline)
                    }
                    if achievement.gemReward > 0 {
                        HStack(spacing: 4) {
                            CatEmoji(.gem, size: 18)
                            Text("+\(achievement.gemReward)")
                                .font(.headline)
                        }
                    }
                }
                .foregroundStyle(.yellow)
            }
            .padding(32)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    HomeView(gameState: GameState())
}
