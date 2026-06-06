import Foundation

/// Deterministic tournament engine. One seed → one tournament, always.
/// The AI never touches anything in this file.
enum TournamentSimulator {

    /// Logistic (ELO-style) win expectancy for team A given a rating gap.
    /// 400-point scale, slightly flattened so underdogs stay alive (~25% for
    /// a -200 gap) — tuned so favourites win often enough to reward knowledge
    /// but upsets keep brackets interesting.
    static func winExpectancy(ratingA: Int, ratingB: Int) -> Double {
        1.0 / (1.0 + pow(10, Double(ratingB - ratingA) / 450.0))
    }

    /// Expected goals for a side given its win expectancy.
    private static func lambda(for expectancy: Double) -> Double {
        // 0.55...2.45 goals: strong sides score more, nobody is shut out by design.
        0.55 + 1.9 * expectancy
    }

    /// Simulate one match's regulation goals.
    private static func goals(_ a: Team, _ b: Team, rng: inout SeededRNG) -> (Int, Int) {
        let exp = winExpectancy(ratingA: a.rating, ratingB: b.rating)
        let ga = rng.poisson(lambda: lambda(for: exp))
        let gb = rng.poisson(lambda: lambda(for: 1 - exp))
        return (ga, gb)
    }

    /// Best-of-5 shootout with sudden death. Always returns a winner.
    private static func shootout(rng: inout SeededRNG) -> (Int, Int, aWins: Bool) {
        var a = 0, b = 0
        for round in 1...5 {
            if rng.chance(0.76) { a += 1 }
            if rng.chance(0.76) { b += 1 }
            // Early finish if mathematically decided.
            let remaining = 5 - round
            if a > b + remaining || b > a + remaining { break }
        }
        var iterations = 0
        while a == b && iterations < 20 {
            if rng.chance(0.74) { a += 1 }
            if rng.chance(0.74) { b += 1 }
            iterations += 1
        }
        if a == b { // pathological tie — settle by coin flip, still deterministic
            if rng.chance(0.5) { a += 1 } else { b += 1 }
        }
        return (a, b, a > b)
    }

    /// Run the whole tournament for a seed.
    static func simulate(seed: UInt64, bank: TeamBank = .shared) -> TournamentResult {
        var rng = SeededRNG(seed: seed)
        var groupTables: [String: [GroupStanding]] = [:]
        var groupGames: [GroupGame] = []

        // MARK: Group stage — single round robin, 3 points per win.
        for group in bank.groups {
            let teams = bank.teams(in: group)
            guard teams.count == 4 else { continue }
            var points = [TeamID: Int](), gf = [TeamID: Int](), ga = [TeamID: Int]()
            teams.forEach { points[$0.id] = 0; gf[$0.id] = 0; ga[$0.id] = 0 }

            let fixtures = [(0, 1), (2, 3), (0, 2), (1, 3), (0, 3), (1, 2)]
            for (i, j) in fixtures {
                let (sa, sb) = goals(teams[i], teams[j], rng: &rng)
                groupGames.append(GroupGame(group: group,
                                            teamA: teams[i].id, teamB: teams[j].id,
                                            scoreA: sa, scoreB: sb))
                gf[teams[i].id]! += sa; ga[teams[i].id]! += sb
                gf[teams[j].id]! += sb; ga[teams[j].id]! += sa
                if sa > sb { points[teams[i].id]! += 3 }
                else if sb > sa { points[teams[j].id]! += 3 }
                else { points[teams[i].id]! += 1; points[teams[j].id]! += 1 }
            }

            let standings = teams.map {
                GroupStanding(team: $0.id, points: points[$0.id]!,
                              goalsFor: gf[$0.id]!, goalsAgainst: ga[$0.id]!)
            }.sorted { lhs, rhs in
                if lhs.points != rhs.points { return lhs.points > rhs.points }
                if lhs.goalDiff != rhs.goalDiff { return lhs.goalDiff > rhs.goalDiff }
                if lhs.goalsFor != rhs.goalsFor { return lhs.goalsFor > rhs.goalsFor }
                let lr = bank.team(lhs.team)?.rating ?? 0
                let rr = bank.team(rhs.team)?.rating ?? 0
                if lr != rr { return lr > rr }
                return lhs.team < rhs.team
            }
            groupTables[group] = standings
        }

        // MARK: Knockout — fixed slot topology from group qualifiers.
        var slotTeams: [String: (TeamID, TeamID)] = [:]
        for (i, pairing) in MatchSlot.r16Pairings.enumerated() {
            let winner = groupTables[pairing.0]![0].team
            let runnerUp = groupTables[pairing.1]![1].team
            slotTeams[MatchSlot(round: .r16, index: i).id] = (winner, runnerUp)
        }

        var matches: [MatchResult] = []
        for round in Round.allCases {
            for slot in MatchSlot.all(in: round) {
                guard let (idA, idB) = slotTeams[slot.id],
                      let a = bank.team(idA), let b = bank.team(idB) else { continue }
                let (sa, sb) = goals(a, b, rng: &rng)
                var pensA: Int?, pensB: Int?
                let winner: TeamID
                if sa == sb {
                    // Knockout draws stay drawn in regulation; pens decide.
                    let (pa, pb, aWins) = shootout(rng: &rng)
                    pensA = pa; pensB = pb
                    winner = aWins ? a.id : b.id
                } else {
                    winner = sa > sb ? a.id : b.id
                }
                let match = MatchResult(slotID: slot.id, round: round,
                                        teamA: a.id, teamB: b.id,
                                        scoreA: sa, scoreB: sb,
                                        pensA: pensA, pensB: pensB,
                                        winner: winner)
                matches.append(match)

                if let next = slot.nextSlot {
                    let isTop = slot.index % 2 == 0
                    var pair = slotTeams[next.id] ?? ("", "")
                    if isTop { pair.0 = winner } else { pair.1 = winner }
                    slotTeams[next.id] = pair
                }
            }
        }

        let champion = matches.last!.winner
        return TournamentResult(groupTables: groupTables,
                                groupGames: groupGames,
                                matches: matches,
                                champion: champion,
                                seed: seed)
    }
}
