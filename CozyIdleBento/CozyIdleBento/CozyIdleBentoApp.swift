import SwiftUI

@main
struct CozyIdleBentoApp: App {
    @State private var gameState = GameState()
    @State private var showWelcome = true
    @Environment(\.scenePhase) private var scenePhase
    
    private var timeSinceLastActive: TimeInterval {
        Date().timeIntervalSince(gameState.lastActiveAt)
    }
    
    /// オフラインで獲得したコインを計算・適用
    private func processOfflineEarnings() {
        gameState.startTicking()
        let earned = gameState.calculateOfflineEarnings()
        if earned > 1 {
            gameState.pendingOfflineEarnings = earned
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView(gameState: gameState)
                
                // 起動時のお出迎え演出
                if showWelcome {
                    WelcomeAnimationView(
                        showWelcome: $showWelcome,
                        timeSinceLastOpen: timeSinceLastActive
                    )
                    .transition(.opacity)
                    .zIndex(100)
                }
            }
            .animation(.easeOut(duration: 0.3), value: showWelcome)
            .task {
                processOfflineEarnings()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background, .inactive:
                gameState.stopTicking()
                gameState.saveTimestamp()
            case .active:
                processOfflineEarnings()
            @unknown default:
                break
            }
        }
    }
}
