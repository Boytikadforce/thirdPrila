import SwiftUI

/// Animated loading screen: bracket slots fill in spelling "BRACKET"-style
/// picks, a ball bounces over the masthead, and a progress rule sweeps across.
struct SplashView: View {
    var reduceMotion: Bool = false
    private let letters: [Character] = Array("PICKS")
    @State private var filled = 0
    @State private var ballBounce = false
    @State private var ruleProgress: CGFloat = 0
    @State private var titleIn = false

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            VStack(spacing: Theme.Space.lg) {
                Spacer()

                Text("THE BRACKET TIMES")
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(3)
                    .foregroundStyle(Theme.inkMuted)
                    .opacity(titleIn ? 1 : 0)

                // Bouncing ball above the tiles.
                Text("⚽️")
                    .font(.system(size: 40))
                    .offset(y: ballBounce ? -10 : 6)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: ballBounce)

                // Bracket tiles filling in.
                HStack(spacing: 6) {
                    ForEach(letters.indices, id: \.self) { i in
                        splashCell(letters[i], revealed: i < filled)
                    }
                }

                Text("Soccer Predictor")
                    .font(Theme.masthead(26))
                    .foregroundStyle(Theme.ink)
                    .opacity(titleIn ? 1 : 0)
                    .offset(y: titleIn ? 0 : 8)

                Spacer()

                // Progress rule.
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.ink.opacity(0.12))
                        Capsule().fill(Theme.accent)
                            .frame(width: geo.size.width * ruleProgress)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal, Theme.Space.xxl)
                .padding(.bottom, Theme.Space.xl)
            }
        }
        .onAppear(perform: runAnimation)
    }

    private func splashCell(_ ch: Character, revealed: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.Radius.cell)
                .fill(revealed ? Theme.highlight : Theme.paperRaised)
            RoundedRectangle(cornerRadius: Theme.Radius.cell)
                .stroke(Theme.ink.opacity(0.85), lineWidth: 1.5)
            Text(String(ch))
                .font(Theme.cellLetter(26))
                .foregroundStyle(Theme.ink)
                .opacity(revealed ? 1 : 0)
                .scaleEffect(revealed ? 1 : 0.4)
        }
        .frame(width: 52, height: 52)
        .rotation3DEffect(.degrees(revealed ? 0 : 90), axis: (x: 1, y: 0, z: 0))
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: revealed)
    }

    private func runAnimation() {
        if reduceMotion {
            titleIn = true
            filled = letters.count
            withAnimation(.easeInOut(duration: 0.6)) { ruleProgress = 1 }
            return
        }
        withAnimation(.easeOut(duration: 0.5)) { titleIn = true }
        ballBounce = true
        withAnimation(.easeInOut(duration: 1.9)) { ruleProgress = 1 }

        for i in 1...letters.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25 + Double(i) * 0.22) {
                filled = i
            }
        }
    }
}
