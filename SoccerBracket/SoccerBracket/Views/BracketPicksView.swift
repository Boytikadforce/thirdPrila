import SwiftUI

/// Phase 2 — pick a winner in every knockout slot, round by round, and spend
/// confidence tokens (×2/×3) on the picks you believe in most.
struct BracketPicksView: View {
    @ObservedObject var vm: GameViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Space.lg) {
                tokenHeader
                ForEach(Round.allCases, id: \.self) { round in
                    roundSection(round)
                }
                lockInButton
            }
            .padding(Theme.Space.md)
        }
    }

    // MARK: Confidence tokens

    private var tokenHeader: some View {
        VStack(spacing: Theme.Space.xs) {
            Text("Confidence tokens")
                .textStyle(.kicker)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Space.md) {
                tokenChip("×2", left: ScoringRules.doubleTokens - vm.doublesUsed)
                tokenChip("×3", left: ScoringRules.tripleTokens - vm.triplesUsed)
            }
            Text("Tap the coin on a pick to boost it. Bold and right = big points.")
                .textStyle(.caption)
                .foregroundStyle(Theme.inkMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Space.md)
        .newsCard()
    }

    private func tokenChip(_ label: String, left: Int) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .textStyle(.numberS)
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(label == "×3" ? Theme.error : Theme.accent)
                .clipShape(Capsule())
            Text(String(localized: "\(left) left"))
                .textStyle(.caption)
                .foregroundStyle(Theme.inkMuted)
        }
    }

    // MARK: Rounds

    private func roundSection(_ round: Round) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            HStack {
                Text(round.displayName.uppercased())
                    .textStyle(.kicker)
                    .foregroundStyle(Theme.accent)
                Spacer()
                Text(String(localized: "\(round.basePoints) pts per pick"))
                    .textStyle(.pointsTag)
                    .foregroundStyle(Theme.inkMuted)
            }
            ForEach(MatchSlot.all(in: round), id: \.id) { slot in
                MatchPickCell(vm: vm, slot: slot)
            }
        }
    }

    private var lockInButton: some View {
        VStack(spacing: Theme.Space.xs) {
            Button {
                vm.lockIn()
            } label: {
                Label(String(localized: "Lock in & play the tournament"),
                      systemImage: "lock.fill")
                    .primaryButton()
            }
            .disabled(!vm.allBracketPicked)
            .opacity(vm.allBracketPicked ? 1 : 0.45)

            if !vm.allBracketPicked {
                Text("Pick a winner in every slot to lock in.")
                    .textStyle(.caption)
                    .foregroundStyle(Theme.inkMuted)
            } else {
                Text("Picks freeze at kick-off. No edits after this.")
                    .textStyle(.caption)
                    .foregroundStyle(Theme.inkMuted)
            }
        }
        .padding(.top, Theme.Space.sm)
    }
}

/// One knockout pairing: two tappable teams plus the confidence coin.
struct MatchPickCell: View {
    @ObservedObject var vm: GameViewModel
    let slot: MatchSlot

    var body: some View {
        let (top, bottom) = vm.contestants(of: slot)
        let pick = vm.prediction.bracketPicks[slot.id]
        let favorite = self.favorite(top, bottom)

        HStack(spacing: Theme.Space.sm) {
            VStack(spacing: 4) {
                teamButton(top, picked: pick != nil && pick == top, isFavorite: top != nil && top == favorite)
                teamButton(bottom, picked: pick != nil && pick == bottom, isFavorite: bottom != nil && bottom == favorite)
            }
            confidenceCoin(enabled: pick != nil)
        }
        .padding(Theme.Space.sm)
        .newsCard()
    }

    /// The higher-rated contestant — a "favourite" decision hint.
    private func favorite(_ top: TeamID?, _ bottom: TeamID?) -> TeamID? {
        switch (top, bottom) {
        case let (t?, b?): return vm.bank.rating(t) >= vm.bank.rating(b) ? t : b
        case let (t?, nil): return t
        case let (nil, b?): return b
        default: return nil
        }
    }

    @ViewBuilder
    private func teamButton(_ team: TeamID?, picked: Bool, isFavorite: Bool) -> some View {
        if let team {
            Button {
                vm.pick(team: team, in: slot)
            } label: {
                HStack(spacing: Theme.Space.sm) {
                    Text(vm.bank.flag(team)).font(.system(size: 20))
                    Text(vm.bank.name(team))
                        .textStyle(.callout)
                        .fontWeight(picked ? .bold : .regular)
                        .foregroundStyle(picked ? .white : Theme.ink)
                        .lineLimit(1)
                    if isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(picked ? Color.white.opacity(0.85) : Theme.highlightCell)
                            .accessibilityLabel(Text("Favourite"))
                    }
                    Spacer()
                    if picked {
                        Image(systemName: "checkmark")
                            .font(.system(size: Theme.Icon.sm, weight: .black))
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, Theme.Space.sm)
                .padding(.vertical, 8)
                .background(picked ? Theme.accent : Theme.paper)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.chip))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.chip)
                        .stroke(Theme.ink.opacity(picked ? 0 : 0.2), lineWidth: 1)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            HStack {
                Text("—").foregroundStyle(Theme.inkMuted)
                Spacer()
            }
            .padding(.horizontal, Theme.Space.sm)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Theme.paper.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.chip))
        }
    }

    private func confidenceCoin(enabled: Bool) -> some View {
        let multiplier = vm.prediction.multiplier(for: slot)
        return Button {
            vm.cycleConfidence(for: slot)
        } label: {
            Text(multiplier == 1 ? "×1" : "×\(multiplier)")
                .textStyle(.numberS)
                .foregroundStyle(multiplier == 1 ? Theme.inkMuted : .white)
                .frame(width: 40, height: 40)
                .background(coinColor(multiplier))
                .clipShape(Circle())
                .overlay(
                    Circle().stroke(Theme.ink.opacity(multiplier == 1 ? 0.25 : 0), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }

    private func coinColor(_ multiplier: Int) -> Color {
        switch multiplier {
        case 2: return Theme.accent
        case 3: return Theme.error
        default: return Theme.paper
        }
    }
}
