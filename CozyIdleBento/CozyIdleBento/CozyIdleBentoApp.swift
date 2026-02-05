import SwiftUI

@main
struct CozyIdleBentoApp: App {
    @State private var gameState = GameState()

    var body: some Scene {
        WindowGroup {
            ContentView(gameState: gameState)
        }
    }
}
