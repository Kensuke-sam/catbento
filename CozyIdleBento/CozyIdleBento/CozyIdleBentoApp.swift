import SwiftUI

@main
struct CozyIdleBentoApp: App {
    @State private var gameState = GameState()
    @State private var showWelcome = true
    @Environment(\.scenePhase) private var scenePhase
    
    private var timeSinceLastActive: TimeInterval {
        Date().timeIntervalSince(gameState.lastActiveAt)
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
