import Foundation

/// A finished tournament run — prediction, truth, and the comparison.
/// Stored as JSON so the daily result can be reviewed after the lock.
struct GameRecord: Codable {
    let dayKey: Int?            // daysSinceEpoch for Daily; nil for Free Play
    let seed: UInt64
    let prediction: Prediction
    let result: TournamentResult
    let breakdown: ScoreBreakdown
    let completedAt: Date

    var isDaily: Bool { dayKey != nil }
}
