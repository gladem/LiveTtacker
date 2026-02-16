import SwiftUI

struct ContentView: View {
    var body: some View {
        SessionsListView()
            .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Session.self, Hand.self, Player.self], inMemory: true)
}
