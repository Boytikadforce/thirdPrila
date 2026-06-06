import Foundation

/// One simulated knockout match. Produced only by `TournamentSimulator`;
/// the AI pundit receives these as immutable facts.
struct MatchResult: Codable, Identifiable, Hashable {
    let slotID: String         // "R16_0"..."F_0"
    let round: Round
    let teamA: TeamID
    let teamB: TeamID
    let scoreA: Int
    let scoreB: Int
    let pensA: Int?            // penalty shootout, if the match was drawn
    let pensB: Int?
    let winner: TeamID

    var id: String { slotID }
    var loser: TeamID { winner == teamA ? teamB : teamA }
    var wentToPens: Bool { pensA != nil }

    var scoreText: String {
        var text = "\(scoreA)–\(scoreB)"
        if let pa = pensA, let pb = pensB { text += " (\(pa)–\(pb) pens)" }
        return text
    }
}

/// One simulated group game (used for table maths; not revealed one-by-one).
struct GroupGame: Codable, Hashable {
    let group: String
    let teamA: TeamID
    let teamB: TeamID
    let scoreA: Int
    let scoreB: Int
}

/// A team's final line in its group table.
struct GroupStanding: Codable, Hashable, Identifiable {
    let team: TeamID
    let points: Int
    let goalsFor: Int
    let goalsAgainst: Int

    var id: TeamID { team }
    var goalDiff: Int { goalsFor - goalsAgainst }
}

/// The full simulated tournament — the single source of truth for scoring.
struct TournamentResult: Codable {
    /// Group letter → final standings, best first. First two qualify.
    let groupTables: [String: [GroupStanding]]
    let groupGames: [GroupGame]
    /// All knockout matches in play order (R16 → final).
    let matches: [MatchResult]
    let champion: TeamID
    let seed: UInt64

    func qualifiers(from group: String) -> [TeamID] {
        Array((groupTables[group] ?? []).prefix(2).map(\.team))
    }

    func match(at slot: MatchSlot) -> MatchResult? {
        matches.first { $0.slotID == slot.id }
    }

    /// Teams that actually won a match in the given round.
    func advancers(from round: Round) -> Set<TeamID> {
        Set(matches.filter { $0.round == round }.map(\.winner))
    }

    /// The real match (in `round`) that the given team played, if any.
    func match(of team: TeamID, in round: Round) -> MatchResult? {
        matches.first { $0.round == round && ($0.teamA == team || $0.teamB == team) }
    }
}
