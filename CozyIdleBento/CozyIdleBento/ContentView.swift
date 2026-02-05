import SwiftUI

struct ContentView: View {
    var gameState: GameState

    var body: some View {
        TabView {
            HomeView(gameState: gameState)
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }

            GachaView(gameState: gameState)
                .tabItem {
                    Label("ガチャ", systemImage: "sparkles")
                }

            UpgradeView(gameState: gameState)
                .tabItem {
                    Label("強化", systemImage: "arrow.up.circle.fill")
                }

            CollectionView(gameState: gameState)
                .tabItem {
                    Label("図鑑", systemImage: "book.fill")
                }

            SettingsView(gameState: gameState)
                .tabItem {
                    Label("設定", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView(gameState: GameState())
}
