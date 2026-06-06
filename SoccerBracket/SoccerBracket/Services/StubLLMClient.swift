import Foundation

/// Offline fallback — no network, no key. Lines are picked deterministically
/// from the match id, so the same match always gets the same commentary.
struct StubLLMClient: LLMClient {

    func punditLine(facts: PunditFacts, persona: PunditPersona = .classic) async throws -> String {
        let pool: [String]
        if let pens = facts.pens {
            pool = [
                "Penalties, heartbreak, history — \(facts.winner) hold their nerve \(pens.0)-\(pens.1).",
                "You can't script a shootout. \(facts.winner) walk through fire and out the other side.",
                "Twelve yards, a lifetime of pressure — and \(facts.winner) deliver.",
            ]
        } else if facts.wasUpset {
            pool = [
                "The giant is down! \(facts.winner) tear up the script in the \(facts.roundName).",
                "Nobody saw that coming — \(facts.winner) just turned this bracket upside down.",
                "That's why we love this game: \(facts.winner) shock the world.",
            ]
        } else if abs(facts.scoreA - facts.scoreB) >= 3 {
            pool = [
                "A statement. \(facts.winner) didn't just win, they sent a warning.",
                "Ruthless from \(facts.winner) — that scoreline will echo around the tournament.",
                "Total control. \(facts.winner) made a knockout tie look like a training match.",
            ]
        } else {
            pool = [
                "Tight, tense, decided by moments — \(facts.winner) edge it.",
                "\(facts.winner) find a way. That's what tournament teams do.",
                "Fine margins at full time, and \(facts.winner) are the ones still standing.",
            ]
        }
        return "🎙️ " + pool[stableIndex(facts.matchID, pool.count)]
    }

    func championPath(champion: String, route: [String], playerCalledIt: Bool, persona: PunditPersona = .classic) async throws -> String {
        let opener = "🎙️ \(champion) lift the trophy at the end of a run that had everything."
        let middle = route.count >= 2
            ? "From \(route.first!) to \(route.last!), they answered every question."
            : "They answered every question asked of them."
        let closer = playerCalledIt
            ? "And you called it from day one — take a bow."
            : "Few saw it coming. That's tournament football."
        return [opener, middle, closer].joined(separator: " ")
    }

    func bracketPreview(facts: BracketFacts, persona: PunditPersona = .classic) async throws -> String {
        let pool = [
            "🗞️ The Bracket Times sees \(facts.champion) lifting the trophy in your call — bold, and we like bold.",
            "🗞️ Your front page reads \(facts.champion) for glory. The neutrals will be watching.",
            "🗞️ A daring slip, this one: \(facts.champion) crowned before a ball is kicked.",
        ]
        var line = pool[stableIndex(facts.champion + "preview", pool.count)]
        if let dark = facts.darkHorse {
            line += " \(dark) is your wildcard to go deep."
        }
        if facts.tripleTokens > 0 || facts.doubleTokens > 0 {
            line += " You've gone all-in with \(facts.doubleTokens)×2 and \(facts.tripleTokens)×3 — playing with fire."
        }
        return line
    }

    func editorVerdict(facts: VerdictFacts, persona: PunditPersona = .classic) async throws -> String {
        let grade: String
        switch facts.total {
        case 200...: grade = "A masterclass."
        case 120..<200: grade = "A sharp read of the tournament."
        case 60..<120: grade = "A solid, if uneven, campaign."
        default: grade = "One to forget — but they all count."
        }
        let champ = facts.championCalled
            ? "Calling \(facts.actualChampion) as champion was the headline act."
            : "The champion (\(facts.actualChampion)) slipped through your fingers."
        let upsets = facts.upsetsHit > 0
            ? "You sniffed out \(facts.upsetsHit) upset(s) others missed."
            : "The shocks of the tournament passed you by."
        return "🗞️ \(grade) \(champ) \(upsets) \(facts.correctKnockoutPicks)/\(facts.totalKnockoutPicks) knockout calls landed — \(facts.total) points in the books."
    }

    /// Deterministic pick: same match id → same line, with no RNG state shared.
    private func stableIndex(_ key: String, _ count: Int) -> Int {
        var rng = SeededRNG(seed: UInt64(abs(key.hashValue == Int.min ? 0 : key.hashValue)))
        return Int(rng.next() % UInt64(max(count, 1)))
    }
}
