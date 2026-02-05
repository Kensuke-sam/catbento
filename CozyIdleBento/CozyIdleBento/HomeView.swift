import SwiftUI

struct HomeView: View {
    var body: some View {
        VStack {
            Text("Kitchen")
                .font(.title)
            Spacer()
            Text("Coins: 0")
                .font(.headline)
        }
        .padding()
    }
}

#Preview {
    HomeView()
}
