import Foundation

enum Position: String, Codable, CaseIterable, Identifiable {
    case utg = "UTG"
    case mp = "MP"
    case co = "CO"
    case btn = "BTN"
    case sb = "SB"
    case bb = "BB"

    var id: String { rawValue }
}

enum Street: String, Codable, CaseIterable, Identifiable {
    case preflop = "Preflop"
    case flop = "Flop"
    case turn = "Turn"
    case river = "River"

    var id: String { rawValue }

    var next: Street? {
        switch self {
        case .preflop: return .flop
        case .flop: return .turn
        case .turn: return .river
        case .river: return nil
        }
    }
}

enum StreetActionType: String, Codable, CaseIterable, Identifiable {
    case fold = "Fold"
    case check = "Check"
    case call = "Call"
    case bet = "Bet"
    case raise = "Raise"
    case threeBet = "3-Bet"
    case fourBetPlus = "4-Bet+"
    case allIn = "All-In"

    var id: String { rawValue }

    var isAggressive: Bool {
        switch self {
        case .bet, .raise, .threeBet, .fourBetPlus, .allIn: return true
        case .fold, .check, .call: return false
        }
    }

    var endHand: Bool {
        self == .fold
    }
}

enum PotSize: String, Codable, CaseIterable, Identifiable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"

    var id: String { rawValue }
}

enum PlayerType: String, Codable, CaseIterable, Identifiable {
    case tag = "TAG"
    case lag = "LAG"
    case nit = "Nit"
    case callingStation = "Calling Station"
    case maniac = "Maniac"
    case unknown = "Unknown"

    var id: String { rawValue }

    var color: String {
        switch self {
        case .tag: return "blue"
        case .lag: return "red"
        case .nit: return "gray"
        case .callingStation: return "orange"
        case .maniac: return "purple"
        case .unknown: return "secondary"
        }
    }
}
