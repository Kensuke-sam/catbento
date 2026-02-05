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

    // MARK: - ガチャ・ログボ
    var unlockedCats: Set<String> {
        didSet { markDirty() }
    }

    var lastGachaDate: Date {
        didSet { markDirty() }
    }

    var lastLoginDate: Date {
        didSet { markDirty() }
    }

    var loginStreak: Int {
        didSet { markDirty() }
    }

    var hasClaimedLoginBonus: Bool = false

    /// 今日の無料ガチャが使えるか
    var canUseFreeGacha: Bool {
        !Calendar.current.isDateInToday(lastGachaDate)
    }

    /// ログインボーナス受取可能か
    var canClaimLoginBonus: Bool {
        !Calendar.current.isDateInToday(lastLoginDate)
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

        // ガチャ・ログボ
        let unlockedArray = ud.stringArray(forKey: "unlockedCats") ?? ["tama", "kuro", "mike", "saba"]
        self.unlockedCats = Set(unlockedArray)

        let gachaTs = ud.double(forKey: "lastGachaDate")
        self.lastGachaDate = gachaTs > 0 ? Date(timeIntervalSince1970: gachaTs) : .distantPast

        let loginTs = ud.double(forKey: "lastLoginDate")
        self.lastLoginDate = loginTs > 0 ? Date(timeIntervalSince1970: loginTs) : .distantPast

        self.loginStreak = max(0, ud.integer(forKey: "loginStreak"))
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

    // MARK: - ガチャ

    /// 無料ガチャを引く
    func pullFreeGacha() -> CatalogItem? {
        guard canUseFreeGacha else { return nil }
        lastGachaDate = Date()
        let result = CatalogData.rollGacha()
        unlockedCats.insert(result.id)
        persistIfNeeded(force: true)
        return result
    }

    /// コインガチャを引く（100コイン）
    func pullCoinGacha() -> CatalogItem? {
        let cost: Double = 100
        guard coins >= cost else { return nil }
        coins -= cost
        let result = CatalogData.rollGacha()
        unlockedCats.insert(result.id)
        persistIfNeeded(force: true)
        return result
    }

    // MARK: - ログインボーナス

    /// ログインボーナスを受け取る
    func claimLoginBonus() -> LoginBonusReward? {
        guard canClaimLoginBonus else { return nil }

        // 連続ログイン判定
        let calendar = Calendar.current
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()),
           calendar.isDate(lastLoginDate, inSameDayAs: yesterday) {
            loginStreak += 1
        } else {
            loginStreak = 1
        }

        lastLoginDate = Date()
        hasClaimedLoginBonus = true

        // 報酬を計算
        let reward = LoginBonusReward.forDay(loginStreak)
        coins += reward.coins
        affinity += reward.affinity

        persistIfNeeded(force: true)
        return reward
    }

    /// アプリ起動時にログボチェック
    func checkLoginBonus() {
        hasClaimedLoginBonus = Calendar.current.isDateInToday(lastLoginDate)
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
        unlockedCats = Set(["tama", "kuro", "mike", "saba"])
        lastGachaDate = .distantPast
        lastLoginDate = .distantPast
        loginStreak = 0
        hasClaimedLoginBonus = false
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
        ud.set(Array(unlockedCats), forKey: "unlockedCats")
        ud.set(lastGachaDate.timeIntervalSince1970, forKey: "lastGachaDate")
        ud.set(lastLoginDate.timeIntervalSince1970, forKey: "lastLoginDate")
        ud.set(loginStreak, forKey: "loginStreak")
        needsPersist = false
        lastPersistAt = now
    }
}

// MARK: - ログインボーナス報酬

struct LoginBonusReward {
    let day: Int
    let coins: Double
    let affinity: Double
    let isSpecial: Bool
    let message: String

    static func forDay(_ day: Int) -> LoginBonusReward {
        let dayInCycle = ((day - 1) % 7) + 1

        switch dayInCycle {
        case 1:
            return LoginBonusReward(day: dayInCycle, coins: 50, affinity: 1, isSpecial: false, message: "毎日ありがとう!")
        case 2:
            return LoginBonusReward(day: dayInCycle, coins: 75, affinity: 2, isSpecial: false, message: "2日連続!")
        case 3:
            return LoginBonusReward(day: dayInCycle, coins: 100, affinity: 3, isSpecial: false, message: "3日連続!")
        case 4:
            return LoginBonusReward(day: dayInCycle, coins: 125, affinity: 4, isSpecial: false, message: "4日連続!")
        case 5:
            return LoginBonusReward(day: dayInCycle, coins: 150, affinity: 5, isSpecial: false, message: "5日連続!")
        case 6:
            return LoginBonusReward(day: dayInCycle, coins: 200, affinity: 8, isSpecial: false, message: "6日連続!")
        case 7:
            return LoginBonusReward(day: dayInCycle, coins: 500, affinity: 15, isSpecial: true, message: "🎉 7日連続達成! 🎉")
        default:
            return LoginBonusReward(day: 1, coins: 50, affinity: 1, isSpecial: false, message: "毎日ありがとう!")
        }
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
