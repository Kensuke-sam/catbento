import SwiftUI

struct DailyMissionView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var claimedMission: String?
    @State private var showRewardAnimation = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // ヘッダー
                VStack(spacing: 4) {
                    Text("今日のミッション")
                        .font(.headline)
                    Text("クリアしてジェムをゲット!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top)

                // ミッション一覧
                VStack(spacing: 12) {
                    ForEach(gameState.dailyMissions) { mission in
                        MissionRow(
                            mission: mission,
                            canClaim: gameState.canClaimMission(mission.id),
                            onClaim: {
                                if gameState.claimMissionReward(missionId: mission.id) != nil {
                                    claimedMission = mission.id
                                    showRewardAnimation = true
                                    let generator = UINotificationFeedbackGenerator()
                                    generator.notificationOccurred(.success)
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal)

                // 全クリアボーナス
                if gameState.allMissionsCompleted {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                        Text("全ミッションクリア!")
                            .font(.subheadline.bold())
                            .foregroundStyle(.orange)
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Spacer()

                // リセット時間
                Text("ミッションは毎日リセットされます")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.bottom)
            }
            .navigationTitle("ミッション")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .overlay {
                if showRewardAnimation {
                    RewardPopup(
                        text: "ジェムゲット!",
                        emoji: "ð",
                        onComplete: {
                            showRewardAnimation = false
                            claimedMission = nil
                        }
                    )
                }
            }
        }
    }
}

// MARK: - ミッション行

private struct MissionRow: View {
    let mission: DailyMission
    let canClaim: Bool
    let onClaim: () -> Void

    private var isClaimed: Bool {
        mission.progress < 0
    }

    private var progressWidth: Double {
        isClaimed ? 1.0 : mission.progressRatio
    }

    private var progressColor: Color {
        if isClaimed {
            return Color.gray
        } else if mission.isCompleted {
            return Color.green
        } else {
            return Color.blue
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            // アイコン
            Text(mission.type.icon)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(isClaimed ? Color.gray.opacity(0.2) : Color.blue.opacity(0.1))
                )

            // ミッション内容
            VStack(alignment: .leading, spacing: 4) {
                Text(mission.name)
                    .font(.subheadline.bold())
                    .foregroundStyle(isClaimed ? .secondary : .primary)

                // プログレスバー
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.2))
                        Capsule()
                            .fill(progressColor)
                            .frame(width: geo.size.width * progressWidth)
                    }
                }
                .frame(height: 6)

                // 進捗テキスト
                Text(isClaimed ? "達成済み" : "\(min(mission.progress, mission.target))/\(mission.target)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // 報酬
            VStack(spacing: 2) {
                if isClaimed {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.title2)
                } else if canClaim {
                    Button {
                        onClaim()
                    } label: {
                        HStack(spacing: 4) {
                            Text("ð")
                            Text("+\(mission.gemReward)")
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                } else {
                    HStack(spacing: 2) {
                        Text("ð")
                            .font(.caption)
                        Text("+\(mission.gemReward)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

// MARK: - 報酬ポップアップ

private struct RewardPopup: View {
    let text: String
    let emoji: String
    let onComplete: () -> Void

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 50))
            Text(text)
                .font(.headline)
                .foregroundStyle(.blue)
        }
        .padding(30)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeOut(duration: 0.2)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    onComplete()
                }
            }
        }
    }
}

#Preview {
    DailyMissionView(gameState: GameState())
}
