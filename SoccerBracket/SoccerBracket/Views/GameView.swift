import SwiftUI

/// Container for one tournament run: picks → bracket → reveal → result.
struct GameView: View {
    @StateObject private var vm: GameViewModel
    let onClose: () -> Void

    @State private var confirmAbandon = false

    init(isDaily: Bool, onClose: @escaping () -> Void) {
        _vm = StateObject(wrappedValue: GameViewModel(isDaily: isDaily))
        self.onClose = onClose
    }

    init(record: GameRecord, onClose: @escaping () -> Void) {
        _vm = StateObject(wrappedValue: GameViewModel(record: record))
        self.onClose = onClose
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.paper.ignoresSafeArea()
                switch vm.phase {
                case .groups:
                    GroupPicksView(vm: vm)
                case .bracket:
                    BracketPicksView(vm: vm)
                case .reveal:
                    RevealView(vm: vm)
                case .result:
                    GameResultView(vm: vm, onClose: onClose)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 0) {
                        Text(vm.isDaily ? "DAILY CHALLENGE" : "FREE PLAY")
                            .font(.system(size: 12, weight: .black, design: .serif))
                            .tracking(2)
                            .foregroundStyle(Theme.ink)
                        Text(phaseTitle)
                            .font(Theme.body(11))
                            .foregroundStyle(Theme.inkMuted)
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if vm.phase == .groups || vm.phase == .bracket {
                            confirmAbandon = true
                        } else {
                            onClose()
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Theme.ink)
                    }
                }
            }
            .confirmationDialog(String(localized: "Leave without locking in? Your picks won't be saved."),
                                isPresented: $confirmAbandon, titleVisibility: .visible) {
                Button(String(localized: "Leave"), role: .destructive) { onClose() }
                Button(String(localized: "Keep picking"), role: .cancel) {}
            }
        }
    }

    private var phaseTitle: String {
        switch vm.phase {
        case .groups: return String(localized: "Pick two from each group")
        case .bracket: return String(localized: "Fill the bracket")
        case .reveal: return String(localized: "The tournament plays out…")
        case .result: return String(localized: "Full time")
        }
    }
}
