import Foundation
import Observation

@Observable
final class GameState {
    var coins: Double {
        didSet { markDirty() }
    }

    var kitchenLevel: Int {
        didSet { markDirty() }
    }

    var selectedCat: String {
        didSet { markDirty() }
    }

    var selectedIngredient: String {
        didSet { markDirty() }
    }

    var selectedBox: String {
        didSet { markDirty() }
    }

    var lastActiveAt: Date {
        didSet { markDirty() }
    }

    var isBGMEnabled: Bool {
        didSet { markDirty() }
    }

    var isSEEnabled: Bool {
        didSet { markDirty() }
    }

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var lastTickAt: Date?
    @ObservationIgnored private var needsPersist = false
    @ObservationIgnored private var lastPersistAt: Date = .distantPast
    @ObservationIgnored private let persistInterval: TimeInterval = 10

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

    var ingredientMultiplier: Double {
        CatalogData.ingredients.first { $0.id == selectedIngredient }?.multiplier ?? 1.0
    }

    var currentRate: Double {
        let base = baseRate * (1.0 + 0.15 * Double(kitchenLevel)) * catMultiplier * boxMultiplier * ingredientMultiplier
        return isBuffActive ? base * 1.5 : base
    }

    var upgradeCost: Double {
        50.0 * pow(1.35, Double(kitchenLevel))
    }

    // MARK: - Init

    init() {
        let ud = UserDefaults.standard

        // データ検証付きで読み込み
        let loadedCoins = ud.double(forKey: "coins")
        self.coins = max(0, loadedCoins) // 負の値を防ぐ

        let loadedLevel = ud.integer(forKey: "kitchenLevel")
        self.kitchenLevel = max(0, loadedLevel) // 負の値を防ぐ

        self.selectedCat = ud.string(forKey: "selectedCat") ?? "tama"
        self.selectedIngredient = ud.string(forKey: "selectedIngredient") ?? "rice"
        self.selectedBox = ud.string(forKey: "selectedBox") ?? "wooden"

        let ts = ud.double(forKey: "lastActiveAt")
        self.lastActiveAt = ts > 0 ? Date(timeIntervalSince1970: ts) : Date()

        self.isBGMEnabled = ud.object(forKey: "isBGMEnabled") == nil ? true : ud.bool(forKey: "isBGMEnabled")
        self.isSEEnabled = ud.object(forKey: "isSEEnabled") == nil ? true : ud.bool(forKey: "isSEEnabled")
    }

    // MARK: - Game Loop

    func startTicking() {
        guard timer == nil else { return }
        lastTickAt = Date()
        let newTimer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.handleTick()
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    func stopTicking() {
        timer?.invalidate()
        timer = nil
        lastTickAt = nil
    }

    private func handleTick() {
        let now = Date()
        let delta = lastTickAt.map { now.timeIntervalSince($0) } ?? 1.0
        lastTickAt = now
        tick(delta: delta)
        persistIfNeeded()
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
        persistIfNeeded(force: true)
        return true
    }

    func calculateOfflineEarnings() -> Double {
        let now = Date()
        let elapsed = min(now.timeIntervalSince(lastActiveAt), 8 * 3600) // cap 8h
        guard elapsed > 1 else { return 0 }
        let offlineRate = baseRate * (1.0 + 0.15 * Double(kitchenLevel)) * catMultiplier * boxMultiplier * ingredientMultiplier
        let earned = offlineRate * elapsed
        coins += earned
        lastActiveAt = now
        persistIfNeeded(force: true)
        return earned
    }

    func saveTimestamp() {
        lastActiveAt = Date()
        persistIfNeeded(force: true)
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
        pendingOfflineEarnings = 0
        persistIfNeeded(force: true)
    }

    // MARK: - Persistence

    private func markDirty() {
        needsPersist = true
    }

    func persistIfNeeded(force: Bool = false) {
        let now = Date()
        guard force || (needsPersist && now.timeIntervalSince(lastPersistAt) >= persistInterval) else { return }
        let ud = UserDefaults.standard
        ud.set(coins, forKey: "coins")
        ud.set(kitchenLevel, forKey: "kitchenLevel")
        ud.set(selectedCat, forKey: "selectedCat")
        ud.set(selectedIngredient, forKey: "selectedIngredient")
        ud.set(selectedBox, forKey: "selectedBox")
        ud.set(lastActiveAt.timeIntervalSince1970, forKey: "lastActiveAt")
        ud.set(isBGMEnabled, forKey: "isBGMEnabled")
        ud.set(isSEEnabled, forKey: "isSEEnabled")
        needsPersist = false
        lastPersistAt = now
    }
}
