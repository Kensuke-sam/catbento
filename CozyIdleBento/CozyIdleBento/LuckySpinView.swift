import SwiftUI

struct LuckySpinView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var isSpinning = false
    @State private var rotation: Double = 0
    @State private var result: SpinReward?
    @State private var showResult = false

    // ルーレットのセグメント
    private let segments: [SpinReward] = [
        .coins50, .gem1, .coins100, .feverTicket,
        .coins200, .gem3, .coins500, .jackpot
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // タイトル
                VStack(spacing: 4) {
                    Text("ラッキースピン")
                        .font(.title2.bold())
                    Text("毎日1回無料! 追加は\(GameState.spinCostGems)ジェム")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // 累計スピン数
                HStack {
                    Text("累計: \(gameState.totalSpins)回")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        Text("ð")
                        Text("\(gameState.gems)")
                            .font(.caption.bold())
                    }
                }
                .padding(.horizontal, 40)

                // ルーレット
                ZStack {
                    // 背景
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.orange.opacity(0.3), .yellow.opacity(0.1)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 150
                            )
                        )
                        .frame(width: 300, height: 300)

                    // ルーレット本体
                    RouletteWheel(segments: segments)
                        .frame(width: 280, height: 280)
                        .rotationEffect(.degrees(rotation))

                    // 中央の針
                    VStack {
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.title)
                            .foregroundStyle(.red)
                            .shadow(radius: 2)
                        Spacer()
                    }
                    .frame(height: 160)

                    // 中央の円
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.white, .gray.opacity(0.2)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 60, height: 60)
                        .shadow(radius: 3)

                    Text("ð±")
                        .font(.title)
                }
                .padding(.vertical, 20)

                // スピンボタン
                VStack(spacing: 12) {
                    // 無料スピン
                    Button {
                        performSpin(free: true)
                    } label: {
                        HStack {
                            Text("ð°")
                            Text(gameState.canFreeSpin ? "無料スピン!" : "明日また来てね")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            gameState.canFreeSpin && !isSpinning
                                ? LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.gray.opacity(0.5), .gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                    .disabled(!gameState.canFreeSpin || isSpinning)

                    // ジェムスピン
                    Button {
                        performSpin(free: false)
                    } label: {
                        HStack {
                            Text("ð")
                            Text("\(GameState.spinCostGems)ジェムでスピン")
                                .font(.subheadline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            gameState.gems >= GameState.spinCostGems && !isSpinning
                                ? LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.gray.opacity(0.5), .gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                    .disabled(gameState.gems < GameState.spinCostGems || isSpinning)
                }
                .padding(.horizontal, 40)

                Spacer()
            }
            .navigationTitle("ルーレット")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .overlay {
                if showResult, let reward = result {
                    SpinResultOverlay(reward: reward) {
                        showResult = false
                        result = nil
                    }
                }
            }
        }
    }

    private func performSpin(free: Bool) {
        guard !isSpinning else { return }

        let spinResult: SpinReward?
        if free {
            spinResult = gameState.spinFree()
        } else {
            spinResult = gameState.spinWithGems()
        }

        guard let reward = spinResult else { return }

        isSpinning = true
        result = reward

        // 結果のセグメント位置を計算
        let segmentAngle = 360.0 / Double(segments.count)
        let targetIndex = segments.firstIndex(of: reward) ?? 0
        // 針が上向きなので、そのセグメントが上に来るように
        let targetAngle = Double(targetIndex) * segmentAngle + segmentAngle / 2

        // 回転アニメーション（5-8回転 + 目標位置）
        let spins = Double.random(in: 5...8)
        let totalRotation = spins * 360 + (360 - targetAngle)

        let generator = UIImpactFeedbackGenerator(style: .medium)

        withAnimation(.easeInOut(duration: 4)) {
            rotation += totalRotation
        }

        // 回転中のフィードバック
        for i in 0..<20 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                if isSpinning {
                    generator.impactOccurred()
                }
            }
        }

        // 結果表示
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.2) {
            isSpinning = false
            showResult = true
            let successGenerator = UINotificationFeedbackGenerator()
            successGenerator.notificationOccurred(reward == .jackpot ? .success : .warning)
        }
    }
}

// MARK: - ルーレットホイール

private struct RouletteWheel: View {
    let segments: [SpinReward]

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: size / 2, y: size / 2)
            let radius = size / 2

            ZStack {
                ForEach(0..<segments.count, id: \.self) { index in
                    let startAngle = Angle(degrees: Double(index) * 360 / Double(segments.count) - 90)
                    let endAngle = Angle(degrees: Double(index + 1) * 360 / Double(segments.count) - 90)

                    // セグメント
                    Path { path in
                        path.move(to: center)
                        path.addArc(
                            center: center,
                            radius: radius,
                            startAngle: startAngle,
                            endAngle: endAngle,
                            clockwise: false
                        )
                        path.closeSubpath()
                    }
                    .fill(segmentColor(for: index))

                    // アイコン
                    let midAngle = Angle(degrees: (startAngle.degrees + endAngle.degrees) / 2)
                    let labelRadius = radius * 0.65
                    let labelX = center.x + labelRadius * cos(midAngle.radians)
                    let labelY = center.y + labelRadius * sin(midAngle.radians)

                    Text(segments[index].emoji)
                        .font(.title3)
                        .position(x: labelX, y: labelY)
                }

                // 外枠
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 8
                    )
            }
        }
    }

    private func segmentColor(for index: Int) -> Color {
        let colors: [Color] = [
            .yellow.opacity(0.8),
            .blue.opacity(0.6),
            .orange.opacity(0.7),
            .purple.opacity(0.6),
            .green.opacity(0.6),
            .cyan.opacity(0.6),
            .pink.opacity(0.6),
            .red.opacity(0.7)
        ]
        return colors[index % colors.count]
    }
}

// MARK: - 結果オーバーレイ

private struct SpinResultOverlay: View {
    let reward: SpinReward
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0

    private var isJackpot: Bool {
        reward == .jackpot
    }

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }

            // 結果カード
            VStack(spacing: 16) {
                if isJackpot {
                    Text("JACKPOT!")
                        .font(.largeTitle.bold())
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }

                Text(reward.emoji)
                    .font(.system(size: isJackpot ? 80 : 60))

                Text(reward.displayName)
                    .font(.title2.bold())
                    .foregroundStyle(isJackpot ? .orange : .primary)

                Button {
                    dismiss()
                } label: {
                    Text("OK")
                        .font(.headline)
                        .frame(width: 120)
                        .padding(.vertical, 12)
                        .background(
                            isJackpot
                                ? LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.top, 8)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        isJackpot
                            ? LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [.white.opacity(0.5), .clear], startPoint: .top, endPoint: .bottom),
                        lineWidth: 2
                    )
            )
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.2)) {
            opacity = 0
            scale = 0.8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            onDismiss()
        }
    }
}

#Preview {
    LuckySpinView(gameState: GameState())
}
