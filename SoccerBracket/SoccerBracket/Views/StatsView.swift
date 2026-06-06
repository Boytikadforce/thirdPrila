import SwiftUI

/// "Record" page — career numbers and the achievement cabinet.
struct StatsView: View {
    @ObservedObject private var store = BracketStore.shared

    @State private var shareItems: [Any] = []
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.lg) {
                numbersCard
                ScoreHistoryCard(history: store.history)
                shareButton
                achievementsCard
            }
            .padding(Theme.Space.md)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationTitle(Text("Record"))
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
    }

    private var shareButton: some View {
        Button(action: shareRecord) {
            Label(String(localized: "Share my record"), systemImage: "square.and.arrow.up")
                .primaryButton()
        }
    }

    private func shareRecord() {
        let card = StatsShareCard(
            bestScore: store.bestScore,
            totalPlayed: store.totalPlayed,
            currentStreak: store.currentStreak,
            longestStreak: store.longestStreak,
            championsCalled: store.championsCalled,
            dateString: TeamBank.todayDateString()
        )
        guard let url = StatsPDFRenderer.pdfURL(for: card) else { return }
        shareItems = [url]
        showShare = true
    }

    private var numbersCard: some View {
        VStack(spacing: 0) {
            statRow(icon: "rosette", title: String(localized: "Best score"),
                    value: "\(store.bestScore)")
            divider
            statRow(icon: "sportscourt", title: String(localized: "Tournaments played"),
                    value: "\(store.totalPlayed)")
            divider
            statRow(icon: "flame.fill", title: String(localized: "Daily streak"),
                    value: "\(store.currentStreak)")
            divider
            statRow(icon: "crown.fill", title: String(localized: "Longest streak"),
                    value: "\(store.longestStreak)")
            divider
            statRow(icon: "trophy.fill", title: String(localized: "Champions called"),
                    value: "\(store.championsCalled)")
        }
        .newsCard()
    }

    private var divider: some View {
        Rectangle().fill(Theme.ink.opacity(0.08)).frame(height: 1)
            .padding(.leading, 52)
    }

    private func statRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: Theme.Space.md) {
            Image(systemName: icon)
                .font(.system(size: Theme.Icon.md))
                .foregroundStyle(Theme.accent)
                .frame(width: 28)
            Text(title).textStyle(.body).foregroundStyle(Theme.ink)
            Spacer()
            Text(value)
                .textStyle(.scoreS)
                .foregroundStyle(Theme.ink)
        }
        .padding(Theme.Space.md)
    }

    private var achievementsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Text("TROPHY CABINET")
                .textStyle(.overline)
                .foregroundStyle(Theme.inkMuted)
            VStack(spacing: 0) {
                ForEach(Array(AchievementCatalogue.all.enumerated()), id: \.element.id) { index, a in
                    achievementRow(a, unlocked: store.isUnlocked(a.id))
                    if index < AchievementCatalogue.all.count - 1 { divider }
                }
            }
            .newsCard()
        }
    }

    private func achievementRow(_ a: Achievement, unlocked: Bool) -> some View {
        let progress = unlocked ? nil : store.progress(for: a.id)
        return HStack(spacing: Theme.Space.md) {
            Image(systemName: unlocked ? a.icon : "lock.fill")
                .font(.system(size: Theme.Icon.md))
                .foregroundStyle(unlocked ? Theme.accent : Theme.inkMuted.opacity(0.5))
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 3) {
                Text(a.title)
                    .textStyle(.body)
                    .foregroundStyle(unlocked ? Theme.ink : Theme.inkMuted)
                Text(a.detail)
                    .textStyle(.caption)
                    .foregroundStyle(Theme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                if let progress, progress.target > 0 {
                    achievementProgress(progress)
                }
            }
            Spacer()
            if unlocked {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Theme.accent)
            }
        }
        .padding(Theme.Space.md)
        .opacity(unlocked ? 1 : 0.75)
    }

    @ViewBuilder
    private func achievementProgress(_ progress: (current: Int, target: Int)) -> some View {
        let fraction = min(1, Double(progress.current) / Double(progress.target))
        HStack(spacing: Theme.Space.sm) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.ink.opacity(0.1))
                    Capsule().fill(Theme.accent)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 5)
            Text("\(progress.current)/\(progress.target)")
                .textStyle(.labelNum)
                .foregroundStyle(Theme.inkMuted)
        }
        .padding(.top, 2)
    }
}
