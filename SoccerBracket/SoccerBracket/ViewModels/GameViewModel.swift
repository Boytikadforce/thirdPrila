import Foundation
import Combine

enum GamePhase {
    case groups      // pick top-2 of each group
    case bracket     // pick knockout winners + confidence
    case reveal      // cinematic results
    case result      // final score & share
}

/// Drives one tournament run: picking, lock-in, deterministic simulation,
/// paced reveal, scoring. The LLM is injected and only ever produces text.
final class GameViewModel: ObservableObject {
    let isDaily: Bool
    let seed: UInt64
    let bank: TeamBank
    private let llm: LLMClient
    private let store: BracketStore

    @Published var phase: GamePhase = .groups
    @Published var prediction = Prediction()
    @Published private(set) var result: TournamentResult?
    @Published private(set) var breakdown: ScoreBreakdown?
    @Published private(set) var newlyUnlocked: [Achievement] = []

    // MARK: Reveal pacing
    @Published private(set) var revealedGroups = 0          // 0...groups.count
    @Published private(set) var revealedMatches = 0         // 0...matches.count
    @Published private(set) var runningScore = 0
    @Published private(set) var punditLines: [String: String] = [:]
    @Published private(set) var loadingPundit: Set<String> = []
    @Published private(set) var championStory: String?
    /// AI "front page" preview of the player's locked-in bracket.
    @Published private(set) var bracketPreview: String?
    /// AI post-game "editor's verdict" on the player's run.
    @Published private(set) var editorVerdict: String?
    private var revealTask: Task<Void, Never>?

    /// The player's chosen pundit voice (read live so changes apply next run).
    private var persona: PunditPersona { AppSettings.shared.punditPersona }

    init(isDaily: Bool,
         seed: UInt64? = nil,
         bank: TeamBank = .shared,
         llm: LLMClient = makeLLMClient(),
         store: BracketStore = .shared) {
        self.isDaily = isDaily
        self.seed = seed ?? (isDaily ? TeamBank.dailySeed() : UInt64.random(in: 1...UInt64.max))
        self.bank = bank
        self.llm = llm
        self.store = store
    }

    /// Review-mode init: jump straight to the result of a stored run.
    init(record: GameRecord,
         bank: TeamBank = .shared,
         llm: LLMClient = makeLLMClient(),
         store: BracketStore = .shared) {
        self.isDaily = record.isDaily
        self.seed = record.seed
        self.bank = bank
        self.llm = llm
        self.store = store
        self.prediction = record.prediction
        self.result = record.result
        self.breakdown = record.breakdown
        self.phase = .result
        self.runningScore = record.breakdown.total
        self.revealedGroups = bank.groups.count
        self.revealedMatches = record.result.matches.count
    }

    // MARK: - Group picking

    func picks(for group: String) -> [TeamID] { prediction.groupPicks[group] ?? [] }

    func toggleGroupPick(team: TeamID, group: String) {
        var picks = picks(for: group)
        if let i = picks.firstIndex(of: team) {
            picks.remove(at: i)
        } else if picks.count < 2 {
            picks.append(team)
        } else {
            return // group full — unpick something first
        }
        prediction.groupPicks[group] = picks
        invalidateBracket()
        Feedback.tap()
    }

    var allGroupsPicked: Bool {
        bank.groups.allSatisfy { picks(for: $0).count == 2 }
    }

    /// Any change to group picks voids the knockout tree built on top of them.
    private func invalidateBracket() {
        prediction.bracketPicks = [:]
        prediction.confidence = [:]
    }

    // MARK: - Bracket picking

    /// The two candidate teams contesting a slot, given upstream picks.
    func contestants(of slot: MatchSlot) -> (TeamID?, TeamID?) {
        if slot.round == .r16 {
            let pairing = MatchSlot.r16Pairings[slot.index]
            let top = picks(for: pairing.0).first
            let bottom = picks(for: pairing.1).count > 1 ? picks(for: pairing.1)[1] : nil
            return (top, bottom)
        }
        guard let (f1, f2) = slot.feederSlots else { return (nil, nil) }
        return (prediction.bracketPicks[f1.id], prediction.bracketPicks[f2.id])
    }

    func pick(team: TeamID, in slot: MatchSlot) {
        let previous = prediction.bracketPicks[slot.id]
        prediction.bracketPicks[slot.id] = team
        // Replacing a pick invalidates downstream slots that carried the old team.
        if let previous, previous != team {
            var current = slot
            while let next = current.nextSlot {
                if prediction.bracketPicks[next.id] == previous {
                    prediction.bracketPicks[next.id] = nil
                    prediction.confidence[next.id] = nil
                }
                current = next
            }
        }
        Feedback.tap()
    }

    var allBracketPicked: Bool {
        Round.allCases.flatMap(MatchSlot.all(in:)).allSatisfy {
            prediction.bracketPicks[$0.id] != nil
        }
    }

    // MARK: - Confidence tokens

    var doublesUsed: Int { prediction.confidence.values.filter { $0 == 2 }.count }
    var triplesUsed: Int { prediction.confidence.values.filter { $0 == 3 }.count }

    /// Cycle ×1 → ×2 → ×3 → ×1, honoring the token budget.
    func cycleConfidence(for slot: MatchSlot) {
        let current = prediction.multiplier(for: slot)
        var next = current
        switch current {
        case 1: next = doublesUsed < ScoringRules.doubleTokens ? 2
                     : (triplesUsed < ScoringRules.tripleTokens ? 3 : 1)
        case 2: next = triplesUsed < ScoringRules.tripleTokens ? 3 : 1
        default: next = 1
        }
        prediction.confidence[slot.id] = next == 1 ? nil : next
        Feedback.soft()
    }

    // MARK: - Lock in & simulate

    func lockIn() {
        guard allBracketPicked, result == nil else { return }
        let simulated = TournamentSimulator.simulate(seed: seed, bank: bank)
        let scored = ScoreCalculator.score(prediction: prediction, result: simulated, bank: bank)
        result = simulated
        breakdown = scored

        // Record immediately: the outcome is already determined. A killed app
        // mid-reveal still counts (and still locks the Daily).
        let record = GameRecord(dayKey: isDaily ? TeamBank.daysSinceEpoch() : nil,
                                seed: seed,
                                prediction: prediction,
                                result: simulated,
                                breakdown: scored,
                                completedAt: Date())
        newlyUnlocked = store.record(record)

        phase = .reveal
        Feedback.success()
        fetchBracketPreview()
        startReveal()
    }

    // MARK: - Reveal

    private var autoAdvanceDelay: UInt64 {
        AppSettings.shared.reduceMotion ? 350_000_000 : 1_500_000_000
    }

    private func startReveal() {
        revealTask?.cancel()
        revealTask = Task { [weak self] in
            guard let self else { return }
            // Groups first, as quick table cards…
            while self.revealedGroups < self.bank.groups.count {
                try? await Task.sleep(nanoseconds: self.autoAdvanceDelay / 2)
                if Task.isCancelled { return }
                self.revealNextGroup()
            }
            // …then the knockout, one match at a time.
            while self.revealedMatches < (self.result?.matches.count ?? 0) {
                try? await Task.sleep(nanoseconds: self.autoAdvanceDelay)
                if Task.isCancelled { return }
                self.revealNextMatch()
            }
        }
    }

    private func revealNextGroup() {
        guard let breakdown, revealedGroups < bank.groups.count else { return }
        let group = bank.groups[revealedGroups]
        revealedGroups += 1
        runningScore += breakdown.groupPoints[group] ?? 0
        Feedback.soft()
    }

    private func revealNextMatch() {
        guard let result, let breakdown, revealedMatches < result.matches.count else { return }
        let match = result.matches[revealedMatches]
        revealedMatches += 1
        let gained = breakdown.points(forRealMatch: match.slotID)
        runningScore += gained
        if gained > 0 { Feedback.success() } else { Feedback.soft() }
        fetchPunditLineIfWorthy(for: match)

        if revealedMatches == result.matches.count {
            finishReveal()
        }
    }

    /// Pundit speaks on upsets, semis and the final — not on every match.
    private func fetchPunditLineIfWorthy(for match: MatchResult) {
        let upset = isUpset(match)
        guard upset || match.round >= .semi else { return }
        guard punditLines[match.slotID] == nil, !loadingPundit.contains(match.slotID) else { return }
        loadingPundit.insert(match.slotID)

        let facts = PunditFacts(
            matchID: match.slotID,
            roundName: match.round.displayName,
            teamA: bank.flagName(match.teamA),
            teamB: bank.flagName(match.teamB),
            scoreA: match.scoreA,
            scoreB: match.scoreB,
            pens: match.pensA.flatMap { pa in match.pensB.map { (pa, $0) } },
            winner: bank.flagName(match.winner),
            wasUpset: upset,
            playerPickedWinner: pickedWinner(of: match))

        Task { [weak self] in
            guard let self else { return }
            let line: String
            do {
                line = try await self.llm.punditLine(facts: facts, persona: self.persona)
            } catch {
                line = (try? await StubLLMClient().punditLine(facts: facts, persona: self.persona)) ?? ""
            }
            self.punditLines[match.slotID] = line
            self.loadingPundit.remove(match.slotID)
        }
    }

    func isUpset(_ match: MatchResult) -> Bool {
        let winner = bank.team(match.winner)?.rating ?? 0
        let loser = bank.team(match.loser)?.rating ?? 0
        return winner + ScoringRules.upsetGap <= loser
    }

    /// Did the player's bracket have this match's winner advancing past this round?
    func pickedWinner(of match: MatchResult) -> Bool {
        prediction.advancers(from: match.round).contains(match.winner)
    }

    func skipReveal() {
        revealTask?.cancel()
        guard let result, let breakdown else { return }
        revealedGroups = bank.groups.count
        revealedMatches = result.matches.count
        runningScore = breakdown.total
        finishReveal()
    }

    private func finishReveal() {
        revealTask?.cancel()
        fetchChampionStory()
        fetchEditorVerdict()
        // Brief pause on the final card before the summary.
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            self?.phase = .result
        }
    }

    // MARK: - Champion story

    func fetchChampionStory() {
        guard championStory == nil, let result else { return }
        let route = result.matches
            .filter { $0.winner == result.champion }
            .map { "\($0.round.shortName): beat \(bank.name($0.loser)) \($0.scoreText)" }
        let champion = bank.flagName(result.champion)
        let calledIt = prediction.champion == result.champion

        Task { [weak self] in
            guard let self else { return }
            let story: String
            do {
                story = try await self.llm.championPath(champion: champion,
                                                        route: route,
                                                        playerCalledIt: calledIt,
                                                        persona: self.persona)
            } catch {
                story = (try? await StubLLMClient().championPath(champion: champion,
                                                                 route: route,
                                                                 playerCalledIt: calledIt,
                                                                 persona: self.persona)) ?? ""
            }
            self.championStory = story
        }
    }

    // MARK: - Front-page preview & editor's verdict

    /// AI column reacting to the player's locked-in bracket (shown during reveal).
    func fetchBracketPreview() {
        guard bracketPreview == nil, let championID = prediction.champion else { return }
        let finalists = prediction.advancers(from: .semi)
            .sorted { bank.rating($0) > bank.rating($1) }
            .map { bank.flagName($0) }
        let darkHorse = prediction.advancers(from: .quarter)
            .filter { $0 != championID }
            .min { bank.rating($0) < bank.rating($1) }
            .map { bank.flagName($0) }
        let facts = BracketFacts(champion: bank.flagName(championID),
                                 finalists: finalists,
                                 darkHorse: darkHorse,
                                 doubleTokens: doublesUsed,
                                 tripleTokens: triplesUsed)
        Task { [weak self] in
            guard let self else { return }
            let text: String
            do { text = try await self.llm.bracketPreview(facts: facts, persona: self.persona) }
            catch { text = (try? await StubLLMClient().bracketPreview(facts: facts, persona: self.persona)) ?? "" }
            self.bracketPreview = text
        }
    }

    /// AI verdict on the finished run (shown on the result screen).
    func fetchEditorVerdict() {
        guard editorVerdict == nil, let breakdown, let result else { return }
        let facts = VerdictFacts(total: breakdown.total,
                                 championCalled: breakdown.championCorrect,
                                 actualChampion: bank.flagName(result.champion),
                                 upsetsHit: breakdown.upsetsHit,
                                 correctKnockoutPicks: breakdown.pickScores.filter(\.correct).count,
                                 totalKnockoutPicks: breakdown.pickScores.count)
        Task { [weak self] in
            guard let self else { return }
            let text: String
            do { text = try await self.llm.editorVerdict(facts: facts, persona: self.persona) }
            catch { text = (try? await StubLLMClient().editorVerdict(facts: facts, persona: self.persona)) ?? "" }
            self.editorVerdict = text
        }
    }

    // MARK: - Share

    func shareText() -> String {
        guard let breakdown else { return "" }
        let mode = isDaily
            ? String(localized: "Daily Challenge")
            : String(localized: "Free Play")
        var lines = [String(localized: "Soccer Predictor: Bracket — \(mode)")]
        lines.append(String(localized: "🏆 \(breakdown.total) points"))
        if breakdown.championCorrect {
            lines.append(String(localized: "🔮 Called the champion!"))
        }
        if breakdown.upsetsHit > 0 {
            lines.append(String(localized: "⚡️ \(breakdown.upsetsHit) upsets predicted"))
        }
        return lines.joined(separator: "\n")
    }
}
