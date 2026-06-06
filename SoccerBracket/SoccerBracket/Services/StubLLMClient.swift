import Foundation

/// Offline fallback — no network, no key. Lines are picked deterministically
/// from the match id, so the same match always gets the same commentary.
struct StubLLMClient: LLMClient {

    func punditLine(facts: PunditFacts) async throws -> String {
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

    func championPath(champion: String, route: [String], playerCalledIt: Bool) async throws -> String {
        let opener = "🎙️ \(champion) lift the trophy at the end of a run that had everything."
        let middle = route.count >= 2
            ? "From \(route.first!) to \(route.last!), they answered every question."
            : "They answered every question asked of them."
        let closer = playerCalledIt
            ? "And you called it from day one — take a bow."
            : "Few saw it coming. That's tournament football."
        return [opener, middle, closer].joined(separator: " ")
    }

    /// Deterministic pick: same match id → same line, with no RNG state shared.
    private func stableIndex(_ key: String, _ count: Int) -> Int {
        var rng = SeededRNG(seed: UInt64(abs(key.hashValue == Int.min ? 0 : key.hashValue)))
        return Int(rng.next() % UInt64(max(count, 1)))
    }
}
