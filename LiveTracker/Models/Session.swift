import Foundation
import SwiftData

@Model
final class Session {
    var id: UUID
    var date: Date
    var location: String
    var stakes: String
    var buyIn: Int
    var cashOut: Int?
    var notes: String?

    @Relationship(deleteRule: .cascade, inverse: \Hand.session)
    var hands: [Hand] = []

    var profit: Int? {
        guard let cashOut = cashOut else { return nil }
        return cashOut - buyIn
    }

    var runningProfit: Int {
        hands.reduce(0) { $0 + $1.result }
    }

    var isActive: Bool {
        cashOut == nil
    }

    init(location: String, stakes: String, buyIn: Int) {
        self.id = UUID()
        self.date = Date()
        self.location = location
        self.stakes = stakes
        self.buyIn = buyIn
    }
}
