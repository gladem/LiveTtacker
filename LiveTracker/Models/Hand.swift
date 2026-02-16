import Foundation
import SwiftData

@Model
final class Hand {
    var id: UUID
    var session: Session?
    var handNumber: Int
    var timestamp: Date
    var position: Position
    var holeCards: String?
    var potSize: PotSize
    var result: Int
    var villainCards: String?
    var villain: Player?
    var villainPosition: Position?
    var villainStackSize: Int?
    var heroStackSize: Int?
    var isBluff: Bool
    var notes: String?

    @Relationship(deleteRule: .cascade, inverse: \StreetAction.hand)
    var streetActions: [StreetAction] = []

    var sortedActions: [StreetAction] {
        streetActions.sorted { $0.order < $1.order }
    }

    var lastStreet: Street {
        sortedActions.last?.street ?? .preflop
    }

    var wentToShowdown: Bool {
        streetActions.contains { $0.street == .river && $0.action != .fold }
    }

    var preflopAction: StreetActionType? {
        streetActions.first { $0.street == .preflop }?.action
    }

    func action(on street: Street) -> StreetAction? {
        streetActions.first { $0.street == street }
    }

    var actionSummary: String {
        sortedActions.map { "\($0.street.rawValue): \($0.action.rawValue)" }.joined(separator: " → ")
    }

    var shortSummary: String {
        sortedActions.map { abbreviation(for: $0) }.joined(separator: "→")
    }

    init(
        session: Session,
        handNumber: Int,
        position: Position,
        potSize: PotSize = .small,
        result: Int,
        isBluff: Bool = false
    ) {
        self.id = UUID()
        self.session = session
        self.handNumber = handNumber
        self.timestamp = Date()
        self.position = position
        self.potSize = potSize
        self.result = result
        self.isBluff = isBluff
    }

    private func abbreviation(for sa: StreetAction) -> String {
        let streetChar: String
        switch sa.street {
        case .preflop: streetChar = "P"
        case .flop: streetChar = "F"
        case .turn: streetChar = "T"
        case .river: streetChar = "R"
        }

        let actionChar: String
        switch sa.action {
        case .fold: actionChar = "f"
        case .check: actionChar = "x"
        case .call: actionChar = "c"
        case .bet: actionChar = "b"
        case .raise: actionChar = "r"
        case .threeBet: actionChar = "3"
        case .fourBetPlus: actionChar = "4"
        case .allIn: actionChar = "A"
        }

        if let amount = sa.betAmount, amount > 0 {
            return "\(streetChar)\(actionChar)$\(amount)"
        }
        return "\(streetChar)\(actionChar)"
    }
}
