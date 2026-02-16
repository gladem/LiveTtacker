import Foundation
import SwiftData

@Model
final class Player {
    var id: UUID
    var name: String
    var defaultStackSize: Int?
    var playerType: PlayerType?
    var notes: String?
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Hand.villain)
    var hands: [Hand] = []

    init(name: String, playerType: PlayerType? = .unknown, defaultStackSize: Int? = nil) {
        self.id = UUID()
        self.name = name
        self.playerType = playerType
        self.defaultStackSize = defaultStackSize
        self.createdAt = Date()
    }
}
