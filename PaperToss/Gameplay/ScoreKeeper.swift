import Foundation

final class ScoreKeeper {
    private(set) var streak: Int = 0
    private(set) var best: Int

    private let storageKey: String

    init(theme: Theme, tier: DistanceTier) {
        self.storageKey = "PaperToss.best.\(theme.rawValue).\(tier.rawValue)"
        self.best = UserDefaults.standard.integer(forKey: storageKey)
    }

    func recordMake() {
        streak += 1
        if streak > best {
            best = streak
            UserDefaults.standard.set(best, forKey: storageKey)
        }
    }

    func recordMiss() {
        streak = 0
    }

    static func best(for theme: Theme, tier: DistanceTier) -> Int {
        let key = "PaperToss.best.\(theme.rawValue).\(tier.rawValue)"
        return UserDefaults.standard.integer(forKey: key)
    }
}
