import SwiftUI

struct SettingsView: View {
    var gameState: GameState

    var body: some View {
        NavigationStack {
            List {
                Text("Settings coming soon...")
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView(gameState: GameState())
}
