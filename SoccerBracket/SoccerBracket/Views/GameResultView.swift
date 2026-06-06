import SwiftUI

/// Phase 4 — final score, breakdown, the pundit's champion story, fresh
/// achievements, and a shareable newspaper card.
struct GameResultView: View {
    @ObservedObject var vm: GameViewModel
    let onClose: () -> Void

    @State private var shareItems: [Any] = []
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Space.lg) {
                header
                statRow
                championCard
                editorVerdictCard
                breakdownCard
                if !vm.newlyUnlocked.isEmpty { newAchievements }
                buttons
            }
            .padding(Theme.Space.xl)
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
        .onAppear {
            vm.fetchChampionStory()
            vm.fetchEditorVerdict()
        }
    }

    private var header: some View {
        VStack(spacing: Theme.Space.xs) {
            Text("🏆").font(.system(size: 56))
            Text("Full Time!")
                .textStyle(.title)
                .foregroundStyle(Theme.ink)
            Text("\(vm.breakdown?.total ?? 0)")
                .textStyle(.scoreXL)
                .foregroundStyle(Theme.accent)
            Text("points")
                .textStyle(.callout)
                .foregroundStyle(Theme.inkMuted)
        }
    }

    private var statRow: some View {
        HStack(spacing: Theme.Space.lg) {
            stat(value: vm.breakdown?.championCorrect == true ? "✓" : "✗",
                 label: String(localized: "Champion"),
                 good: vm.breakdown?.championCorrect == true)
            stat(value: "\(vm.breakdown?.upsetsHit ?? 0)",
                 label: String(localized: "Upsets hit"),
                 good: (vm.breakdown?.upsetsHit ?? 0) > 0)
            stat(value: "\(vm.breakdown?.groupTotal ?? 0)",
                 label: String(localized: "Group pts"),
                 good: true)
        }
    }

    private func stat(value: String, label: String, good: Bool) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .textStyle(.title2)
                .foregroundStyle(good ? Theme.accent : Theme.error)
            Text(label).textStyle(.caption).foregroundStyle(Theme.inkMuted)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Champion story

    private var championCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Label("The Champion's Run", systemImage: "mic.fill")
                .textStyle(.sectionLabel)
                .foregroundStyle(Theme.accent)
            if let result = vm.result {
                Text("\(vm.bank.flag(result.champion)) \(vm.bank.name(result.champion)) win the tournament")
                    .textStyle(.subhead)
                    .foregroundStyle(Theme.ink)
            }
            if let story = vm.championStory {
                Text(story)
                    .textStyle(.callout)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                HStack(spacing: 8) {
                    ProgressView().tint(Theme.accent)
                    Text("Reviewing the tapes…")
                        .textStyle(.callout).foregroundStyle(Theme.inkMuted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.lg)
        .newsCard()
    }

    // MARK: Editor's verdict

    private var editorVerdictCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Label("Editor's verdict", systemImage: "pencil.and.outline")
                .textStyle(.sectionLabel)
                .foregroundStyle(Theme.accent)
            if let verdict = vm.editorVerdict {
                Text(verdict)
                    .textStyle(.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                HStack(spacing: Theme.Space.sm) {
                    ProgressView().tint(Theme.accent)
                    Text("Filing the report…")
                        .textStyle(.callout)
                        .foregroundStyle(Theme.inkMuted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.lg)
        .newsCard()
    }

    // MARK: Breakdown

    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Label("Round by round", systemImage: "list.number")
                .textStyle(.sectionLabel)
                .foregroundStyle(Theme.accent)
            breakdownRow(String(localized: "Groups"),
                         detail: String(localized: "qualifiers & exact spots"),
                         points: vm.breakdown?.groupTotal ?? 0)
            ForEach(Round.allCases, id: \.self) { round in
                let correct = vm.breakdown?.correctPicks(in: round) ?? 0
                let pts = vm.breakdown?.pickScores
                    .filter { $0.round == round }
                    .reduce(0) { $0 + $1.points } ?? 0
                breakdownRow(round.displayName,
                             detail: String(localized: "\(correct)/\(round.matchCount) correct"),
                             points: pts)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.lg)
        .newsCard()
    }

    private func breakdownRow(_ title: String, detail: String, points: Int) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).textStyle(.callout).foregroundStyle(Theme.ink)
                Text(detail).textStyle(.caption).foregroundStyle(Theme.inkMuted)
            }
            Spacer()
            Text("+\(points)")
                .textStyle(.number)
                .foregroundStyle(points > 0 ? Theme.accent : Theme.inkMuted)
        }
    }

    // MARK: Achievements

    private var newAchievements: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Label("Achievement unlocked", systemImage: "trophy.fill")
                .textStyle(.sectionLabel)
                .foregroundStyle(Theme.accent)
            ForEach(vm.newlyUnlocked) { a in
                HStack(spacing: Theme.Space.md) {
                    Image(systemName: a.icon).font(.system(size: Theme.Icon.lg)).foregroundStyle(Theme.accent)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(a.title).textStyle(.subhead).foregroundStyle(Theme.ink)
                        Text(a.detail).textStyle(.caption).foregroundStyle(Theme.inkMuted)
                    }
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.lg)
        .newsCard()
    }

    // MARK: Buttons

    private var buttons: some View {
        VStack(spacing: Theme.Space.sm) {
            Button(action: share) {
                Label("Share", systemImage: "square.and.arrow.up").primaryButton()
            }
            Button(action: onClose) {
                Text("Done").secondaryButton()
            }
        }
    }

    private func share() {
        guard let breakdown = vm.breakdown, let result = vm.result else { return }
        let card = BracketShareCard(
            isDaily: vm.isDaily,
            total: breakdown.total,
            championName: vm.bank.flagName(result.champion),
            championCorrect: breakdown.championCorrect,
            upsets: breakdown.upsetsHit,
            correctByRound: Round.allCases.map {
                ($0.shortName, breakdown.correctPicks(in: $0), $0.matchCount)
            })
        var items: [Any] = [vm.shareText()]
        if let image = ShareCardRenderer.image(for: card) {
            items.insert(image, at: 0)
        }
        shareItems = items
        showShare = true
    }
}
