import SwiftUI

struct MiniGameView: View {
    var gameState: GameState
    @State private var isPlaying = false
    @State private var timeRemaining: Double = 10.0
    @State private var tapCount = 0
    @State private var timer: Timer?
    @State private var showResult = false
    @State private var result: MiniGameResult?
    @State private var targetPosition = CGPoint(x: 150, y: 200)
    @State private var showTargetHit = false

    var body: some View {
        ZStack {
            CozyBackground()

            VStack(spacing: 20) {
                // タイトル
                Text("猫じゃらしタイム！")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(CozyColor.warmBrown)
                    .padding(.top, 20)

                if isPlaying {
                    playingView
                } else {
                    startView
                }

                Spacer()
            }
        }
        .sheet(isPresented: $showResult) {
            if let result = result {
                MiniGameResultSheet(result: result, isNewHighScore: tapCount > gameState.miniGameHighScore)
            }
        }
    }

    // MARK: - ゲーム中

    private var playingView: some View {
        VStack(spacing: 16) {
            // タイマー + スコア
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "timer")
                        .foregroundStyle(CozyColor.warmOrange)
                    Text(String(format: "%.1f秒", timeRemaining))
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(timeRemaining <= 3 ? .red : CozyColor.warmOrange)
                        .contentTransition(.numericText())
                }

                Spacer()

                HStack(spacing: 5) {
                    CatEmoji(.paw, size: 18)
                    Text("\(tapCount)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(CozyColor.softPink)
                        .contentTransition(.numericText())
                }
            }
            .padding(.horizontal, 20)

            // ゲームエリア
            GeometryReader { geo in
                ZStack {
                    Button {
                        hitTarget()
                        moveTarget(in: geo.size)
                    } label: {
                        CatEmoji(.feather, size: 50)
                            .scaleEffect(showTargetHit ? 1.3 : 1.0)
                            .animation(.spring(response: 0.2), value: showTargetHit)
                    }
                    .position(targetPosition)

                    if showTargetHit {
                        CatEmoji(.paw, size: 36)
                            .position(x: targetPosition.x + 20, y: targetPosition.y + 20)
                            .transition(.scale)
                    }
                }
            }
            .frame(height: 300)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.5))
                    .shadow(color: CozyColor.warmBrown.opacity(0.08), radius: 4, y: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .padding(.horizontal, 16)
        }
    }

    // MARK: - スタート画面

    private var startView: some View {
        VStack(spacing: 20) {
            CatEmoji(.cat, size: 80)

            Text("10秒間で猫じゃらしを\nたくさんタップ！")
                .font(.system(size: 15))
                .foregroundStyle(CozyColor.lightBrown)
                .multilineTextAlignment(.center)

            if gameState.miniGameHighScore > 0 {
                HStack(spacing: 5) {
                    Image(systemName: "trophy.fill")
                        .foregroundStyle(CozyColor.warmOrange)
                    Text("ハイスコア: \(gameState.miniGameHighScore)")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(CozyColor.warmOrange)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(CozyColor.warmOrange.opacity(0.1))
                .clipShape(Capsule())
            }

            if !gameState.canPlayMiniGame {
                Text("次の挑戦まで \(gameState.miniGameCooldownRemaining)秒")
                    .font(.system(size: 12))
                    .foregroundStyle(CozyColor.lightBrown)
            }

            Button {
                startGame()
            } label: {
                HStack(spacing: 8) {
                    CatEmoji(.feather, size: 20)
                    Text(gameState.canPlayMiniGame ? "スタート！" : "クールダウン中")
                        .font(.system(size: 16, weight: .bold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    gameState.canPlayMiniGame
                        ? LinearGradient(colors: [CozyColor.softPink, CozyColor.accent], startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [.gray.opacity(0.3), .gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing)
                )
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: gameState.canPlayMiniGame ? CozyColor.softPink.opacity(0.3) : .clear, radius: 6, y: 2)
            }
            .disabled(!gameState.canPlayMiniGame)
            .padding(.horizontal, 40)

            Text("報酬: スコア×1.2コイン + 親密度")
                .font(.system(size: 11))
                .foregroundStyle(CozyColor.lightBrown.opacity(0.7))
        }
    }

    // MARK: - Actions

    private func startGame() {
        guard gameState.canPlayMiniGame else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            return
        }

        tapCount = 0
        timeRemaining = 10.0
        isPlaying = true
        targetPosition = randomPosition()

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            timeRemaining -= 0.1
            if timeRemaining <= 0 {
                endGame()
            }
        }

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    private func hitTarget() {
        tapCount += 1
        showTargetHit = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            showTargetHit = false
        }
    }

    private func moveTarget(in size: CGSize) {
        withAnimation(.spring(response: 0.3)) {
            targetPosition = CGPoint(
                x: CGFloat.random(in: 50...(size.width - 50)),
                y: CGFloat.random(in: 50...(size.height - 50))
            )
        }
    }

    private func randomPosition() -> CGPoint {
        CGPoint(x: CGFloat.random(in: 80...280), y: CGFloat.random(in: 80...220))
    }

    private func endGame() {
        timer?.invalidate()
        timer = nil
        isPlaying = false

        result = MiniGameResult.calculate(taps: tapCount, duration: 10)

        if let r = result {
            gameState.coins += r.coins
            gameState.trackCoinsEarned(r.coins)
            gameState.recordCoinsEarned(Int(r.coins))
            gameState.affinity += r.affinity
            gameState.boostMood(amount: 25)
            let dopamineGain = min(Double(tapCount) * 0.5, 30)
            gameState.addDopamine(dopamineGain)
        }

        gameState.updateMissionProgress(.playMiniGame)

        if tapCount > gameState.miniGameHighScore {
            gameState.miniGameHighScore = tapCount
        }
        gameState.lastMiniGamePlayedAt = Date()
        gameState.persistIfNeeded(force: true)

        UINotificationFeedbackGenerator().notificationOccurred(.success)
        showResult = true
    }
}

// MARK: - 結果シート

struct MiniGameResultSheet: View {
    let result: MiniGameResult
    let isNewHighScore: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer().frame(height: 20)

            if isNewHighScore {
                Text("新記録！")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(CozyColor.warmOrange)
            } else {
                Text("おつかれさま！")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(CozyColor.warmBrown)
            }

            HStack(spacing: 4) {
                CatEmoji(.paw, size: 28)
                Text("\(result.score)")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(CozyColor.softPink)
                Text("タップ")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(CozyColor.lightBrown)
            }

            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    CatEmoji(.coin, size: 18)
                    Text("+\(Int(result.coins)) コイン")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(CozyColor.warmBrown)
                }

                HStack(spacing: 6) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(CozyColor.softPink)
                    Text("+\(String(format: "%.1f", result.affinity)) 親密度")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(CozyColor.warmBrown)
                }
            }
            .padding(16)
            .background(CozyColor.softPink.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 14))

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
            .padding(.bottom, 30)
        }
        .padding()
    }
}

#Preview {
    MiniGameView(gameState: GameState())
}
