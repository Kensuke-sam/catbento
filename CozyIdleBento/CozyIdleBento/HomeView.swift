import SwiftUI
import SpriteKit

struct HomeView: View {
    var gameState: GameState
    @State private var timer: Timer?

    private var scene: KitchenScene {
        let scene = KitchenScene(size: CGSize(width: 400, height: 400))
        scene.scaleMode = .aspectFill
        scene.gameState = gameState
        return scene
    }

    var body: some View {
        VStack(spacing: 0) {
            // Coins display
            HStack {
                Image(systemName: "circle.fill")
                    .foregroundStyle(.yellow)
                Text("\(Int(gameState.coins)) coins")
                    .font(.title2.bold())
            }
            .padding()

            // Rate display
            Text(String(format: "%.1f coins/sec", gameState.currentRate))
                .font(.caption)
                .foregroundStyle(.secondary)

            if gameState.isBuffActive {
                Text("Boost active!")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
            }

            // SpriteKit scene
            SpriteView(scene: scene)
                .frame(height: 400)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

            Text("Tap the kitchen to boost!")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 8)

            Spacer()
        }
        .alert("Welcome back!",
               isPresented: .init(
                   get: { gameState.pendingOfflineEarnings > 0 },
                   set: { if !$0 { gameState.pendingOfflineEarnings = 0 } }
               )) {
            Button("Nice!") {
                gameState.pendingOfflineEarnings = 0
            }
        } message: {
            Text("Your cat earned \(Int(gameState.pendingOfflineEarnings)) coins while you were away!")
        }
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                gameState.tick(delta: 1.0)
            }
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
    }
}

#Preview {
    HomeView(gameState: GameState())
}
