import SwiftUI

struct CollectionView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Cats") {
                    Text("Coming soon...")
                }
                Section("Ingredients") {
                    Text("Coming soon...")
                }
                Section("Bento Boxes") {
                    Text("Coming soon...")
                }
            }
            .navigationTitle("Collection")
        }
    }
}

#Preview {
    CollectionView()
}
