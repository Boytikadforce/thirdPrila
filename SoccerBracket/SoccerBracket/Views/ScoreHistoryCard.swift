import SwiftUI
import Charts

/// "Score history" — a bar chart of recent runs plus a short list of the latest
/// results. Lives on the Record screen. This is an on-screen view (not a render
/// artifact), so it uses the design-system `.textStyle` roles and Dynamic Type.
struct ScoreHistoryCard: View {
    let history: [GameRecord]               // newest first

    private struct RunPoint: Identifiable {
        let id: Int                         // x-axis run number (oldest = 1)
        let total: Int
        let isDaily: Bool
    }

    /// Up to the last 15 runs, oldest → newest for left-to-right reading.
    private var points: [RunPoint] {
        Array(history.prefix(15)).reversed().enumerated().map { index, run in
            RunPoint(id: index + 1, total: run.breakdown.total, isDaily: run.isDaily)
        }
    }

    private var recent: [GameRecord] { Array(history.prefix(5)) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Text("SCORE HISTORY")
                .textStyle(.kicker)
                .foregroundStyle(Theme.inkMuted)

            if history.isEmpty {
                emptyState
            } else {
                chart
                Rectangle().fill(Theme.ink.opacity(0.08)).frame(height: 1)
                    .padding(.vertical, Theme.Space.xs)
                ForEach(Array(recent.enumerated()), id: \.offset) { index, run in
                    runRow(run)
                    if index < recent.count - 1 {
                        Rectangle().fill(Theme.ink.opacity(0.06)).frame(height: 1)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.lg)
        .newsCard()
    }

    private var chart: some View {
        Chart(points) { point in
            BarMark(
                x: .value(String(localized: "Run"), point.id),
                y: .value(String(localized: "Points"), point.total)
            )
            .foregroundStyle(Theme.accent.gradient)
            .cornerRadius(2)
        }
        .chartXAxis(.hidden)
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine().foregroundStyle(Theme.ink.opacity(0.08))
                AxisValueLabel().foregroundStyle(Theme.inkMuted)
            }
        }
        .frame(height: 130)
        .accessibilityLabel(Text("Bar chart of points in your last \(points.count) runs"))
    }

    private func runRow(_ run: GameRecord) -> some View {
        HStack(spacing: Theme.Space.sm) {
            VStack(alignment: .leading, spacing: 1) {
                Text(Self.dateFormatter.string(from: run.completedAt))
                    .textStyle(.caption)
                    .foregroundStyle(Theme.ink)
                Text(run.isDaily ? String(localized: "Daily Challenge") : String(localized: "Free Play"))
                    .textStyle(.caption2)
                    .foregroundStyle(Theme.inkMuted)
            }
            Spacer(minLength: Theme.Space.sm)
            if run.breakdown.championCorrect {
                Image(systemName: "crown.fill")
                    .font(.system(size: Theme.Icon.sm))
                    .foregroundStyle(Theme.accent)
                    .accessibilityLabel(Text("Champion called"))
            }
            Text("\(run.breakdown.total)")
                .textStyle(.scoreS)
                .foregroundStyle(Theme.accent)
        }
        .padding(.vertical, 4)
    }

    private var emptyState: some View {
        HStack(spacing: Theme.Space.sm) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: Theme.Icon.lg))
                .foregroundStyle(Theme.inkMuted.opacity(0.6))
            Text("No runs yet. Play a tournament to start your history.")
                .textStyle(.callout)
                .foregroundStyle(Theme.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Space.sm)
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()
}
