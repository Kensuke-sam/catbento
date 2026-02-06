import SwiftUI

// MARK: - 猫占いView

struct FortuneView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var fortune: CatFortune?
    @State private var isRevealing = false
    @State private var showResult = false

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                LinearGradient(
                    colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    if showResult, let f = fortune {
                        // 結果表示
                        fortuneResultView(f)
                    } else if isRevealing {
                        // 演出中
                        revealingView
                    } else {
                        // 開始画面
                        startView
                    }
                }
                .padding()
            }
            .navigationTitle("猫占い")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
        .onAppear {
            if !gameState.canViewFortune {
                fortune = gameState.todayFortune
                showResult = true
            }
        }
    }

    private var startView: some View {
        VStack(spacing: 32) {
            CatEmoji(.magic, size: 100)

            Text("今日の運勢を占うにゃ")
                .font(.title2.bold())

            Text("1日1回、猫が運勢を教えてくれるよ")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if gameState.canViewFortune {
                Button {
                    startReveal()
                } label: {
                    HStack {
                        Text("占う")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 40)
            } else {
                Text("今日はもう占ったにゃ")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private var revealingView: some View {
        VStack(spacing: 20) {
            CatEmoji(.magic, size: 80)
                .rotationEffect(.degrees(isRevealing ? 360 : 0))
                .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isRevealing)

            Text("占い中...")
                .font(.title2)
                .foregroundStyle(.purple)
        }
    }

    private func fortuneResultView(_ f: CatFortune) -> some View {
        VStack(spacing: 20) {
            // 運勢ランク - CatEmojiを使用
            CatEmoji(fortuneEmojiType(for: f.rank), size: 60)

            Text(f.rank.rawValue)
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(colorForRank(f.rank))

            // メッセージ
            Text(f.message)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding()
                .background(Color.white.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            // 詳細情報
            VStack(spacing: 12) {
                HStack {
                    HStack(spacing: 4) {
                        CatEmoji(.clover, size: 16)
                        Text("ラッキーアイテム:")
                    }
                    Spacer()
                    Text(f.luckyItem)
                        .bold()
                }

                HStack {
                    HStack(spacing: 4) {
                        CatEmoji(.timer, size: 16)
                        Text("ラッキータイム:")
                    }
                    Spacer()
                    Text("\(f.luckyTime)時")
                        .bold()
                }

                HStack {
                    HStack(spacing: 4) {
                        CatEmoji(.sparkle, size: 16)
                        Text("今日のボーナス:")
                    }
                    Spacer()
                    Text("+\(Int((f.bonusMultiplier - 1) * 100))%")
                        .bold()
                        .foregroundStyle(.green)
                }
            }
            .padding()
            .background(Color.white.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()
        }
    }

    private func colorForRank(_ rank: CatFortune.FortuneRank) -> Color {
        switch rank {
        case .superLucky: return .orange
        case .lucky: return .yellow
        case .smallLucky: return .green
        case .normal: return .blue
        case .unlucky: return .gray
        }
    }

    private func fortuneEmojiType(for rank: CatFortune.FortuneRank) -> EmojiType {
        switch rank {
        case .superLucky: return .rainbow
        case .lucky: return .star
        case .smallLucky: return .sparkle
        case .normal: return .cat
        case .unlucky: return .clover
        }
    }

    private func startReveal() {
        isRevealing = true
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            fortune = gameState.viewFortune()
            isRevealing = false
            showResult = true

            let success = UINotificationFeedbackGenerator()
            success.notificationOccurred(.success)
        }
    }
}

// MARK: - タップチャレンジView

struct TapChallengeView: View {
    var gameState: GameState
    let challenge: TapChallenge
    var onComplete: (Bool, Int, Int) -> Void

    @State private var tapCount = 0
    @State private var timeRemaining: Double
    @State private var timer: Timer?
    @State private var isPlaying = false

    init(gameState: GameState, challenge: TapChallenge, onComplete: @escaping (Bool, Int, Int) -> Void) {
        self.gameState = gameState
        self.challenge = challenge
        self.onComplete = onComplete
        self._timeRemaining = State(initialValue: challenge.timeLimit)
    }

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // ヘッダー
                HStack {
                    VStack(alignment: .leading) {
                        HStack(spacing: 4) {
                            CatEmoji(.bolt, size: 20)
                            Text("タップチャレンジ!")
                                .font(.title2.bold())
                                .foregroundStyle(.yellow)
                        }
                        Text("目標: \(challenge.targetTaps)タップ")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    Spacer()

                    // タイマー
                    Text(String(format: "%.1f秒", timeRemaining))
                        .font(.title.bold().monospacedDigit())
                        .foregroundStyle(timeRemaining < 3 ? .red : .white)
                }
                .padding()

                Spacer()

                if isPlaying {
                    // プログレス
                    VStack(spacing: 16) {
                        Text("\(tapCount)")
                            .font(.system(size: 80, weight: .bold))
                            .foregroundStyle(.white)

                        // プログレスバー
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.3))
                                Capsule()
                                    .fill(LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: geo.size.width * min(1, Double(tapCount) / Double(challenge.targetTaps)))
                            }
                        }
                        .frame(height: 20)
                        .padding(.horizontal, 40)

                        Text("\(tapCount)/\(challenge.targetTaps)")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))
                    }

                    Spacer()

                    // タップボタン
                    Button {
                        tap()
                    } label: {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.yellow, .orange],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 100
                                )
                            )
                            .frame(width: 200, height: 200)
                            .overlay(
                                Text("TAP!")
                                    .font(.largeTitle.bold())
                                    .foregroundStyle(.white)
                            )
                            .shadow(color: .yellow.opacity(0.5), radius: 20)
                    }
                } else {
                    // スタート画面
                    VStack(spacing: 24) {
                        CatEmoji(.star, size: 80)

                        Text("\(Int(challenge.timeLimit))秒以内に\n\(challenge.targetTaps)回タップ!")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)

                        VStack(spacing: 8) {
                            Text("報酬:")
                                .foregroundStyle(.white.opacity(0.7))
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
                            .foregroundStyle(.yellow)
                        }

                        Button {
                            startChallenge()
                        } label: {
                            Text("スタート!")
                                .font(.title2.bold())
                                .foregroundStyle(.black)
                                .padding(.horizontal, 60)
                                .padding(.vertical, 16)
                                .background(Color.yellow)
                                .clipShape(Capsule())
                        }
                    }
                }

                Spacer()
            }
        }
    }

    private func startChallenge() {
        isPlaying = true
        tapCount = 0
        timeRemaining = challenge.timeLimit

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            timeRemaining -= 0.1
            if timeRemaining <= 0 {
                endChallenge()
            }
        }

        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }

    private func tap() {
        tapCount += 1

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        // 成功判定
        if tapCount >= challenge.targetTaps {
            endChallenge()
        }
    }

    private func endChallenge() {
        timer?.invalidate()
        timer = nil

        let success = tapCount >= challenge.targetTaps
        if let result = gameState.completeTapChallenge(taps: tapCount) {
            onComplete(true, result.coins, result.gems)
        } else {
            onComplete(false, 0, 0)
        }

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(success ? .success : .error)
    }
}

// MARK: - ランキングView

struct RankingView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.orange.opacity(0.3), Color.yellow.opacity(0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 16) {
                    // トップ3
                    HStack(alignment: .bottom, spacing: 20) {
                        let ranking = FakePlayer.generateRanking(playerScore: Int(gameState.coins))
                        ForEach([1, 0, 2], id: \.self) { index in
                            if ranking.count > index {
                                let player = ranking[index]
                                podiumView(player: player, height: index == 0 ? 120 : (index == 1 ? 100 : 80))
                            }
                        }
                    }
                    .padding(.top, 20)

                    // ランキングリスト
                    ScrollView {
                        VStack(spacing: 8) {
                            let ranking = FakePlayer.generateRanking(playerScore: Int(gameState.coins))
                            ForEach(ranking, id: \.rank) { player in
                                rankingRow(player: player)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("ランキング")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func podiumView(player: (rank: Int, name: String, score: Int, avatar: String, isPlayer: Bool), height: CGFloat) -> some View {
        VStack(spacing: 8) {
            Text(player.avatar)
                .font(.system(size: 40))
            Text(player.name)
                .font(.caption.bold())
                .foregroundStyle(player.isPlayer ? .orange : .primary)
                .lineLimit(1)
            Text("\(player.score)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(player.rank == 1 ? Color.yellow : (player.rank == 2 ? Color.gray.opacity(0.5) : Color.orange.opacity(0.5)))
                    .frame(width: 80, height: height)

                Text("\(player.rank)")
                    .font(.title.bold())
                    .foregroundStyle(.white)
            }
        }
    }

    private func rankingRow(player: (rank: Int, name: String, score: Int, avatar: String, isPlayer: Bool)) -> some View {
        HStack {
            // ランク
            Text("#\(player.rank)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(player.rank <= 3 ? .orange : .secondary)
                .frame(width: 40)

            // アバター
            Text(player.avatar)
                .font(.title2)

            // 名前
            Text(player.name)
                .font(.subheadline)
                .foregroundStyle(player.isPlayer ? .orange : .primary)
                .fontWeight(player.isPlayer ? .bold : .regular)

            Spacer()

            // スコア
            Text("\(player.score)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(player.isPlayer ? Color.orange.opacity(0.2) : Color.white.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - 隠し実績View

struct HiddenAchievementListView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(HiddenAchievement.all) { achievement in
                        achievementRow(achievement)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("隠し実績")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func achievementRow(_ achievement: HiddenAchievement) -> some View {
        let isUnlocked = gameState.unlockedHiddenAchievements.contains(achievement.id)

        return HStack(spacing: 12) {
            // アイコン
            Text(isUnlocked ? achievement.emoji : "❓")
                .font(.system(size: 36))
                .frame(width: 50)

            VStack(alignment: .leading, spacing: 4) {
                Text(isUnlocked ? achievement.name : "???")
                    .font(.headline)
                    .foregroundStyle(isUnlocked ? .primary : .secondary)

                Text(isUnlocked ? achievement.description : achievement.hint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                    .font(.title2)
            } else {
                // 報酬表示
                VStack(alignment: .trailing, spacing: 2) {
                    HStack(spacing: 2) {
                        CatEmoji(.coin, size: 12)
                        Text("\(Int(achievement.coinReward))")
                            .font(.caption2)
                    }
                    if achievement.gemReward > 0 {
                        HStack(spacing: 2) {
                            CatEmoji(.gem, size: 12)
                            Text("\(achievement.gemReward)")
                                .font(.caption2)
                        }
                    }
                }
                .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(isUnlocked ? Color.green.opacity(0.1) : Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Preview

#Preview("Fortune") {
    FortuneView(gameState: GameState())
}

#Preview("Ranking") {
    RankingView(gameState: GameState())
}

#Preview("Hidden Achievements") {
    HiddenAchievementListView(gameState: GameState())
}
