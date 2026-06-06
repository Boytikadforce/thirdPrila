import SwiftUI
import UIKit

/// A newspaper-clipping result card, rendered to an image for sharing.
struct BracketShareCard: View {
    let isDaily: Bool
    let total: Int
    let championName: String
    let championCorrect: Bool
    let upsets: Int
    /// (round short name, correct, of how many)
    let correctByRound: [(String, Int, Int)]

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                Text("THE BRACKET TIMES")
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(3)
                    .foregroundStyle(Theme.inkMuted)
                Rectangle().fill(Theme.ink).frame(height: 2)
                Text(isDaily
                     ? String(localized: "Daily Challenge · \(TeamBank.todayDateString())")
                     : String(localized: "Free Play"))
                    .font(.system(size: 11, design: .serif))
                    .foregroundStyle(Theme.inkMuted)
            }

            Text("\(total) PTS")
                .font(.system(size: 44, weight: .black, design: .serif))
                .foregroundStyle(Theme.ink)

            HStack(spacing: 6) {
                Text(championCorrect ? "🔮" : "🏆")
                Text(championName)
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundStyle(Theme.ink)
                if championCorrect {
                    Text("CALLED IT")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Theme.accent)
                        .clipShape(Capsule())
                }
            }

            HStack(spacing: 10) {
                ForEach(correctByRound, id: \.0) { round, correct, total in
                    VStack(spacing: 1) {
                        Text(round)
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .foregroundStyle(Theme.inkMuted)
                        Text("\(correct)/\(total)")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(correct == total ? Theme.accent : Theme.ink)
                    }
                }
                if upsets > 0 {
                    VStack(spacing: 1) {
                        Text("UPSETS")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .foregroundStyle(Theme.inkMuted)
                        Text("⚡️\(upsets)")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(Theme.error)
                    }
                }
            }

            Text("Soccer Predictor: Bracket · tournament picks & predictions")
                .font(.system(size: 11, design: .serif))
                .foregroundStyle(Theme.inkMuted)
        }
        .padding(24)
        .frame(width: 340)
        .background(Theme.paper)
        .overlay(Rectangle().stroke(Theme.ink, lineWidth: 2))
    }
}

enum ShareCardRenderer {
    /// Render the card to a UIImage at 3x for crisp sharing (iOS 16+ ImageRenderer).
    @MainActor
    static func image(for card: BracketShareCard) -> UIImage? {
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        return renderer.uiImage
    }
}
