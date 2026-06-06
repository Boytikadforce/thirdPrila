import SwiftUI

/// A 1...5 team-strength hint drawn as rising signal bars. A decision aid on
/// the pick screens — the simulation itself always uses the raw ELO ratings.
struct StrengthPips: View {
    let strength: Int                       // 1...5
    var filled: Color = Theme.accent
    var empty: Color = Theme.ink.opacity(0.18)

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<5, id: \.self) { i in
                Capsule()
                    .fill(i < strength ? filled : empty)
                    .frame(width: 3.5, height: 5 + CGFloat(i) * 2.5)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Strength \(strength) of 5"))
    }
}
