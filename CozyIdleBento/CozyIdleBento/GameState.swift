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

    // MARK: - 親密度システム
    var affinity: Double {
        didSet { markDirty() }
    }

    var petCount: Int {
        didSet { markDirty() }
    }

    // おやつブースト（撫でるより強力）
    var treatBoostEndTime: Date = .distantPast

    var isTreatBoostActive: Bool {
        Date() < treatBoostEndTime
    }

    var treatBoostMultiplier: Double = 1.0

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
        var base = baseRate * (1.0 + 0.15 * Double(kitchenLevel)) * catMultiplier * boxMultiplier * ingredientMultiplier
        // 親密度ボーナス（最大+50%）
        let affinityBonus = 1.0 + min(affinity / 200.0, 0.5)
        base *= affinityBonus
        // バフ適用
        if isTreatBoostActive {
            base *= treatBoostMultiplier
        } else if isBuffActive {
            base *= 1.5
        }
        return base
    }

    var affinityLevel: Int {
        Int(affinity / 10) // 10ポイントで1レベル
    }

    var nextAffinityThreshold: Double {
        Double((affinityLevel + 1) * 10)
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

        // 親密度（新規追加）
        self.affinity = max(0, ud.double(forKey: "affinity"))
        self.petCount = max(0, ud.integer(forKey: "petCount"))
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

    // MARK: - 猫との触れ合い

    /// 猫を撫でた時に呼ばれる
    func petCat() {
        petCount += 1
        // 撫でるごとに親密度+0.5
        affinity += 0.5
        // 一度に撫ですぎを防ぐ（親密度は蓄積される）
    }

    /// おやつを与える
    func giveTreat(type: TreatType) -> Bool {
        guard coins >= type.cost else { return false }
        coins -= type.cost
        affinity += type.affinityBonus
        treatBoostMultiplier = type.multiplier
        treatBoostEndTime = Date().addingTimeInterval(type.duration)
        persistIfNeeded(force: true)
        return true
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
        affinity = 0
        petCount = 0
        treatBoostEndTime = .distantPast
        treatBoostMultiplier = 1.0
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
        ud.set(affinity, forKey: "affinity")
        ud.set(petCount, forKey: "petCount")
        needsPersist = false
        lastPersistAt = now
    }
}

// MARK: - おやつの種類

enum TreatType: String, CaseIterable, Identifiable {
    case matatabi = "matatabi"      // またたび
    case katsuobushi = "katsuobushi" // かつお節
    case chururu = "chururu"         // ちゅーる

    var id: String { rawValue }

    var name: String {
        switch self {
        case .matatabi: return "またたび"
        case .katsuobushi: return "高級かつお節"
        case .chururu: return "ちゅーる"
        }
    }

    var icon: String {
        switch self {
        case .matatabi: return "🌿"
        case .katsuobushi: return "🐟"
        case .chururu: return "🧴"
        }
    }

    var cost: Double {
        switch self {
        case .matatabi: return 50
        case .katsuobushi: return 150
        case .chururu: return 300
        }
    }

    var multiplier: Double {
        switch self {
        case .matatabi: return 2.0      // +100%
        case .katsuobushi: return 3.0   // +200%
        case .chururu: return 5.0       // +400%
        }
    }

    var duration: TimeInterval {
        switch self {
        case .matatabi: return 30       // 30秒
        case .katsuobushi: return 60    // 1分
        case .chururu: return 120       // 2分
        }
    }

    var affinityBonus: Double {
        switch self {
        case .matatabi: return 2
        case .katsuobushi: return 5
        case .chururu: return 10
        }
    }

    var description: String {
        switch self {
        case .matatabi: return "\(Int(duration))秒間 x\(Int(multiplier))"
        case .katsuobushi: return "\(Int(duration))秒間 x\(Int(multiplier))"
        case .chururu: return "\(Int(duration))秒間 x\(Int(multiplier))"
        }
    }
}
