import SwiftUI

struct ContentView: View {
    var gameState: GameState

    var body: some View {
        TabView {
            HomeView(gameState: gameState)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            UpgradeView(gameState: gameState)
                .tabItem {
                    Label("Upgrade", systemImage: "arrow.up.circle.fill")
                }

            CollectionView(gameState: gameState)
                .tabItem {
                    Label("Collection", systemImage: "book.fill")
                }

            SettingsView(gameState: gameState)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView(gameState: GameState())
}
