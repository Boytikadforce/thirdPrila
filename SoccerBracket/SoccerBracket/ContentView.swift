import SwiftUI

/// Root view: the tab bar with the animated splash overlaid until loading finishes.
struct ContentView: View {
    @State private var showSplash = true

    private var reduceMotion: Bool { AppSettings.shared.reduceMotion }

    var body: some View {
        ZStack {
            RootTabView()

            if showSplash {
                SplashView(reduceMotion: reduceMotion)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            let nanos: UInt64 = reduceMotion ? 800_000_000 : 2_200_000_000
            try? await Task.sleep(nanoseconds: nanos)
            withAnimation(.easeInOut(duration: 0.5)) {
                showSplash = false
            }
        }
    }
}

#Preview {
    ContentView()
}
