import SwiftUI

@main
struct CozyIdleBentoApp: App {
    @State private var gameState = GameState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(gameState: gameState)
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background, .inactive:
                gameState.saveTimestamp()
            case .active:
                let earned = gameState.calculateOfflineEarnings()
                if earned > 1 {
                    gameState.pendingOfflineEarnings = earned
                }
            @unknown default:
                break
            }
        }
    }
}
