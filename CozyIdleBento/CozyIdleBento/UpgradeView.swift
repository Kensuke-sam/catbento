import SwiftUI

struct UpgradeView: View {
    var body: some View {
        NavigationStack {
            List {
                Text("Upgrades coming soon...")
            }
            .navigationTitle("Upgrade")
        }
    }
}

#Preview {
    UpgradeView()
}
