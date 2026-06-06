import Foundation
import Combine

/// Persists finished runs, the daily lock, streaks, best score and achievements.
final class BracketStore: ObservableObject {
    static let shared = BracketStore()

    @Published private(set) var bestScore: Int
    @Published private(set) var totalPlayed: Int
    @Published private(set) var currentStreak: Int
    @Published private(set) var longestStreak: Int
    @Published private(set) var championsCalled: Int
    @Published private(set) var unlockedAchievements: Set<String>
    /// Today's finished daily run, if any (reload-safe).
    @Published private(set) var todayRecord: GameRecord?
    /// The most recent Free Play run.
    @Published private(set) var lastFreeRecord: GameRecord?
    /// Recent finished runs, newest first (capped for storage).
    @Published private(set) var history: [GameRecord] = []

    private static let historyLimit = 50

    private let defaults: UserDefaults

    private enum Key {
        static let bestScore = "sb.bestScore"
        static let totalPlayed = "sb.totalPlayed"
        static let currentStreak = "sb.currentStreak"
        static let longestStreak = "sb.longestStreak"
        static let championsCalled = "sb.championsCalled"
        static let achievements = "sb.achievements"
        static let lastDailyDay = "sb.lastDailyDay"
        static let dailyRecord = "sb.dailyRecord"      // JSON of GameRecord
        static let freeRecord = "sb.freeRecord"
        static let history = "sb.history"              // JSON of [GameRecord]
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.bestScore = defaults.integer(forKey: Key.bestScore)
        self.totalPlayed = defaults.integer(forKey: Key.totalPlayed)
        self.currentStreak = defaults.integer(forKey: Key.currentStreak)
        self.longestStreak = defaults.integer(forKey: Key.longestStreak)
        self.championsCalled = defaults.integer(forKey: Key.championsCalled)
        self.unlockedAchievements = Set(defaults.stringArray(forKey: Key.achievements) ?? [])
        self.todayRecord = Self.loadRecord(defaults, key: Key.dailyRecord, dayKey: TeamBank.daysSinceEpoch())
        self.lastFreeRecord = Self.loadRecord(defaults, key: Key.freeRecord, dayKey: nil)
        self.history = Self.loadHistory(defaults)
    }

    private static func loadHistory(_ defaults: UserDefaults) -> [GameRecord] {
        guard let data = defaults.data(forKey: Key.history),
              let runs = try? JSONDecoder().decode([GameRecord].self, from: data) else { return [] }
        return runs
    }

    private static func loadRecord(_ defaults: UserDefaults, key: String, dayKey: Int?) -> GameRecord? {
        guard let data = defaults.data(forKey: key),
              let record = try? JSONDecoder().decode(GameRecord.self, from: data) else { return nil }
        // A stale daily record (from a previous day) doesn't lock today.
        if let dayKey, record.dayKey != dayKey { return nil }
        return record
    }

    var dailyPlayedToday: Bool { todayRecord != nil }
    func isUnlocked(_ id: String) -> Bool { unlockedAchievements.contains(id) }

    /// Record a finished run. Returns achievements newly unlocked.
    @discardableResult
    func record(_ record: GameRecord) -> [Achievement] {
        totalPlayed += 1
        bestScore = max(bestScore, record.breakdown.total)
        if record.breakdown.championCorrect { championsCalled += 1 }

        if record.isDaily {
            updateStreak()
            todayRecord = record
            persistRecord(record, key: Key.dailyRecord)
        } else {
            lastFreeRecord = record
            persistRecord(record, key: Key.freeRecord)
        }

        history.insert(record, at: 0)
        if history.count > Self.historyLimit {
            history.removeLast(history.count - Self.historyLimit)
        }
        persistHistory()

        let newly = evaluateAchievements(record)
        persist()
        return newly
    }

    /// Progress toward a locked achievement, when it maps to a stored metric.
    /// Returns (current, target); nil for one-shot achievements with no scale.
    func progress(for id: String) -> (current: Int, target: Int)? {
        switch id {
        case "century":    return (min(bestScore, 100), 100)
        case "hot_streak": return (min(max(currentStreak, 0), 5), 5)
        case "upset_king": return (min(history.map(\.breakdown.upsetsHit).max() ?? 0, 3), 3)
        default:           return nil
        }
    }

    private func updateStreak() {
        let today = TeamBank.daysSinceEpoch()
        let last = defaults.object(forKey: Key.lastDailyDay) as? Int
        if let last {
            if today == last {
                // already counted
            } else if today == last + 1 {
                currentStreak += 1
            } else {
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }
        longestStreak = max(longestStreak, currentStreak)
        defaults.set(today, forKey: Key.lastDailyDay)
    }

    private func evaluateAchievements(_ record: GameRecord) -> [Achievement] {
        var newly: [Achievement] = []
        func unlock(_ id: String) {
            guard !unlockedAchievements.contains(id) else { return }
            unlockedAchievements.insert(id)
            if let a = AchievementCatalogue.byID(id) { newly.append(a) }
        }

        let b = record.breakdown
        unlock("first_bracket")
        if b.groupPoints.values.contains(where: ScoreBreakdown.isPerfectGroup) {
            unlock("perfect_group")
        }
        if b.championCorrect { unlock("crystal_ball") }
        if b.upsetsHit >= 3 { unlock("upset_king") }
        if b.pickScores.contains(where: { $0.correct && $0.multiplier == 3 }) {
            unlock("all_in")
        }
        if record.isDaily && currentStreak >= 5 { unlock("hot_streak") }
        if b.total >= 100 { unlock("century") }
        if let champion = record.prediction.champion,
           let r16 = record.result.match(of: champion, in: .r16),
           r16.winner != champion {
            unlock("heartbreaker")
        }
        if !b.pickScores.isEmpty && b.pickScores.allSatisfy(\.correct) {
            unlock("perfect_bracket")
        }
        return newly
    }

    private func persistRecord(_ record: GameRecord, key: String) {
        if let data = try? JSONEncoder().encode(record) {
            defaults.set(data, forKey: key)
        }
    }

    /// Wipe everything (Settings → Reset progress).
    func resetAll() {
        bestScore = 0
        totalPlayed = 0
        currentStreak = 0
        longestStreak = 0
        championsCalled = 0
        unlockedAchievements = []
        todayRecord = nil
        lastFreeRecord = nil
        history = []
        defaults.removeObject(forKey: Key.lastDailyDay)
        defaults.removeObject(forKey: Key.dailyRecord)
        defaults.removeObject(forKey: Key.freeRecord)
        defaults.removeObject(forKey: Key.history)
        persist()
    }

    private func persistHistory() {
        if let data = try? JSONEncoder().encode(history) {
            defaults.set(data, forKey: Key.history)
        }
    }

    private func persist() {
        defaults.set(bestScore, forKey: Key.bestScore)
        defaults.set(totalPlayed, forKey: Key.totalPlayed)
        defaults.set(currentStreak, forKey: Key.currentStreak)
        defaults.set(longestStreak, forKey: Key.longestStreak)
        defaults.set(championsCalled, forKey: Key.championsCalled)
        defaults.set(Array(unlockedAchievements), forKey: Key.achievements)
    }
}
