import Foundation
import Observation

@Observable
final class GameState {
    var coins: Double {
        didSet { UserDefaults.standard.set(coins, forKey: "coins") }
    }

    var kitchenLevel: Int {
        didSet { UserDefaults.standard.set(kitchenLevel, forKey: "kitchenLevel") }
    }

    var selectedCat: String {
        didSet { UserDefaults.standard.set(selectedCat, forKey: "selectedCat") }
    }

    var selectedIngredient: String {
        didSet { UserDefaults.standard.set(selectedIngredient, forKey: "selectedIngredient") }
    }

    var selectedBox: String {
        didSet { UserDefaults.standard.set(selectedBox, forKey: "selectedBox") }
    }

    var lastActiveAt: Date {
        didSet { UserDefaults.standard.set(lastActiveAt.timeIntervalSince1970, forKey: "lastActiveAt") }
    }

    var isBGMEnabled: Bool {
        didSet { UserDefaults.standard.set(isBGMEnabled, forKey: "isBGMEnabled") }
    }

    var isSEEnabled: Bool {
        didSet { UserDefaults.standard.set(isSEEnabled, forKey: "isSEEnabled") }
    }

    // Tap buff state (not persisted)
    var buffEndTime: Date = .distantPast
    var pendingOfflineEarnings: Double = 0

    var isBuffActive: Bool {
        Date() < buffEndTime
    }

    // MARK: - Rate Calculation

    private let baseRate: Double = 1.0

    var catMultiplier: Double {
        CatalogData.cats.first { $0.id == selectedCat }?.multiplier ?? 1.0
    }

    var boxMultiplier: Double {
        CatalogData.boxes.first { $0.id == selectedBox }?.multiplier ?? 1.0
    }

    var currentRate: Double {
        let base = baseRate * (1.0 + 0.15 * Double(kitchenLevel)) * catMultiplier * boxMultiplier
        return isBuffActive ? base * 1.5 : base
    }

    var upgradeCost: Double {
        50.0 * pow(1.35, Double(kitchenLevel))
    }

    // MARK: - Init

    init() {
        let ud = UserDefaults.standard
        self.coins = ud.double(forKey: "coins")
        self.kitchenLevel = ud.integer(forKey: "kitchenLevel")
        self.selectedCat = ud.string(forKey: "selectedCat") ?? "tama"
        self.selectedIngredient = ud.string(forKey: "selectedIngredient") ?? "rice"
        self.selectedBox = ud.string(forKey: "selectedBox") ?? "wooden"
        let ts = ud.double(forKey: "lastActiveAt")
        self.lastActiveAt = ts > 0 ? Date(timeIntervalSince1970: ts) : Date()
        self.isBGMEnabled = ud.object(forKey: "isBGMEnabled") == nil ? true : ud.bool(forKey: "isBGMEnabled")
        self.isSEEnabled = ud.object(forKey: "isSEEnabled") == nil ? true : ud.bool(forKey: "isSEEnabled")
    }

    // MARK: - Actions

    func tick(delta: TimeInterval) {
        coins += currentRate * delta
    }

    func activateBuff() {
        buffEndTime = Date().addingTimeInterval(10)
    }

    func purchaseUpgrade() -> Bool {
        guard coins >= upgradeCost else { return false }
        coins -= upgradeCost
        kitchenLevel += 1
        return true
    }

    func calculateOfflineEarnings() -> Double {
        let now = Date()
        let elapsed = min(now.timeIntervalSince(lastActiveAt), 8 * 3600) // cap 8h
        guard elapsed > 1 else { return 0 }
        let offlineRate = baseRate * (1.0 + 0.15 * Double(kitchenLevel)) * catMultiplier * boxMultiplier
        let earned = offlineRate * elapsed
        coins += earned
        lastActiveAt = now
        return earned
    }

    func saveTimestamp() {
        lastActiveAt = Date()
    }

    func resetAllData() {
        coins = 0
        kitchenLevel = 0
        selectedCat = "tama"
        selectedIngredient = "rice"
        selectedBox = "wooden"
        lastActiveAt = Date()
        buffEndTime = .distantPast
        isBGMEnabled = true
        isSEEnabled = true
    }
}
