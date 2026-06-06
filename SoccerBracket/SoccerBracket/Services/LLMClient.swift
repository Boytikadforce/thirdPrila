import Foundation

enum LLMError: Error {
    case network
    case invalidResponse
    case rateLimited
    case notConfigured
}

/// The voice the AI pundit writes in. Chosen by the player in Settings and
/// injected as a style instruction into every prompt.
enum PunditPersona: String, CaseIterable, Identifiable {
    case classic, optimist, cynic, dramatic, statistician, legend

    var id: String { rawValue }

    /// Localised label for the Settings picker.
    var displayName: String {
        switch self {
        case .classic:      return String(localized: "Classic")
        case .optimist:     return String(localized: "Optimist")
        case .cynic:        return String(localized: "Cynic")
        case .dramatic:     return String(localized: "Drama")
        case .statistician: return String(localized: "Statistician")
        case .legend:       return String(localized: "Legend")
        }
    }

    var icon: String {
        switch self {
        case .classic:      return "mic.fill"
        case .optimist:     return "sun.max.fill"
        case .cynic:        return "cloud.rain.fill"
        case .dramatic:     return "theatermasks.fill"
        case .statistician: return "function"
        case .legend:       return "star.circle.fill"
        }
    }

    /// One-line style instruction appended to system prompts.
    var styleInstruction: String {
        switch self {
        case .classic:
            return "Voice: a witty, balanced TV pundit."
        case .optimist:
            return "Voice: relentlessly upbeat — always find the silver lining and the romance in it."
        case .cynic:
            return "Voice: dry, sarcastic and world-weary — unimpressed but funny."
        case .dramatic:
            return "Voice: wildly theatrical and over-the-top, like a soap-opera narrator."
        case .statistician:
            return "Voice: a stats nerd — frame everything through numbers, form and probabilities."
        case .legend:
            return "Voice: a grizzled old-school football legend reminiscing about the good old days."
        }
    }
}

/// The player's frozen bracket, summarised for a "front page" preview.
struct BracketFacts {
    let champion: String            // display name, e.g. "🇧🇷 Brazil"
    let finalists: [String]         // up to two
    let darkHorse: String?          // lowest-rated team picked into the semis
    let doubleTokens: Int
    let tripleTokens: Int
}

/// The player's finished run, summarised for an "editor's verdict" column.
struct VerdictFacts {
    let total: Int
    let championCalled: Bool
    let actualChampion: String      // display name
    let upsetsHit: Int
    let correctKnockoutPicks: Int
    let totalKnockoutPicks: Int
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
    func punditLine(facts: PunditFacts, persona: PunditPersona) async throws -> String
    /// Short dramatic recap of the champion's route through the bracket.
    func championPath(champion: String, route: [String], playerCalledIt: Bool, persona: PunditPersona) async throws -> String
    /// "Front page" preview column reacting to the player's locked-in bracket.
    func bracketPreview(facts: BracketFacts, persona: PunditPersona) async throws -> String
    /// Post-game "editor's verdict" — a graded recap of the player's reads.
    func editorVerdict(facts: VerdictFacts, persona: PunditPersona) async throws -> String
}
