import SwiftUI

struct LoginBonusSheet: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var reward: LoginBonusReward?
    @State private var showReward = false

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                LinearGradient(
                    colors: [
                        Color(red: 0.95, green: 0.85, blue: 0.7),
                        Color(red: 1.0, green: 0.9, blue: 0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    // タイトル
                    VStack(spacing: 4) {
                        Text("ð ログインボーナス")
                            .font(.title.bold())
                            .foregroundStyle(.brown)

                        Text("連続\(gameState.loginStreak)日目")
                            .font(.headline)
                            .foregroundStyle(.orange)
                    }
                    .padding(.top, 20)

                    // 7日間のプログレス
                    HStack(spacing: 8) {
                        ForEach(1...7, id: \.self) { day in
                            dayCircle(day: day)
                        }
                    }
                    .padding(.horizontal)

                    // 報酬表示または受取ボタン
                    if let reward = reward {
                        // 受取完了表示
                        VStack(spacing: 16) {
                            Text(reward.message)
                                .font(.title2.bold())
                                .foregroundStyle(.brown)

                            HStack(spacing: 24) {
                                VStack {
                                    Text("ð°")
                                        .font(.title)
                                    Text("+\(Int(reward.coins))")
                                        .font(.headline)
                                        .foregroundStyle(.orange)
                                    Text("コイン")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                VStack {
                                    Text("â¤ï¸")
                                        .font(.title)
                                    Text("+\(Int(reward.affinity))")
                                        .font(.headline)
                                        .foregroundStyle(.pink)
                                    Text("親密度")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding()
                            .background(.white.opacity(0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .scaleEffect(showReward ? 1 : 0.5)
                        .opacity(showReward ? 1 : 0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: showReward)
                    } else if gameState.canClaimLoginBonus {
                        // 受取ボタン
                        Button {
                            claimBonus()
                        } label: {
                            HStack {
                                Text("ð")
                                Text("ボーナスを受け取る!")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 40)
                    } else {
                        // 受取済み
                        VStack(spacing: 8) {
                            Text("â 本日のボーナス受取済み")
                                .font(.headline)
                                .foregroundStyle(.green)
                            Text("また明日来てね!")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.white.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Spacer()

                    // 閉じるボタン
                    Button {
                        dismiss()
                    } label: {
                        Text("閉じる")
                            .font(.headline)
                            .foregroundStyle(.brown)
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private func dayCircle(day: Int) -> some View {
        let currentDay = ((gameState.loginStreak - 1) % 7) + 1
        let isPast = day < currentDay || (day == currentDay && gameState.hasClaimedLoginBonus)
        let isCurrent = day == currentDay && !gameState.hasClaimedLoginBonus && gameState.canClaimLoginBonus
        let isCurrentClaimed = day == currentDay && gameState.hasClaimedLoginBonus

        ZStack {
            Circle()
                .fill(
                    isPast || isCurrentClaimed
                        ? Color.orange
                        : isCurrent
                            ? Color.yellow
                            : Color.white.opacity(0.5)
                )
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(day == 7 ? Color.orange : Color.clear, lineWidth: 2)
                )

            if isPast || isCurrentClaimed {
                Image(systemName: "checkmark")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            } else {
                Text("\(day)")
                    .font(.caption.bold())
                    .foregroundStyle(isCurrent ? .orange : .gray)
            }
        }
    }

    private func claimBonus() {
        reward = gameState.claimLoginBonus()
        if reward != nil {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                showReward = true
            }
        }
    }
}

#Preview {
    LoginBonusSheet(gameState: GameState())
}
