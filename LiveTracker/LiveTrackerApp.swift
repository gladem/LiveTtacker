import SwiftUI
import SwiftData

@main
struct LiveTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Session.self, Hand.self, Player.self, StreetAction.self])
    }
}
