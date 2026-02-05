import SwiftUI

@main
struct CozyIdleBentoApp: App {
    @State private var gameState = GameState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(gameState: gameState)
                .task {
                    gameState.startTicking()
                    let earned = gameState.calculateOfflineEarnings()
                    if earned > 1 {
                        gameState.pendingOfflineEarnings = earned
                    }
                }
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background, .inactive:
                gameState.stopTicking()
                gameState.saveTimestamp()
            case .active:
                gameState.startTicking()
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
