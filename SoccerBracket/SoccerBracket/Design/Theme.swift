import SwiftUI

/// Design system "The Bracket Times" — a warm newsprint look that deliberately
/// contrasts the two dark-neon sibling apps. Ink-on-paper crossword, classic
/// serif headlines, one bold pitch-green accent. Single source of truth for
/// colors, radii, spacing, and fonts.
enum Theme {

    // MARK: Colors

    /// Warm newsprint paper.
    static let paper = Color(hex: 0xF3EAD6)
    /// Slightly deeper paper for raised cards.
    static let paperRaised = Color(hex: 0xEBE0C8)
    /// Press ink — near-black, used for grid lines, filled letters, text.
    static let ink = Color(hex: 0x1A1712)
    /// Black crossword squares.
    static let blackSquare = Color(hex: 0x231F18)
    /// Pitch-green accent — the masthead colour.
    static let accent = Color(hex: 0x1B6B3A)
    /// Brighter green for active selections.
    static let accentBright = Color(hex: 0x2E9E57)
    /// Highlight wash behind the active word.
    static let highlight = Color(hex: 0xF6D77A)
    /// Highlight wash behind the single active cell.
    static let highlightCell = Color(hex: 0xF2B84B)
    /// Correct / success.
    static let success = Color(hex: 0x1B6B3A)
    /// Incorrect / error.
    static let error = Color(hex: 0xB23A2E)
    /// Muted secondary ink.
    static let inkMuted = Color(hex: 0x6E6453)

    // MARK: Corner radii

    enum Radius {
        static let cell: CGFloat = 3
        static let card: CGFloat = 14
        static let button: CGFloat = 12
        static let chip: CGFloat = 8
    }

    // MARK: Spacing (8px base)

    enum Space {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: Fonts — system serif gives the newspaper feel with zero assets.

    static func masthead(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black, design: .serif)
    }

    static func headline(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }

    static func body(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }

    /// Monospaced cell letters keep the grid crisp and aligned.
    static func cellLetter(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }
}

extension Color {
    /// Hex initializer, e.g. `Color(hex: 0x1B6B3A)`.
    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}

// MARK: - Shared button & card styles

extension View {
    func primaryButton() -> some View {
        self
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.accent)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button))
    }

    func secondaryButton() -> some View {
        self
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.paperRaised)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .stroke(Theme.ink.opacity(0.25), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button))
    }

    /// Standard newsprint card chrome.
    func newsCard() -> some View {
        self
            .background(Theme.paperRaised)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(Theme.ink.opacity(0.12), lineWidth: 1)
            )
    }
}
