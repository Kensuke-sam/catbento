import SwiftUI
import SpriteKit

struct HomeView: View {
    var gameState: GameState
    @State private var scene: KitchenScene?
    @State private var buffTimeRemaining: Int = 0
    @State private var buffTimer: Timer?

    var body: some View {
        VStack(spacing: 0) {
            // コイン表示
            HStack {
                Image(systemName: "circle.fill")
                    .foregroundStyle(.yellow)
                Text("\(formattedCoins) コイン")
                    .font(.title2.bold())
                    .contentTransition(.numericText())
            }
            .padding()

            // レート表示
            Text(String(format: "%.1f コイン/秒", gameState.currentRate))
                .font(.caption)
                .foregroundStyle(.secondary)

            // バフ表示
            if gameState.isBuffActive {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("ブースト中!")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                    if buffTimeRemaining > 0 {
                        Text("(\(buffTimeRemaining)秒)")
                            .font(.caption)
                            .foregroundStyle(.orange.opacity(0.8))
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 12)
                .background(Color.orange.opacity(0.15))
                .clipShape(Capsule())
            }

            // ゲームシーン
            if let scene {
                SpriteView(scene: scene)
                    .frame(height: 400)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
            }

            Text("キッチンをタップしてブースト!")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 8)

            Spacer()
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
        }
        .onDisappear {
            buffTimer?.invalidate()
            buffTimer = nil
        }
        .onChange(of: gameState.selectedCat) { _, _ in
            scene?.refreshCat()
        }
        .onChange(of: gameState.isBuffActive) { _, isActive in
            if isActive {
                startBuffTimer()
            }
        }
    }

    private var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    private func startBuffTimer() {
        buffTimer?.invalidate()
        updateBuffTime()
        buffTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            updateBuffTime()
        }
    }

    private func updateBuffTime() {
        let remaining = gameState.buffEndTime.timeIntervalSince(Date())
        buffTimeRemaining = max(0, Int(remaining))
        if remaining <= 0 {
            buffTimer?.invalidate()
            buffTimer = nil
        }
    }
}

#Preview {
    HomeView(gameState: GameState())
}
