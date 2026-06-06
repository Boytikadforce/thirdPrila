import SwiftUI

/// "Front page" — the Daily Challenge, Free Play, and the streak row.
struct HomeView: View {
    @ObservedObject private var store = BracketStore.shared

    @State private var showDaily = false
    @State private var showFree = false
    @State private var showReview = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Space.lg) {
                masthead
                dailyCard
                freePlayCard
                streakRow
            }
            .padding(.vertical, Theme.Space.lg)
        }
        .background(Theme.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showDaily) {
            GameView(isDaily: true) { showDaily = false }
        }
        .fullScreenCover(isPresented: $showFree) {
            GameView(isDaily: false) { showFree = false }
        }
        .fullScreenCover(isPresented: $showReview) {
            if let record = store.todayRecord {
                GameView(record: record) { showReview = false }
            }
        }
    }

    private var masthead: some View {
        VStack(spacing: Theme.Space.xs) {
            Text("THE BRACKET TIMES")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .tracking(2)
                .foregroundStyle(Theme.inkMuted)
            Rectangle().fill(Theme.ink).frame(height: 2)
                .padding(.horizontal, Theme.Space.xl)
            Text("Soccer\nPredictor")
                .font(Theme.masthead(40))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.ink)
            Text(TeamBank.todayDateString())
                .font(Theme.body(15))
                .foregroundStyle(Theme.inkMuted)
        }
        .padding(.top, Theme.Space.md)
    }

    private var dailyCard: some View {
        VStack(spacing: Theme.Space.md) {
            HStack {
                Text("Daily Challenge")
                    .font(Theme.headline(20))
                    .foregroundStyle(Theme.ink)
                Spacer()
                if let record = store.todayRecord {
                    Label("\(record.breakdown.total) pts", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.accent)
                }
            }
            HStack(spacing: Theme.Space.sm) {
                Image(systemName: "calendar").foregroundStyle(Theme.inkMuted)
                Text("Same tournament for everyone today. One shot — compare scores.")
                    .font(Theme.body(14))
                    .foregroundStyle(Theme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }

            if store.dailyPlayedToday {
                Button { showReview = true } label: {
                    Text("Review today's run").secondaryButton()
                }
                Text("New tournament at midnight UTC.")
                    .font(Theme.body(12))
                    .foregroundStyle(Theme.inkMuted)
            } else {
                Button { showDaily = true } label: {
                    Text("Play").primaryButton()
                }
            }
        }
        .padding(Theme.Space.lg)
        .newsCard()
        .padding(.horizontal, Theme.Space.md)
    }

    private var freePlayCard: some View {
        VStack(spacing: Theme.Space.md) {
            HStack {
                Text("Free Play")
                    .font(Theme.headline(20))
                    .foregroundStyle(Theme.ink)
                Spacer()
                if let last = store.lastFreeRecord {
                    Text("Last: \(last.breakdown.total) pts")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.inkMuted)
                }
            }
            HStack(spacing: Theme.Space.sm) {
                Image(systemName: "dice").foregroundStyle(Theme.inkMuted)
                Text("A fresh random tournament. Practice your reads, chase your best.")
                    .font(Theme.body(14))
                    .foregroundStyle(Theme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            Button { showFree = true } label: {
                Text("New tournament").secondaryButton()
            }
        }
        .padding(Theme.Space.lg)
        .newsCard()
        .padding(.horizontal, Theme.Space.md)
    }

    private var streakRow: some View {
        HStack(spacing: Theme.Space.md) {
            miniStat(value: "\(store.currentStreak)", label: String(localized: "Day streak"), icon: "flame.fill")
            miniStat(value: "\(store.bestScore)", label: String(localized: "Best score"), icon: "rosette")
        }
        .padding(.horizontal, Theme.Space.md)
    }

    private func miniStat(value: String, label: String, icon: String) -> some View {
        HStack(spacing: Theme.Space.sm) {
            Image(systemName: icon).foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(Theme.headline(20)).foregroundStyle(Theme.ink)
                Text(label).font(Theme.body(12)).foregroundStyle(Theme.inkMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.md)
        .background(Theme.paperRaised)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.chip))
    }
}
