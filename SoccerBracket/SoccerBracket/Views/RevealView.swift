import SwiftUI

/// Phase 3 — the tournament plays out: group tables flip over first, then the
/// knockout matches land one by one with scores, shootouts and pundit drama.
struct RevealView: View {
    @ObservedObject var vm: GameViewModel

    var body: some View {
        VStack(spacing: 0) {
            scoreTicker
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: Theme.Space.md) {
                        frontPageCard
                        if vm.revealedGroups > 0 {
                            groupsSection
                        }
                        knockoutSection
                        Color.clear.frame(height: 8).id("bottom")
                    }
                    .padding(Theme.Space.md)
                }
                .onChange(of: vm.revealedMatches) { _ in
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
                .onChange(of: vm.revealedGroups) { _ in
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
            }
            skipButton
        }
    }

    // MARK: Ticker

    private var scoreTicker: some View {
        HStack {
            Label(String(localized: "Your points"), systemImage: "sportscourt")
                .textStyle(.sectionLabel)
                .foregroundStyle(Theme.inkMuted)
            Spacer()
            Text("\(vm.runningScore)")
                .textStyle(.scoreL)
                .foregroundStyle(Theme.accent)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: vm.runningScore)
        }
        .padding(.horizontal, Theme.Space.md)
        .padding(.vertical, Theme.Space.sm)
        .background(Theme.paperRaised)
        .overlay(Rectangle().fill(Theme.ink.opacity(0.15)).frame(height: 1), alignment: .bottom)
    }

    // MARK: Front page

    private var frontPageCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Label(String(localized: "THE FRONT PAGE"), systemImage: "newspaper.fill")
                .textStyle(.sectionLabel)
                .foregroundStyle(Theme.accent)
            if let preview = vm.bracketPreview {
                Text(preview)
                    .textStyle(.callout)
                    .italic()
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                HStack(spacing: Theme.Space.sm) {
                    ProgressView().tint(Theme.accent).scaleEffect(0.8)
                    Text("Reading your bracket…")
                        .textStyle(.caption)
                        .foregroundStyle(Theme.inkMuted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Space.md)
        .newsCard()
    }

    // MARK: Groups

    private var groupsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            sectionHeader(String(localized: "GROUP STAGE"))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                      spacing: Theme.Space.sm) {
                ForEach(0..<vm.revealedGroups, id: \.self) { i in
                    groupCard(vm.bank.groups[i])
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: vm.revealedGroups)
        }
    }

    private func groupCard(_ group: String) -> some View {
        let standings = vm.result?.groupTables[group] ?? []
        let picks = vm.picks(for: group)
        let points = vm.breakdown?.groupPoints[group] ?? 0

        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(String(localized: "GROUP \(group)"))
                    .textStyle(.kicker)
                    .foregroundStyle(Theme.accent)
                Spacer()
                Text("+\(points)")
                    .textStyle(.badge)
                    .foregroundStyle(points > 0 ? Theme.accent : Theme.inkMuted)
            }
            ForEach(Array(standings.enumerated()), id: \.element.id) { index, standing in
                HStack(spacing: 4) {
                    Text(vm.bank.flag(standing.team)).font(.system(size: 13))
                    Text(standing.team)
                        .textStyle(.mono)
                        .fontWeight(index < 2 ? .bold : .regular)
                        .foregroundStyle(index < 2 ? Theme.ink : Theme.inkMuted)
                    Spacer()
                    Text("\(standing.points)")
                        .textStyle(.mono)
                        .foregroundStyle(Theme.inkMuted)
                    pickMark(team: standing.team, index: index, picks: picks)
                }
            }
        }
        .padding(Theme.Space.sm)
        .newsCard()
    }

    @ViewBuilder
    private func pickMark(team: TeamID, index: Int, picks: [TeamID]) -> some View {
        if index < 2 {
            // Qualified: did the player call it?
            Image(systemName: picks.contains(team) ? "checkmark.circle.fill" : "xmark.circle")
                .font(.system(size: Theme.Icon.sm, weight: .bold))
                .foregroundStyle(picks.contains(team) ? Theme.accent : Theme.error.opacity(0.7))
        } else if picks.contains(team) {
            // Player picked them but they crashed out.
            Image(systemName: "xmark.circle")
                .font(.system(size: Theme.Icon.sm, weight: .bold))
                .foregroundStyle(Theme.error.opacity(0.7))
        }
    }

    // MARK: Knockout

    private var knockoutSection: some View {
        let matches = Array((vm.result?.matches ?? []).prefix(vm.revealedMatches))
        return VStack(alignment: .leading, spacing: Theme.Space.sm) {
            if !matches.isEmpty {
                sectionHeader(String(localized: "KNOCKOUT"))
            }
            ForEach(matches) { match in
                matchCard(match)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: vm.revealedMatches)
    }

    private func matchCard(_ match: MatchResult) -> some View {
        let gained = vm.breakdown?.points(forRealMatch: match.slotID) ?? 0
        let upset = vm.isUpset(match)

        return VStack(alignment: .leading, spacing: Theme.Space.sm) {
            HStack {
                Text(match.round.displayName.uppercased())
                    .textStyle(.kicker)
                    .foregroundStyle(Theme.inkMuted)
                if upset {
                    Text("UPSET")
                        .textStyle(.badgeMicro)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Theme.error)
                        .clipShape(Capsule())
                }
                Spacer()
                if gained > 0 {
                    Text("+\(gained)")
                        .textStyle(.numberS)
                        .foregroundStyle(Theme.accent)
                }
            }

            HStack(spacing: Theme.Space.sm) {
                teamLine(match.teamA, score: match.scoreA, isWinner: match.winner == match.teamA)
                Text("–")
                    .textStyle(.scoreS)
                    .foregroundStyle(Theme.inkMuted)
                teamLine(match.teamB, score: match.scoreB, isWinner: match.winner == match.teamB, trailing: true)
            }

            if match.wentToPens, let pa = match.pensA, let pb = match.pensB {
                Label(String(localized: "Penalties: \(pa)–\(pb), \(vm.bank.name(match.winner)) advance"),
                      systemImage: "soccerball")
                    .textStyle(.caption)
                    .foregroundStyle(Theme.ink)
            }

            punditRow(match)
        }
        .padding(Theme.Space.md)
        .newsCard()
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(match.round == .final ? Theme.highlightCell : .clear, lineWidth: 2)
        )
    }

    private func teamLine(_ team: TeamID, score: Int, isWinner: Bool, trailing: Bool = false) -> some View {
        HStack(spacing: 6) {
            if trailing {
                Text("\(score)").textStyle(.scoreM)
                    .foregroundStyle(isWinner ? Theme.accent : Theme.inkMuted)
            }
            VStack(alignment: trailing ? .trailing : .leading, spacing: 0) {
                Text(vm.bank.flag(team)).font(.system(size: 20))
                Text(vm.bank.name(team))
                    .textStyle(.caption)
                    .fontWeight(isWinner ? .bold : .regular)
                    .foregroundStyle(isWinner ? Theme.ink : Theme.inkMuted)
                    .lineLimit(1)
            }
            if !trailing {
                Spacer(minLength: 0)
                Text("\(score)").textStyle(.scoreM)
                    .foregroundStyle(isWinner ? Theme.accent : Theme.inkMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: trailing ? .trailing : .leading)
    }

    @ViewBuilder
    private func punditRow(_ match: MatchResult) -> some View {
        if vm.loadingPundit.contains(match.slotID) {
            HStack(spacing: 6) {
                ProgressView().tint(Theme.accent).scaleEffect(0.8)
                Text("The pundit grabs the mic…")
                    .textStyle(.caption).foregroundStyle(Theme.inkMuted)
            }
        } else if let line = vm.punditLines[match.slotID] {
            Text(line)
                .textStyle(.callout)
                .italic()
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Bits

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .textStyle(.kicker)
            .foregroundStyle(Theme.accent)
    }

    private var skipButton: some View {
        Button {
            vm.skipReveal()
        } label: {
            Text("Skip to full time").secondaryButton()
        }
        .padding(.horizontal, Theme.Space.md)
        .padding(.bottom, Theme.Space.sm)
    }
}
