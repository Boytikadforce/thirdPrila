import SwiftUI

/// The app's main navigation: three tabs framed like a newspaper's sections.
struct RootTabView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { HomeView() }
                .tabItem { Label("Today", systemImage: "newspaper.fill") }
                .tag(0)

            NavigationStack { StatsView() }
                .tabItem { Label("Record", systemImage: "rosette") }
                .tag(1)

            NavigationStack { SettingsView() }
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(2)
        }
        .tint(Theme.accent)
    }
}
