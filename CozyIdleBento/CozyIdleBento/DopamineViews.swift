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

#Preview {
    SurpriseOverlay(event: .rainbowCat) { }
}
