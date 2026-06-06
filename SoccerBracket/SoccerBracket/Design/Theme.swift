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

    // MARK: Icon sizing — one ramp for SF Symbols, so glyphs share a rhythm.

    enum Icon {
        /// Inline affordances (chevrons, close, small checks).
        static let sm: CGFloat = 13
        /// Standard list-row / toolbar icon.
        static let md: CGFloat = 18
        /// Feature icon (achievements, callouts).
        static let lg: CGFloat = 22
    }

    // MARK: Typography — a fixed editorial scale.
    //
    // Two voices: a system **serif** carries all editorial text (the newsprint
    // feel, zero font assets) and a system **rounded** carries every number,
    // score and tag (crisp, tabular, sporty). Every role has a base size and a
    // text style it scales against, so the whole app honours Dynamic Type.
    // Apply with `.textStyle(_:)`; never reach for `.font(.system(...))` in a
    // view. Use `.fontWeight(_:)` after a role when a single call site needs a
    // conditional weight (e.g. picked vs. unpicked).

    enum TypeRole {
        // Editorial serif — headlines & running text
        case masthead       // 40 · front-page nameplate
        case title          // 34 · screen title ("Full Time!")
        case title2         // 26 · secondary display
        case headline       // 20 · card titles
        case subhead        // 17 · emphasised line
        case body           // 16 · running text
        case callout        // 15 · secondary running text
        case caption        // 13 · supporting copy
        case caption2       // 11 · fine print

        // Editorial serif — tracked labels (small caps feel)
        case overline       // 12 · "THE BRACKET TIMES" nameplate kicker
        case kicker         // 12 · section labels ("GROUP A", "KNOCKOUT")
        case sectionLabel   // 13 · accented inline headers ("The Champion's Run")

        // Rounded — numbers, scores, tags
        case scoreXL        // 56 · hero score
        case scoreL         // 26 · live ticker
        case scoreM         // 22 · match score
        case scoreS         // 18 · record value
        case number         // 16 · points delta ("+12")
        case numberS        // 14 · inline points / coin
        case labelNum       // 13 · rounded status labels ("3/8 set", "Last: 40 pts")
        case pointsTag      // 12 · muted points note ("8 pts per pick")
        case badge          // 12 · pill badges ("1st", "×2")
        case badgeMicro     // 10 · micro pills ("UPSET", "CALLED IT")
        case mono           // 12 · monospaced ratings / tables
        case cell           // 26 · grid letter tiles (splash)

        var spec: TypeSpec {
            switch self {
            case .masthead:     return TypeSpec(40,      .black,    .serif,      .largeTitle)
            case .title:        return TypeSpec(34,      .black,    .serif,      .largeTitle)
            case .title2:       return TypeSpec(26,      .black,    .serif,      .title)
            case .headline:     return TypeSpec(20,      .bold,     .serif,      .title2)
            case .subhead:      return TypeSpec(17,      .bold,     .serif,      .title3)
            case .body:         return TypeSpec(16,      .regular,  .serif,      .callout)
            case .callout:      return TypeSpec(15,      .regular,  .serif,      .subheadline)
            case .caption:      return TypeSpec(13,      .regular,  .serif,      .footnote)
            case .caption2:     return TypeSpec(11,      .regular,  .serif,      .caption2)

            case .overline:     return TypeSpec(12,      .bold,     .serif,      .caption2, tracking: 2.0)
            case .kicker:       return TypeSpec(12,      .black,    .serif,      .caption2, tracking: 1.5)
            case .sectionLabel: return TypeSpec(13,      .bold,     .serif,      .footnote)

            case .scoreXL:      return TypeSpec(56,      .black,    .rounded,    .largeTitle, monoDigit: true)
            case .scoreL:       return TypeSpec(26,      .black,    .rounded,    .title,      monoDigit: true)
            case .scoreM:       return TypeSpec(22,      .black,    .rounded,    .title2,     monoDigit: true)
            case .scoreS:       return TypeSpec(18,      .black,    .rounded,    .title3,     monoDigit: true)
            case .number:       return TypeSpec(16,      .black,    .rounded,    .headline,   monoDigit: true)
            case .numberS:      return TypeSpec(14,      .black,    .rounded,    .subheadline)
            case .labelNum:     return TypeSpec(13,      .bold,     .rounded,    .footnote)
            case .pointsTag:    return TypeSpec(12,      .semibold, .rounded,    .caption2)
            case .badge:        return TypeSpec(12,      .black,    .rounded,    .caption2)
            case .badgeMicro:   return TypeSpec(10,      .black,    .rounded,    .caption2)
            case .mono:         return TypeSpec(12,      .semibold, .monospaced, .caption2, monoDigit: true)
            case .cell:         return TypeSpec(26,      .heavy,    .rounded,    .title)
            }
        }
    }

    struct TypeSpec {
        let size: CGFloat
        let weight: Font.Weight
        let design: Font.Design
        let relativeTo: Font.TextStyle
        let tracking: CGFloat
        let monoDigit: Bool

        init(_ size: CGFloat, _ weight: Font.Weight, _ design: Font.Design,
             _ relativeTo: Font.TextStyle, tracking: CGFloat = 0, monoDigit: Bool = false) {
            self.size = size
            self.weight = weight
            self.design = design
            self.relativeTo = relativeTo
            self.tracking = tracking
            self.monoDigit = monoDigit
        }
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

// MARK: - Typography modifier

/// Applies a `Theme.TypeRole`. The size is wrapped in `@ScaledMetric` so it
/// tracks the user's Dynamic Type setting relative to the role's text style.
private struct TypeRoleModifier: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let spec: Theme.TypeSpec

    init(_ spec: Theme.TypeSpec) {
        self.spec = spec
        _size = ScaledMetric(wrappedValue: spec.size, relativeTo: spec.relativeTo)
    }

    func body(content: Content) -> some View {
        var font = Font.system(size: size, weight: spec.weight, design: spec.design)
        if spec.monoDigit { font = font.monospacedDigit() }
        return content
            .font(font)
            .tracking(spec.tracking)
    }
}

extension View {
    /// The single entry point for text styling. Prefer this over `.font(...)`.
    /// Override a single weight with a trailing `.fontWeight(_:)` when needed.
    func textStyle(_ role: Theme.TypeRole) -> some View {
        modifier(TypeRoleModifier(role.spec))
    }
}
