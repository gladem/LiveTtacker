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
    var preflop: PreflopAction
    var potSize: PotSize
    var result: Int
    var board: String?
    var villainCards: String?
    var villain: Player?
    var villainPosition: Position?
    var villainStackSize: Int?
    var heroStackSize: Int?
    var street: Street
    var isBluff: Bool
    var notes: String?

    init(
        session: Session,
        handNumber: Int,
        position: Position,
        preflop: PreflopAction,
        potSize: PotSize = .small,
        result: Int,
        street: Street = .preflop,
        isBluff: Bool = false
    ) {
        self.id = UUID()
        self.session = session
        self.handNumber = handNumber
        self.timestamp = Date()
        self.position = position
        self.preflop = preflop
        self.potSize = potSize
        self.result = result
        self.street = street
        self.isBluff = isBluff
    }
}
