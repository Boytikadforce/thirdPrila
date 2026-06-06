# The Bracket Times — Design System

The single source of truth for visual style. Everything here is implemented in
[`Theme.swift`](./Theme.swift); this document explains *why* and *how to apply* it.

## Concept

A warm **newsprint** look — ink on paper, classic serif headlines, one bold
pitch-green accent. It deliberately contrasts the dark-neon sibling apps. Two
type voices carry the whole UI:

- **Serif** (`.serif`) for all editorial text — the newspaper feel, zero font assets.
- **Rounded** (`.rounded`) for every number, score and tag — crisp, tabular, sporty.

## Tokens

### Color

Semantic only — **never** put a raw hex in a view. (All 12 views already comply.)

| Token | Hex | Use |
|-------|-----|-----|
| `paper` | `#F3EAD6` | Page background |
| `paperRaised` | `#EBE0C8` | Cards, chips, raised surfaces |
| `ink` | `#1A1712` | Primary text, rules, grid lines |
| `inkMuted` | `#6E6453` | Secondary text, captions |
| `accent` | `#1B6B3A` | Primary action, highlights, correct |
| `accentBright` | `#2E9E57` | Active selection |
| `highlight` / `highlightCell` | `#F6D77A` / `#F2B84B` | Active-word / active-cell washes |
| `success` | `#1B6B3A` | Positive state |
| `error` | `#B23A2E` | Errors, destructive, ×3 tokens |

### Spacing — 8pt base (`Theme.Space`)

`xs 4 · sm 8 · md 16 · lg 24 · xl 32 · xxl 48`

### Radius (`Theme.Radius`)

`cell 3 · chip 8 · button 12 · card 14`

### Icon sizes (`Theme.Icon`)

SF Symbols only (no emoji as icons). One ramp: `sm 13 · md 18 · lg 22`.
Apply as `.font(.system(size: Theme.Icon.md))`. Country-flag glyphs are *content*,
not icons, and keep their own sizing.

## Typography — the scale

Apply with **`.textStyle(_:)`** — never `.font(.system(...))` in a view. Each role
has a fixed base size and scales with **Dynamic Type** (via `@ScaledMetric`
relative to a system text style), so the whole app honours accessibility text
sizing. For a conditional weight, chain `.fontWeight(_:)` after the role:

```swift
Text(team.name)
    .textStyle(.callout)
    .fontWeight(picked ? .bold : .regular)
```

### Editorial (serif)

| Role | Base | Weight | Use |
|------|-----:|--------|-----|
| `masthead` | 40 | black | Front-page nameplate |
| `title` | 34 | black | Screen title ("Full Time!") |
| `title2` | 26 | black | Secondary display |
| `headline` | 20 | bold | Card titles |
| `subhead` | 17 | bold | Emphasised line, list-item title |
| `body` | 16 | regular | Running text |
| `callout` | 15 | regular | Secondary running text |
| `caption` | 13 | regular | Supporting copy |
| `caption2` | 11 | regular | Fine print |
| `overline` | 12 | bold | Nameplate kicker (tracked 2.0) |
| `kicker` | 12 | black | Section labels — "GROUP A", "KNOCKOUT" (tracked 1.5) |
| `sectionLabel` | 13 | bold | Accented inline header — "The Champion's Run" |

### Numbers & tags (rounded)

| Role | Base | Weight | Use |
|------|-----:|--------|-----|
| `scoreXL` | 56 | black | Hero score (mono digits) |
| `scoreL` | 26 | black | Live ticker (mono digits) |
| `scoreM` | 22 | black | Match score (mono digits) |
| `scoreS` | 18 | black | Record value (mono digits) |
| `number` | 16 | black | Points delta "+12" (mono digits) |
| `numberS` | 14 | black | Inline points / confidence coin |
| `labelNum` | 13 | bold | Status labels — "3/8 set", "Last: 40 pts" |
| `pointsTag` | 12 | semibold | Muted note — "8 pts per pick" |
| `badge` | 12 | black | Pill badges — "1st", "×2" |
| `badgeMicro` | 10 | black | Micro pills — "UPSET", "CALLED IT" |
| `mono` | 12 | semibold | Monospaced ratings / tables (mono digits) |
| `cell` | 26 | heavy | Splash grid letter tiles |

## Components (`Theme.swift` view extensions)

- `.primaryButton()` — filled accent CTA (one per screen).
- `.secondaryButton()` — outlined paper button.
- `.newsCard()` — standard card chrome (paperRaised + hairline ink border).

## Rules

1. **No raw `.font(.system(...))` for text.** Use a `.textStyle` role. The only
   sanctioned exceptions are SF Symbol sizing (`Theme.Icon`) and emoji content.
2. **No raw colors.** Use `Theme` color tokens.
3. **One primary CTA per screen** (`.primaryButton()`); everything else secondary.
4. **Dynamic Type:** because roles scale, verify layouts at the largest
   accessibility text size — prefer wrapping over truncation.

## Known exception

[`BracketShareCard.swift`](../Views/BracketShareCard.swift) renders to a
fixed **340pt share image** via `ImageRenderer`. It intentionally uses explicit
`.font(.system(...))` sizes: a share artifact must render identically on every
device and must **not** respond to Dynamic Type. This is the one place raw font
sizes are correct.

## Not yet in the system (future work)

- Button label fonts (`.primaryButton`/`.secondaryButton`) are still fixed-size
  `.system` — candidates for Dynamic Type if button layouts are made flexible.
- No dark mode: the fixed-hex newsprint palette is light-locked by design. If a
  dark variant is ever wanted, add paired tonal tokens (don't invert).
