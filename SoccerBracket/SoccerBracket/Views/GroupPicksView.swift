import SwiftUI

/// Phase 1 — pick the two qualifiers (in order) from each of the 8 groups.
struct GroupPicksView: View {
    @ObservedObject var vm: GameViewModel

    private var pickedGroups: Int {
        vm.bank.groups.filter { vm.picks(for: $0).count == 2 }.count
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Space.md) {
                header
                ForEach(vm.bank.groups, id: \.self) { group in
                    groupCard(group)
                }
                continueButton
            }
            .padding(Theme.Space.md)
        }
    }

    private var header: some View {
        VStack(spacing: Theme.Space.xs) {
            Text("Who gets out of the groups?")
                .font(Theme.headline(20))
                .foregroundStyle(Theme.ink)
            Text("Tap teams in order: first tap = group winner, second = runner-up. Order shapes the bracket.")
                .font(Theme.body(13))
                .foregroundStyle(Theme.inkMuted)
                .multilineTextAlignment(.center)
            Text("\(pickedGroups)/\(vm.bank.groups.count) groups set")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(pickedGroups == vm.bank.groups.count ? Theme.accent : Theme.inkMuted)
        }
        .padding(.top, Theme.Space.sm)
    }

    private func groupCard(_ group: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(String(localized: "GROUP \(group)"))
                    .font(.system(size: 13, weight: .black, design: .serif))
                    .tracking(2)
                    .foregroundStyle(Theme.accent)
                Spacer()
                if vm.picks(for: group).count == 2 {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.horizontal, Theme.Space.md)
            .padding(.vertical, Theme.Space.sm)

            ForEach(vm.bank.teams(in: group)) { team in
                teamRow(team, group: group)
            }
        }
        .newsCard()
    }

    private func teamRow(_ team: Team, group: String) -> some View {
        let position = vm.picks(for: group).firstIndex(of: team.id)
        return Button {
            vm.toggleGroupPick(team: team.id, group: group)
        } label: {
            HStack(spacing: Theme.Space.md) {
                Text(team.flag).font(.system(size: 24))
                Text(team.name)
                    .font(Theme.body(16))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(team.rating)")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Theme.inkMuted)
                positionBadge(position)
            }
            .padding(.horizontal, Theme.Space.md)
            .padding(.vertical, 10)
            .background(position != nil ? Theme.highlight.opacity(0.45) : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func positionBadge(_ position: Int?) -> some View {
        if let position {
            Text(position == 0 ? "1st" : "2nd")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(position == 0 ? Theme.accent : Theme.accentBright)
                .clipShape(Capsule())
        } else {
            Circle()
                .stroke(Theme.ink.opacity(0.25), lineWidth: 1.5)
                .frame(width: 20, height: 20)
        }
    }

    private var continueButton: some View {
        Button {
            withAnimation { vm.phase = .bracket }
        } label: {
            Text("Build the bracket").primaryButton()
        }
        .disabled(!vm.allGroupsPicked)
        .opacity(vm.allGroupsPicked ? 1 : 0.45)
        .padding(.top, Theme.Space.sm)
    }
}
