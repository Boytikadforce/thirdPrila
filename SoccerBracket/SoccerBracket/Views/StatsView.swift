import SwiftUI

/// "Record" page — career numbers and the achievement cabinet.
struct StatsView: View {
    @ObservedObject private var store = BracketStore.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.lg) {
                numbersCard
                achievementsCard
            }
            .padding(Theme.Space.md)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationTitle(Text("Record"))
        .navigationBarTitleDisplayMode(.large)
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
                .font(.system(size: 18))
                .foregroundStyle(Theme.accent)
                .frame(width: 28)
            Text(title).font(Theme.body(16)).foregroundStyle(Theme.ink)
            Spacer()
            Text(value)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .padding(Theme.Space.md)
    }

    private var achievementsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Text("TROPHY CABINET")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .tracking(1.5)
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
        HStack(spacing: Theme.Space.md) {
            Image(systemName: unlocked ? a.icon : "lock.fill")
                .font(.system(size: 18))
                .foregroundStyle(unlocked ? Theme.accent : Theme.inkMuted.opacity(0.5))
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(a.title)
                    .font(Theme.body(16))
                    .foregroundStyle(unlocked ? Theme.ink : Theme.inkMuted)
                Text(a.detail)
                    .font(Theme.body(12))
                    .foregroundStyle(Theme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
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
}
