import SwiftUI
import SpriteKit

struct HomeView: View {
    var gameState: GameState
    @State private var scene: KitchenScene?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "circle.fill")
                    .foregroundStyle(.yellow)
                Text("\(Int(gameState.coins)) コイン")
                    .font(.title2.bold())
            }
            .padding()

            Text(String(format: "%.1f コイン/秒", gameState.currentRate))
                .font(.caption)
                .foregroundStyle(.secondary)

            if gameState.isBuffActive {
                Text("ブースト中!")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
            }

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
        }
        .onChange(of: gameState.selectedCat) { _, _ in
            scene?.refreshCat()
        }
    }
}

#Preview {
    HomeView(gameState: GameState())
}
