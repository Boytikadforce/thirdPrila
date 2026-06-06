import Foundation

enum LLMError: Error {
    case network
    case invalidResponse
    case rateLimited
    case notConfigured
}

/// Everything the pundit is allowed to know about a match — a FINAL result.
/// The model receives these as immutable facts and can never change them.
struct PunditFacts {
    let matchID: String
    let roundName: String
    let teamA: String        // display name, e.g. "🇧🇷 Brazil"
    let teamB: String
    let scoreA: Int
    let scoreB: Int
    let pens: (Int, Int)?    // penalty shootout, if any
    let winner: String
    let wasUpset: Bool
    let playerPickedWinner: Bool

    var scoreLine: String {
        var s = "\(teamA) \(scoreA)-\(scoreB) \(teamB)"
        if let pens { s += " (\(pens.0)-\(pens.1) on penalties)" }
        return s
    }
}

/// The AI is flavour only — it narrates matches and the champion's path.
/// Outcomes, scores and points always come from the deterministic engine.
protocol LLMClient {
    /// One- or two-sentence TV-pundit reaction to a final result.
    func punditLine(facts: PunditFacts) async throws -> String
    /// Short dramatic recap of the champion's route through the bracket.
    func championPath(champion: String, route: [String], playerCalledIt: Bool) async throws -> String
}
