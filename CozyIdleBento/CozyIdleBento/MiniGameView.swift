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
            // 背景
            LinearGradient(
                colors: [Color.green.opacity(0.3), Color.blue.opacity(0.2)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // タイトル
                Text("🎾 猫じゃらしタイム！")
                    .font(.title.bold())
                    .foregroundStyle(.primary)

                if isPlaying {
                    // ゲーム中
                    VStack(spacing: 16) {
                        // タイマー
                        HStack {
                            Text("⏱️ \(String(format: "%.1f", timeRemaining))秒")
                                .font(.title2.bold())
                                .foregroundStyle(.orange)

                            Spacer()

                            Text("🐾 \(tapCount)")
                                .font(.title2.bold())
                                .foregroundStyle(.pink)
                        }
                        .padding(.horizontal)

                        // ゲームエリア
                        GeometryReader { geo in
                            ZStack {
                                // ターゲット（猫じゃらし）
                                Button {
                                    hitTarget()
                                    moveTarget(in: geo.size)
                                } label: {
                                    Text("🪶")
                                        .font(.system(size: 50))
                                        .scaleEffect(showTargetHit ? 1.3 : 1.0)
                                        .animation(.spring(response: 0.2), value: showTargetHit)
                                }
                                .position(targetPosition)

                                // 猫の手
                                if showTargetHit {
                                    Text("🐾")
                                        .font(.system(size: 40))
                                        .position(x: targetPosition.x + 20, y: targetPosition.y + 20)
                                        .transition(.scale)
                                }
                            }
                        }
                        .frame(height: 300)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white.opacity(0.3))
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                } else {
                    // スタート画面
                    VStack(spacing: 24) {
                        Text("🐱")
                            .font(.system(size: 100))

                        Text("10秒間で猫じゃらしをたくさんタップ！")
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        if gameState.miniGameHighScore > 0 {
                            Text("🏆 ハイスコア: \(gameState.miniGameHighScore)")
                                .font(.subheadline.bold())
                                .foregroundStyle(.orange)
                        }

                        Button {
                            startGame()
                        } label: {
                            HStack {
                                Text("🎮")
                                Text("スタート！")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 40)

                        Text("報酬: スコア×2コイン + 親密度")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()
            }
            .padding(.top, 40)
        }
        .sheet(isPresented: $showResult) {
            if let result = result {
                MiniGameResultSheet(result: result, isNewHighScore: tapCount > gameState.miniGameHighScore)
            }
        }
    }

    private func startGame() {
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

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func hitTarget() {
        tapCount += 1
        showTargetHit = true

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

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

        // 報酬付与
        if let r = result {
            gameState.coins += r.coins
            gameState.affinity += r.affinity
            gameState.boostMood(amount: 25)
            let dopamineGain = min(Double(tapCount) * 0.5, 30)
            gameState.addDopamine(dopamineGain)
        }

        // ハイスコア更新
        if tapCount > gameState.miniGameHighScore {
            gameState.miniGameHighScore = tapCount
        }

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        showResult = true
    }
}

// MARK: - 結果シート

struct MiniGameResultSheet: View {
    let result: MiniGameResult
    let isNewHighScore: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            if isNewHighScore {
                Text("🎉 新記録！ 🎉")
                    .font(.title.bold())
                    .foregroundStyle(.orange)
            } else {
                Text("おつかれさま！")
                    .font(.title.bold())
            }

            Text("🐾 \(result.score) タップ")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(.pink)

            VStack(spacing: 12) {
                HStack {
                    Text("💰")
                    Text("+\(Int(result.coins)) コイン")
                        .font(.headline)
                }

                HStack {
                    Text("❤️")
                    Text("+\(String(format: "%.1f", result.affinity)) 親密度")
                        .font(.headline)
                }
            }
            .padding()
            .background(Color.pink.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                dismiss()
            } label: {
                Text("OK!")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.pink)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

#Preview {
    MiniGameView(gameState: GameState())
}
