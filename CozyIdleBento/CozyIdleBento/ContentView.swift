import SwiftUI

struct ContentView: View {
    var gameState: GameState

    var body: some View {
        TabView {
            HomeView(gameState: gameState)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            UpgradeView()
                .tabItem {
                    Label("Upgrade", systemImage: "arrow.up.circle.fill")
                }

            CollectionView()
                .tabItem {
                    Label("Collection", systemImage: "book.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView(gameState: GameState())
}
