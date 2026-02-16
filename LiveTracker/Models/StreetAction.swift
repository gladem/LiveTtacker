import Foundation
import SwiftData

@Model
final class StreetAction {
    var id: UUID
    var hand: Hand?
    var street: Street
    var action: StreetActionType
    var betAmount: Int?
    var boardCards: String?

    var order: Int {
        switch street {
        case .preflop: return 0
        case .flop: return 1
        case .turn: return 2
        case .river: return 3
        }
    }

    init(street: Street, action: StreetActionType, betAmount: Int? = nil, boardCards: String? = nil) {
        self.id = UUID()
        self.street = street
        self.action = action
        self.betAmount = betAmount
        self.boardCards = boardCards
    }
}
