import SwiftUI

struct SettingsView: View {
    var gameState: GameState
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section("Sound") {
                    Toggle("BGM", isOn: Binding(
                        get: { gameState.isBGMEnabled },
                        set: { gameState.isBGMEnabled = $0 }
                    ))
                    Toggle("Sound Effects", isOn: Binding(
                        get: { gameState.isSEEnabled },
                        set: { gameState.isSEEnabled = $0 }
                    ))
                }

                Section("Data") {
                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label("Reset All Data", systemImage: "trash")
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0 (MVP)")
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog(
                "Reset All Data?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) {
                    gameState.resetAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all your progress including coins, upgrades, and collections. This cannot be undone.")
            }
        }
    }
}

#Preview {
    SettingsView(gameState: GameState())
}
