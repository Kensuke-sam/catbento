import SwiftUI

struct AchievementsView: View {
    var gameState: GameState

    private var achieved: [Achievement] {
        Achievement.all.filter { gameState.achievedIds.contains($0.id) }
    }

    private var notAchieved: [Achievement] {
        Achievement.all.filter { !gameState.achievedIds.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            List {
                // 達成済み
                if !achieved.isEmpty {
                    Section {
                        ForEach(achieved) { achievement in
                            AchievementRow(achievement: achievement, isAchieved: true)
                        }
                    } header: {
                        HStack {
                            Text("ð 達成済み")
                            Spacer()
                            Text("\(achieved.count)/\(Achievement.all.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // 未達成
                Section {
                    ForEach(notAchieved) { achievement in
                        AchievementRow(achievement: achievement, isAchieved: false)
                    }
                } header: {
                    Text("ð チャレンジ中")
                }
            }
            .navigationTitle("実績")
        }
    }
}

// MARK: - 実績行

private struct AchievementRow: View {
    let achievement: Achievement
    let isAchieved: Bool

    var body: some View {
        HStack(spacing: 12) {
            // アイコン
            ZStack {
                Circle()
                    .fill(isAchieved ? Color.yellow.opacity(0.3) : Color.gray.opacity(0.2))
                    .frame(width: 44, height: 44)

                Text(achievement.icon)
                    .font(.title2)
                    .grayscale(isAchieved ? 0 : 1)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.name)
                    .font(.headline)
                    .foregroundStyle(isAchieved ? .primary : .secondary)

                Text(achievement.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isAchieved {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            } else {
                VStack {
                    Text("ð°")
                        .font(.caption)
                    Text("\(Int(achievement.reward))")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                }
            }
        }
        .opacity(isAchieved ? 1 : 0.7)
    }
}

#Preview {
    AchievementsView(gameState: GameState())
}
