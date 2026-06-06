import SwiftUI

/// Preferences: reminders, feedback, motion, data, and an about footer.
struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @ObservedObject private var store = BracketStore.shared

    @State private var confirmReset = false
    @State private var showShareApp = false

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.lg) {
                section(title: String(localized: "Reminders")) {
                    toggleRow(String(localized: "Daily reminder"),
                              subtitle: String(localized: "A nudge at 9:00 when a new tournament is ready"),
                              icon: "bell.badge.fill",
                              isOn: Binding(
                                get: { settings.dailyReminder },
                                set: { on in
                                    settings.dailyReminder = on
                                    if on { NotificationManager.enableReminder() }
                                    else { NotificationManager.disableReminder() }
                                }))
                }

                section(title: String(localized: "Feedback")) {
                    toggleRow(String(localized: "Sound"), subtitle: nil, icon: "speaker.wave.2.fill", isOn: $settings.soundEnabled)
                    divider
                    toggleRow(String(localized: "Haptics"), subtitle: nil, icon: "iphone.radiowaves.left.and.right", isOn: $settings.hapticsEnabled)
                    divider
                    toggleRow(String(localized: "Reduce motion"),
                              subtitle: String(localized: "Shorter loading and faster reveal"),
                              icon: "wand.and.stars",
                              isOn: $settings.reduceMotion)
                }

                section(title: String(localized: "Commentator")) {
                    personaRow
                }

                section(title: String(localized: "Data")) {
                    Button {
                        showShareApp = true
                    } label: {
                        actionRow(String(localized: "Share the app"), icon: "square.and.arrow.up", tint: Theme.accent)
                    }
                    .buttonStyle(.plain)
                    divider
                    Button(role: .destructive) {
                        confirmReset = true
                    } label: {
                        actionRow(String(localized: "Reset progress"), icon: "trash", tint: Theme.error)
                    }
                    .buttonStyle(.plain)
                }

                aboutFooter
            }
            .padding(Theme.Space.md)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationTitle(Text("Settings"))
        .navigationBarTitleDisplayMode(.large)
        .confirmationDialog(String(localized: "Reset all progress, streaks and achievements? This cannot be undone."),
                            isPresented: $confirmReset, titleVisibility: .visible) {
            Button(String(localized: "Reset progress"), role: .destructive) { store.resetAll() }
            Button(String(localized: "Cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $showShareApp) {
            ShareSheet(items: [String(localized: "Soccer Predictor: Bracket — fill the tournament bracket, score your football reads. Try it!")])
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Text(title.uppercased())
                .textStyle(.overline)
                .foregroundStyle(Theme.inkMuted)
            VStack(spacing: 0) { content() }
                .newsCard()
        }
    }

    private var divider: some View {
        Rectangle().fill(Theme.ink.opacity(0.08)).frame(height: 1)
            .padding(.leading, 52)
    }

    private func toggleRow(_ title: String, subtitle: String?, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: Theme.Space.md) {
            Image(systemName: icon)
                .font(.system(size: Theme.Icon.md))
                .foregroundStyle(Theme.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).textStyle(.body).foregroundStyle(Theme.ink)
                if let subtitle {
                    Text(subtitle).textStyle(.caption).foregroundStyle(Theme.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer()
            Toggle("", isOn: isOn).labelsHidden().tint(Theme.accent)
        }
        .padding(Theme.Space.md)
    }

    private var personaRow: some View {
        HStack(spacing: Theme.Space.md) {
            Image(systemName: settings.punditPersona.icon)
                .font(.system(size: Theme.Icon.md))
                .foregroundStyle(Theme.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text("Pundit voice").textStyle(.body).foregroundStyle(Theme.ink)
                Text("The AI commentator's personality")
                    .textStyle(.caption).foregroundStyle(Theme.inkMuted)
            }
            Spacer()
            Menu {
                Picker(selection: $settings.punditPersona) {
                    ForEach(PunditPersona.allCases) { persona in
                        Label(persona.displayName, systemImage: persona.icon).tag(persona)
                    }
                } label: { EmptyView() }
            } label: {
                HStack(spacing: 4) {
                    Text(settings.punditPersona.displayName)
                        .textStyle(.labelNum)
                        .foregroundStyle(Theme.accent)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.inkMuted)
                }
            }
        }
        .padding(Theme.Space.md)
    }

    private func actionRow(_ title: String, icon: String, tint: Color) -> some View {
        HStack(spacing: Theme.Space.md) {
            Image(systemName: icon)
                .font(.system(size: Theme.Icon.md))
                .foregroundStyle(tint)
                .frame(width: 28)
            Text(title).textStyle(.body).foregroundStyle(tint)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: Theme.Icon.sm, weight: .bold))
                .foregroundStyle(Theme.inkMuted.opacity(0.6))
        }
        .padding(Theme.Space.md)
        .contentShape(Rectangle())
    }

    private var aboutFooter: some View {
        VStack(spacing: Theme.Space.xs) {
            Text("THE BRACKET TIMES")
                .textStyle(.overline)
                .foregroundStyle(Theme.inkMuted)
            Text("Soccer Predictor: Bracket")
                .textStyle(.subhead)
                .foregroundStyle(Theme.ink)
            Text("Version \(appVersion)")
                .textStyle(.caption)
                .foregroundStyle(Theme.inkMuted)
            Text("Outcomes are decided by a deterministic engine on your device; the AI pundit only adds commentary. An independent game — not affiliated with any federation, league or club.")
                .textStyle(.caption)
                .foregroundStyle(Theme.inkMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Space.lg)
    }
}
