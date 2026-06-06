import SwiftUI

/// A newspaper-clipping "career record" card, rendered to a PDF for sharing.
///
/// Like `BracketShareCard`, this is a **fixed-dimension render artifact**: it
/// uses explicit `.font(.system(...))` sizes on purpose (see DESIGN-SYSTEM.md)
/// so the exported PDF looks identical on every device and ignores Dynamic Type.
struct StatsShareCard: View {
    let bestScore: Int
    let totalPlayed: Int
    let currentStreak: Int
    let longestStreak: Int
    let championsCalled: Int
    let dateString: String

    private var rows: [(label: String, value: String)] {
        [
            (String(localized: "Best score"), "\(bestScore)"),
            (String(localized: "Tournaments played"), "\(totalPlayed)"),
            (String(localized: "Daily streak"), "\(currentStreak)"),
            (String(localized: "Longest streak"), "\(longestStreak)"),
            (String(localized: "Champions called"), "\(championsCalled)"),
        ]
    }

    var body: some View {
        VStack(spacing: 16) {
            masthead
            Text(String(localized: "Career Record"))
                .font(.system(size: 30, weight: .black, design: .serif))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)

            statsTable
            disclaimer

            Text("Soccer Predictor: Bracket")
                .font(.system(size: 11, weight: .bold, design: .serif))
                .foregroundStyle(Theme.inkMuted)
        }
        .padding(24)
        .frame(width: 360)
        .background(Theme.paper)
        .overlay(Rectangle().stroke(Theme.ink, lineWidth: 2))
    }

    private var masthead: some View {
        VStack(spacing: 4) {
            Text("THE BRACKET TIMES")
                .font(.system(size: 13, weight: .bold, design: .serif))
                .tracking(3)
                .foregroundStyle(Theme.inkMuted)
            Rectangle().fill(Theme.ink).frame(height: 2)
            Text(dateString)
                .font(.system(size: 11, design: .serif))
                .foregroundStyle(Theme.inkMuted)
        }
    }

    private var statsTable: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack {
                    Text(row.label)
                        .font(.system(size: 15, weight: .regular, design: .serif))
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 12)
                    Text(row.value)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Theme.accent)
                }
                .padding(.vertical, 10)
                if index < rows.count - 1 {
                    Rectangle().fill(Theme.ink.opacity(0.1)).frame(height: 1)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 4)
        .background(Theme.paperRaised)
        .overlay(Rectangle().stroke(Theme.ink.opacity(0.15), lineWidth: 1))
    }

    private var disclaimer: some View {
        VStack(spacing: 8) {
            Rectangle().fill(Theme.ink.opacity(0.25)).frame(height: 1)
            Text(String(localized: "For entertainment only — in-game results, not real football statistics."))
                .font(.system(size: 11, weight: .semibold, design: .serif))
                .italic()
                .foregroundStyle(Theme.inkMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

enum StatsPDFRenderer {
    /// Render the card to a single-page PDF in the temp directory and return
    /// its file URL, ready to hand to a share sheet (iOS 16+ ImageRenderer).
    @MainActor
    static func pdfURL(for card: StatsShareCard) -> URL? {
        let renderer = ImageRenderer(content: card)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Bracket-Times-Record.pdf")
        var produced = false
        renderer.render { size, renderInContext in
            var mediaBox = CGRect(origin: .zero, size: size)
            guard let consumer = CGDataConsumer(url: url as CFURL),
                  let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil)
            else { return }
            context.beginPDFPage(nil)
            renderInContext(context)
            context.endPDFPage()
            context.closePDF()
            produced = true
        }
        return produced ? url : nil
    }
}
