import Foundation

/// A football-themed achievement. Unlock state lives in `BracketStore`.
struct Achievement: Identifiable, Hashable {
    let id: String
    let titleKey: String
    let detailKey: String
    let icon: String   // SF Symbol

    var title: String { NSLocalizedString(titleKey, comment: "achievement title") }
    var detail: String { NSLocalizedString(detailKey, comment: "achievement detail") }
}

/// The full catalogue. IDs are stable and persisted; do not rename.
enum AchievementCatalogue {
    static let all: [Achievement] = [
        Achievement(id: "first_bracket", titleKey: "Kick Off",
                    detailKey: "Complete your first bracket", icon: "flag.checkered"),
        Achievement(id: "perfect_group", titleKey: "Group Master",
                    detailKey: "Call a whole group in the exact order", icon: "tablecells.badge.ellipsis"),
        Achievement(id: "crystal_ball", titleKey: "Crystal Ball",
                    detailKey: "Predict the champion", icon: "trophy.fill"),
        Achievement(id: "upset_king", titleKey: "Upset King",
                    detailKey: "Nail 3 upsets in one tournament", icon: "bolt.fill"),
        Achievement(id: "all_in", titleKey: "All In",
                    detailKey: "Land a correct ×3 confidence pick", icon: "dice.fill"),
        Achievement(id: "hot_streak", titleKey: "Hot Streak",
                    detailKey: "Play the Daily 5 days in a row", icon: "flame.fill"),
        Achievement(id: "century", titleKey: "Century",
                    detailKey: "Score 100+ points in one tournament", icon: "100.circle.fill"),
        Achievement(id: "heartbreaker", titleKey: "Heartbreaker",
                    detailKey: "Watch your champion crash out in the Round of 16", icon: "heart.slash.fill"),
        Achievement(id: "perfect_bracket", titleKey: "Perfect Bracket",
                    detailKey: "Every knockout pick correct — football clairvoyance", icon: "crown.fill"),
    ]

    static func byID(_ id: String) -> Achievement? {
        all.first { $0.id == id }
    }
}
