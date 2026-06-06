import Foundation

/// Loads the 32 teams from the bundled `teams.json`. Pure data, no AI.
final class TeamBank {
    static let shared = TeamBank()

    let teams: [Team]
    let byID: [TeamID: Team]
    /// "A"..."H", always sorted.
    let groups: [String]

    init(bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: "teams", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Team].self, from: data)
        else {
            assertionFailure("teams.json missing or malformed")
            self.teams = []
            self.byID = [:]
            self.groups = []
            return
        }
        self.teams = decoded
        self.byID = Dictionary(uniqueKeysWithValues: decoded.map { ($0.id, $0) })
        self.groups = Array(Set(decoded.map(\.group))).sorted()
    }

    func team(_ id: TeamID) -> Team? { byID[id] }

    /// Teams of a group, strongest first (stable display order for picking).
    func teams(in group: String) -> [Team] {
        teams.filter { $0.group == group }
            .sorted { $0.rating != $1.rating ? $0.rating > $1.rating : $0.id < $1.id }
    }

    func name(_ id: TeamID) -> String { byID[id]?.name ?? id }
    func flag(_ id: TeamID) -> String { byID[id]?.flag ?? "🏳️" }
    func flagName(_ id: TeamID) -> String { "\(flag(id)) \(name(id))" }
    func rating(_ id: TeamID) -> Int { byID[id]?.rating ?? 0 }

    /// Min/max rating across the bank, for normalising strength hints.
    private lazy var ratingRange: (lo: Int, hi: Int) = {
        let r = teams.map(\.rating)
        return (r.min() ?? 1700, r.max() ?? 2150)
    }()

    /// Team strength on a 1...5 scale, derived from its rating's position in
    /// the bank. A decision hint only — the simulation still uses raw ratings.
    func strength(_ id: TeamID) -> Int {
        guard let rating = byID[id]?.rating else { return 0 }
        let (lo, hi) = ratingRange
        guard hi > lo else { return 3 }
        let t = Double(rating - lo) / Double(hi - lo)   // 0...1
        return min(5, max(1, Int((t * 4).rounded()) + 1))
    }

    // MARK: Daily seed

    /// Whole days since the Unix epoch in UTC — the Daily Challenge seed.
    /// Same maths as the sibling apps: everyone on Earth gets the same day key.
    static func daysSinceEpoch(_ date: Date = Date()) -> Int {
        Int(date.timeIntervalSince1970 / 86_400)
    }

    static func dailySeed(_ date: Date = Date()) -> UInt64 {
        // Spread consecutive days far apart in seed space.
        UInt64(daysSinceEpoch(date)) &* 0x5851F42D4C957F2D &+ 0x14057B7EF767814F
    }

    static func todayDateString(_ date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
