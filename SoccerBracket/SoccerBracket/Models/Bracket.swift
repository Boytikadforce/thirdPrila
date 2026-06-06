import Foundation

/// Knockout rounds, in play order.
enum Round: String, Codable, CaseIterable, Comparable {
    case r16 = "R16"
    case quarter = "QF"
    case semi = "SF"
    case final = "F"

    var displayName: String {
        switch self {
        case .r16: return String(localized: "Round of 16")
        case .quarter: return String(localized: "Quarter-finals")
        case .semi: return String(localized: "Semi-finals")
        case .final: return String(localized: "Final")
        }
    }

    var shortName: String {
        switch self {
        case .r16: return String(localized: "R16")
        case .quarter: return String(localized: "QF")
        case .semi: return String(localized: "SF")
        case .final: return String(localized: "Final")
        }
    }

    /// Base points for a correct pick at this round.
    var basePoints: Int {
        switch self {
        case .r16: return 10
        case .quarter: return 20
        case .semi: return 40
        case .final: return 80
        }
    }

    var matchCount: Int {
        switch self {
        case .r16: return 8
        case .quarter: return 4
        case .semi: return 2
        case .final: return 1
        }
    }

    var next: Round? {
        switch self {
        case .r16: return .quarter
        case .quarter: return .semi
        case .semi: return .final
        case .final: return nil
        }
    }

    private var order: Int {
        switch self {
        case .r16: return 0
        case .quarter: return 1
        case .semi: return 2
        case .final: return 3
        }
    }

    static func < (lhs: Round, rhs: Round) -> Bool { lhs.order < rhs.order }
}

/// A slot in the knockout tree, e.g. "R16_3" or "F_0". Slot topology is fixed:
/// winners of R16 slots (2i, 2i+1) meet in QF slot i, and so on up the tree.
struct MatchSlot: Codable, Hashable {
    let round: Round
    let index: Int

    var id: String { "\(round.rawValue)_\(index)" }

    init(round: Round, index: Int) {
        self.round = round
        self.index = index
    }

    init?(id: String) {
        let parts = id.split(separator: "_")
        guard parts.count == 2,
              let round = Round(rawValue: String(parts[0])),
              let index = Int(parts[1]),
              index >= 0, index < round.matchCount else { return nil }
        self.init(round: round, index: index)
    }

    /// The slot whose winner feeds this slot from the top/bottom side.
    var feederSlots: (MatchSlot, MatchSlot)? {
        guard let prev = previousRound else { return nil }
        return (MatchSlot(round: prev, index: index * 2),
                MatchSlot(round: prev, index: index * 2 + 1))
    }

    var nextSlot: MatchSlot? {
        guard let next = round.next else { return nil }
        return MatchSlot(round: next, index: index / 2)
    }

    private var previousRound: Round? {
        switch round {
        case .r16: return nil
        case .quarter: return .r16
        case .semi: return .quarter
        case .final: return .semi
        }
    }

    static func all(in round: Round) -> [MatchSlot] {
        (0..<round.matchCount).map { MatchSlot(round: round, index: $0) }
    }

    /// Standard World-Cup style R16 pairings: (group of winner, group of runner-up).
    /// Slot i pairs `pairings[i].0`'s winner against `pairings[i].1`'s runner-up.
    static let r16Pairings: [(String, String)] = [
        ("A", "B"), ("C", "D"), ("E", "F"), ("G", "H"),
        ("B", "A"), ("D", "C"), ("F", "E"), ("H", "G"),
    ]
}

/// The player's frozen prediction. Confidence tokens: three ×2 and one ×3,
/// attachable to knockout picks for risk/reward scoring.
struct Prediction: Codable {
    /// Group letter → [predicted winner, predicted runner-up] (order matters).
    var groupPicks: [String: [TeamID]] = [:]
    /// Slot id ("R16_0"...) → team picked to win that slot.
    var bracketPicks: [String: TeamID] = [:]
    /// Slot id → multiplier (2 or 3). Absent = ×1.
    var confidence: [String: Int] = [:]

    var champion: TeamID? { bracketPicks[MatchSlot(round: .final, index: 0).id] }

    func multiplier(for slot: MatchSlot) -> Int { confidence[slot.id] ?? 1 }

    /// Teams the player advanced out of the given round (i.e. picked winners).
    func advancers(from round: Round) -> Set<TeamID> {
        Set(MatchSlot.all(in: round).compactMap { bracketPicks[$0.id] })
    }
}
