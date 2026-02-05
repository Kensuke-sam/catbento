import SwiftUI

struct ContentView: View {
    var gameState: GameState

    var body: some View {
        TabView {
            HomeView(gameState: gameState)
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }

            MiniGameView(gameState: gameState)
                .tabItem {
                    Label("ゲーム", systemImage: "gamecontroller.fill")
                }

            GachaView(gameState: gameState)
                .tabItem {
                    Label("ガチャ", systemImage: "sparkles")
                }

            CollectionView(gameState: gameState)
                .tabItem {
                    Label("図鑑", systemImage: "book.fill")
                }

            AchievementsView(gameState: gameState)
                .tabItem {
                    Label("実績", systemImage: "trophy.fill")
                }

            TrickPracticeView(gameState: gameState)
                .tabItem {
                    Label("特技", systemImage: "star.circle.fill")
                }
        }
    }
}

#Preview {
    ContentView(gameState: GameState())
}
