import Foundation

/// All scoring constants in one place — balance without touching logic.
enum ScoringRules {
    /// Team correctly predicted to leave its group (any of the two spots).
    static let groupQualify = 5
    /// Extra for nailing the exact position (winner vs runner-up).
    static let groupExactPosition = 2
    /// Rating gap at which a winning pick counts as an upset.
    static let upsetGap = 100
    /// Upset bonus: +50% of the pick's (already multiplied) points.
    static func upsetBonus(on points: Int) -> Int { points / 2 }
    /// Confidence tokens available per tournament.
    static let doubleTokens = 3
    static let tripleTokens = 1
}

/// Points credited to one knockout pick.
struct PickScore: Codable, Hashable {
    let slotID: String          // player's slot (same topology as real bracket)
    let round: Round
    let team: TeamID
    let correct: Bool
    let multiplier: Int
    let upset: Bool             // team won its real match as the rating underdog
    let points: Int
    /// Real match where the points were earned (for reveal pacing).
    let creditedMatchID: String?
}

/// Full comparison of a prediction against the simulated truth.
struct ScoreBreakdown: Codable {
    var groupPoints: [String: Int] = [:]        // group letter → pts
    var pickScores: [PickScore] = []
    var championCorrect = false
    var total = 0

    var upsetsHit: Int { pickScores.filter { $0.correct && $0.upset }.count }

    func points(forRealMatch id: String) -> Int {
        pickScores.filter { $0.creditedMatchID == id }.reduce(0) { $0 + $1.points }
    }

    func correctPicks(in round: Round) -> Int {
        pickScores.filter { $0.round == round && $0.correct }.count
    }

    var groupTotal: Int { groupPoints.values.reduce(0, +) }

    /// A perfect group: both qualifiers in the exact right order.
    static func isPerfectGroup(points: Int) -> Bool {
        points == 2 * (ScoringRules.groupQualify + ScoringRules.groupExactPosition)
    }
}

/// Pure comparison function — no RNG, no network, no AI.
enum ScoreCalculator {

    /// Score a frozen prediction against the simulated tournament.
    /// Knockout picks use "advances past round R" semantics: the pick is
    /// correct if that team actually won its real match in that round, even
    /// when the player's bracket diverged from the real pairings.
    static func score(prediction: Prediction,
                      result: TournamentResult,
                      bank: TeamBank = .shared) -> ScoreBreakdown {
        var breakdown = ScoreBreakdown()

        // MARK: Groups
        for group in bank.groups {
            let real = result.qualifiers(from: group)        // [winner, runnerUp]
            let picked = prediction.groupPicks[group] ?? []
            var pts = 0
            for (position, team) in picked.enumerated() where real.contains(team) {
                pts += ScoringRules.groupQualify
                if position < real.count && real[position] == team {
                    pts += ScoringRules.groupExactPosition
                }
            }
            breakdown.groupPoints[group] = pts
        }

        // MARK: Knockout picks
        for round in Round.allCases {
            for slot in MatchSlot.all(in: round) {
                guard let team = prediction.bracketPicks[slot.id] else { continue }
                let multiplier = prediction.multiplier(for: slot)
                let realMatch = result.match(of: team, in: round)
                let correct = realMatch?.winner == team

                var upset = false
                var points = 0
                if correct, let match = realMatch {
                    let winnerRating = bank.team(team)?.rating ?? 0
                    let loserRating = bank.team(match.loser)?.rating ?? 0
                    upset = winnerRating + ScoringRules.upsetGap <= loserRating
                    points = round.basePoints * multiplier
                    if upset { points += ScoringRules.upsetBonus(on: points) }
                }

                breakdown.pickScores.append(PickScore(
                    slotID: slot.id, round: round, team: team,
                    correct: correct, multiplier: multiplier, upset: upset,
                    points: points, creditedMatchID: realMatch?.slotID))
            }
        }

        breakdown.championCorrect = prediction.champion == result.champion
        breakdown.total = breakdown.groupTotal
            + breakdown.pickScores.reduce(0) { $0 + $1.points }
        return breakdown
    }
}
