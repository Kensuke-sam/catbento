import SwiftUI

struct CatMoodView: View {
    @Environment(\.scenePhase) private var scenePhase
    var gameState: GameState
    @State private var currentDialogue: String = ""
    @State private var showDialogue = false
    @State private var dialogueTimer: Timer?

    var body: some View {
        VStack(spacing: 8) {
            // 気分バッジ
            HStack(spacing: 6) {
                Text(gameState.catMood.emoji)
                    .font(.title3)

                Text(gameState.catMood.message)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                // エネルギーバー
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.caption)
                        .foregroundStyle(energyColor)

                    ProgressView(value: gameState.moodEnergy, total: 100)
                        .progressViewStyle(.linear)
                        .tint(energyColor)
                        .frame(width: 60)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(moodBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // セリフ吹き出し
            if showDialogue {
                HStack {
                    Text("ð¬")
                    Text(currentDialogue)
                        .font(.caption)
                        .italic()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            startDialogueTimer()
        }
        .onDisappear {
            stopDialogueTimer()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                startDialogueTimer()
            } else {
                stopDialogueTimer()
            }
        }
    }

    private var energyColor: Color {
        if gameState.moodEnergy < 30 {
            return .red
        } else if gameState.moodEnergy < 60 {
            return .orange
        } else {
            return .green
        }
    }

    private var moodBackground: some ShapeStyle {
        switch gameState.catMood {
        case .happy:
            return Color.yellow.opacity(0.2)
        case .sleepy:
            return Color.purple.opacity(0.15)
        case .hungry:
            return Color.orange.opacity(0.2)
        case .playful:
            return Color.green.opacity(0.2)
        case .loving:
            return Color.pink.opacity(0.2)
        case .excited:
            return Color.yellow.opacity(0.3)
        }
    }

    private func startDialogueTimer() {
        stopDialogueTimer()
        // 5秒ごとにセリフ表示
        dialogueTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            withAnimation(.spring(response: 0.3)) {
                currentDialogue = CatDialogue.random(for: gameState.catMood)
                showDialogue = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    showDialogue = false
                }
            }
        }
    }

    private func stopDialogueTimer() {
        dialogueTimer?.invalidate()
        dialogueTimer = nil
    }
}

#Preview {
    CatMoodView(gameState: GameState())
        .padding()
}
