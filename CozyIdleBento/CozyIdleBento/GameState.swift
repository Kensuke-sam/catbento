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

    // MARK: - 猫の気分システム
    var catMood: CatMood = .happy
    var lastMoodChange: Date = Date()
    var moodEnergy: Double = 100.0  // 0-100

    var selectedCostume: String {
        didSet { markDirty() }
    }

    var unlockedCostumes: Set<String> {
        didSet { markDirty() }
    }

    // MARK: - 実績トラッキング
    var gachaCount: Int {
        didSet { markDirty() }
    }

    var treatCount: Int {
        didSet { markDirty() }
    }

    var achievedIds: Set<String> {
        didSet { markDirty() }
    }

    // ミニゲーム
    var miniGameHighScore: Int {
        didSet { markDirty() }
    }

    // MARK: - Phase 5: ドーパミンフィーバー & サポート

    var dopamineMeter: Double {
        didSet { markDirty() }
    }

    var feverTickets: Int {
        didSet { markDirty() }
    }

    var gems: Int {
        didSet { markDirty() }
    }

    var isSupporter: Bool {
        didSet { markDirty() }
    }

    var feverEndTime: Date = .distantPast

    var isFeverActive: Bool {
        Date() < feverEndTime
    }

    var isFeverReady: Bool {
        dopamineMeter >= 100
    }

    var feverMultiplier: Double {
        isSupporter ? 3.5 : 3.0
    }

    var feverDuration: TimeInterval {
        isSupporter ? 25 : 20
    }

    // MARK: - Phase 4: 究極ドーパミン機能

    // 記念日システム
    var firstLaunchDate: Date {
        didSet { markDirty() }
    }

    var claimedAnniversaries: Set<Int> {
        didSet { markDirty() }
    }

    var daysTogether: Int {
        let days = Calendar.current.dateComponents([.day], from: firstLaunchDate, to: Date()).day ?? 0
        return max(1, days + 1)
    }

    // 特技練習
    var trickPractice: [String: Int] {
        didSet { markDirty() }
    }

    var learnedTricks: Set<String> {
        didSet { markDirty() }
    }

    // サプライズ
    var lastSurpriseDate: Date = .distantPast
    var pendingSurprise: SurpriseEvent?

    // 睡眠モード
    var sleepState: SleepState {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0...5: return .deepSleep
        case 6...7: return .drowsy
        case 22...23: return .lightSleep
        case 21: return .drowsy
        default: return .awake
        }
    }

    var isDreaming: Bool {
        sleepState == .deepSleep && Double.random(in: 0...1) < 0.3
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
        // 気分ボーナス
        base *= catMood.rateModifier
        // コスチュームボーナス
        if let costume = Costume.all.first(where: { $0.id == selectedCostume }) {
            base *= (1.0 + costume.rateBonus)
        }
        // サポーター特典
        if isSupporter {
            base *= 1.1
        }
        // バフ適用
        if isTreatBoostActive {
            base *= treatBoostMultiplier
        } else if isBuffActive {
            base *= 1.5
        }
        // フィーバー適用
        if isFeverActive {
            base *= feverMultiplier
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

        // コスチューム
        self.selectedCostume = ud.string(forKey: "selectedCostume") ?? "chef_hat"
        let costumeArray = ud.stringArray(forKey: "unlockedCostumes") ?? ["chef_hat", "none"]
        self.unlockedCostumes = Set(costumeArray)

        // 実績トラッキング
        self.gachaCount = max(0, ud.integer(forKey: "gachaCount"))
        self.treatCount = max(0, ud.integer(forKey: "treatCount"))
        let achievedArray = ud.stringArray(forKey: "achievedIds") ?? []
        self.achievedIds = Set(achievedArray)

        // ミニゲーム
        self.miniGameHighScore = max(0, ud.integer(forKey: "miniGameHighScore"))

        // ドーパミン & サポート
        self.dopamineMeter = max(0, ud.double(forKey: "dopamineMeter"))
        self.feverTickets = max(0, ud.integer(forKey: "feverTickets"))
        self.gems = max(0, ud.integer(forKey: "gems"))
        self.isSupporter = ud.bool(forKey: "isSupporter")

        // 記念日システム
        let firstTs = ud.double(forKey: "firstLaunchDate")
        self.firstLaunchDate = firstTs > 0 ? Date(timeIntervalSince1970: firstTs) : Date()
        if firstTs == 0 {
            ud.set(Date().timeIntervalSince1970, forKey: "firstLaunchDate")
        }
        let claimedArray = ud.array(forKey: "claimedAnniversaries") as? [Int] ?? []
        self.claimedAnniversaries = Set(claimedArray)

        // 特技練習
        self.trickPractice = ud.dictionary(forKey: "trickPractice") as? [String: Int] ?? [:]
        let learnedArray = ud.stringArray(forKey: "learnedTricks") ?? []
        self.learnedTricks = Set(learnedArray)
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
        addDopamine(0.6)
        // 一度に撫ですぎを防ぐ（親密度は蓄積される）
    }

    /// おやつを与える
    func giveTreat(type: TreatType) -> Bool {
        guard coins >= type.cost else { return false }
        coins -= type.cost
        affinity += type.affinityBonus
        treatBoostMultiplier = type.multiplier
        treatBoostEndTime = Date().addingTimeInterval(type.duration)
        treatCount += 1
        boostMood(amount: 30)  // おやつで気分アップ
        addDopamine(12)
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
        gachaCount += 1
        boostMood(amount: 20)  // ガチャで気分アップ
        addDopamine(10)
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
        gachaCount += 1
        boostMood(amount: 20)
        addDopamine(10)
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
        addDopamine(8)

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
        addDopamine(4)
        persistIfNeeded(force: true)
        return true
    }

    func calculateOfflineEarnings() -> Double {
        let now = Date()
        let elapsed = min(now.timeIntervalSince(lastActiveAt), 8 * 3600) // cap 8h
        guard elapsed > 1 else { return 0 }
        var offlineRate = baseRate * (1.0 + 0.15 * Double(kitchenLevel)) * catMultiplier * boxMultiplier * ingredientMultiplier
        if isSupporter {
            offlineRate *= 1.1
        }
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
        catMood = .happy
        moodEnergy = 100.0
        selectedCostume = "chef_hat"
        unlockedCostumes = Set(["chef_hat", "none"])
        gachaCount = 0
        treatCount = 0
        achievedIds = []
        miniGameHighScore = 0
        dopamineMeter = 0
        feverTickets = 0
        gems = 0
        isSupporter = false
        feverEndTime = .distantPast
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
        ud.set(selectedCostume, forKey: "selectedCostume")
        ud.set(Array(unlockedCostumes), forKey: "unlockedCostumes")
        ud.set(gachaCount, forKey: "gachaCount")
        ud.set(treatCount, forKey: "treatCount")
        ud.set(Array(achievedIds), forKey: "achievedIds")
        ud.set(miniGameHighScore, forKey: "miniGameHighScore")
        ud.set(dopamineMeter, forKey: "dopamineMeter")
        ud.set(feverTickets, forKey: "feverTickets")
        ud.set(gems, forKey: "gems")
        ud.set(isSupporter, forKey: "isSupporter")
        ud.set(firstLaunchDate.timeIntervalSince1970, forKey: "firstLaunchDate")
        ud.set(Array(claimedAnniversaries), forKey: "claimedAnniversaries")
        ud.set(trickPractice, forKey: "trickPractice")
        ud.set(Array(learnedTricks), forKey: "learnedTricks")
        needsPersist = false
        lastPersistAt = now
    }

    // MARK: - 気分更新

    func updateMood() {
        let hoursSinceLastActive = Date().timeIntervalSince(lastMoodChange) / 3600

        // 時間経過でエネルギー減少
        moodEnergy = max(0, moodEnergy - hoursSinceLastActive * 5)

        // エネルギーに応じて気分変化
        if moodEnergy < 20 {
            catMood = .hungry
        } else if moodEnergy < 40 {
            catMood = .sleepy
        } else if moodEnergy >= 80 {
            let moods: [CatMood] = [.happy, .playful, .loving]
            catMood = moods.randomElement() ?? .happy
        }

        lastMoodChange = Date()
    }

    func boostMood(amount: Double) {
        moodEnergy = min(100, moodEnergy + amount)
        if moodEnergy >= 90 {
            catMood = .excited
        } else if moodEnergy >= 60 {
            catMood = .happy
        }
        lastMoodChange = Date()
    }

    // MARK: - 実績チェック

    func checkAchievements() -> [Achievement] {
        var newAchievements: [Achievement] = []

        for achievement in Achievement.all {
            guard !achievedIds.contains(achievement.id) else { continue }

            var achieved = false
            switch achievement.id {
            case "pet_10": achieved = petCount >= 10
            case "pet_100": achieved = petCount >= 100
            case "pet_1000": achieved = petCount >= 1000
            case "gacha_first": achieved = gachaCount >= 1
            case "gacha_10": achieved = gachaCount >= 10
            case "rare_cat": achieved = unlockedCats.contains(where: { id in
                CatalogData.cats.first { $0.id == id }?.rarity == .rare ||
                CatalogData.cats.first { $0.id == id }?.rarity == .superRare ||
                CatalogData.cats.first { $0.id == id }?.rarity == .legendary
            })
            case "legendary": achieved = unlockedCats.contains(where: { id in
                CatalogData.cats.first { $0.id == id }?.rarity == .legendary
            })
            case "cats_5": achieved = unlockedCats.count >= 5
            case "cats_all": achieved = unlockedCats.count >= CatalogData.cats.count
            case "login_7": achieved = loginStreak >= 7
            case "login_30": achieved = loginStreak >= 30
            case "affinity_10": achieved = affinityLevel >= 10
            case "affinity_50": achieved = affinityLevel >= 50
            case "treat_first": achieved = treatCount >= 1
            case "treat_chururu": achieved = treatCount >= 10
            default: break
            }

            if achieved {
                achievedIds.insert(achievement.id)
                coins += achievement.reward
                newAchievements.append(achievement)
            }
        }

        if !newAchievements.isEmpty {
            persistIfNeeded(force: true)
        }

        return newAchievements
    }

    // MARK: - 記念日システム

    func checkAnniversary() -> Anniversary? {
        guard let anniversary = Anniversary.forDays(daysTogether),
              !claimedAnniversaries.contains(anniversary.days) else {
            return nil
        }
        return anniversary
    }

    func claimAnniversary(_ anniversary: Anniversary) {
        claimedAnniversaries.insert(anniversary.days)
        coins += anniversary.coinReward
        affinity += anniversary.affinityReward
        persistIfNeeded(force: true)
    }

    // MARK: - 特技システム

    func practiceTrick(_ trick: CatTrick) -> Bool {
        guard affinityLevel >= trick.affinityRequired else { return false }

        let current = trickPractice[trick.id] ?? 0
        trickPractice[trick.id] = current + 1

        if current + 1 >= trick.requiredPractice && !learnedTricks.contains(trick.id) {
            learnedTricks.insert(trick.id)
            coins += trick.coinReward
            boostMood(amount: 30)
        }

        addDopamine(4)
        persistIfNeeded(force: true)
        return true
    }

    func performTrick(_ trick: CatTrick) -> Bool {
        guard learnedTricks.contains(trick.id) else { return false }
        coins += trick.coinReward * 0.5
        affinity += 2
        boostMood(amount: 15)
        addDopamine(6)
        persistIfNeeded(force: true)
        return true
    }

    // MARK: - サプライズシステム

    func rollSurprise() -> SurpriseEvent? {
        guard Date().timeIntervalSince(lastSurpriseDate) > 60 else { return nil }  // 1分に1回まで

        if let surprise = SurpriseEvent.roll() {
            lastSurpriseDate = Date()
            pendingSurprise = surprise
            coins += surprise.coinReward
            boostMood(amount: 20)
            return surprise
        }
        return nil
    }

    func clearSurprise() {
        pendingSurprise = nil
    }

    // MARK: - ドーパミンフィーバー

    func addDopamine(_ amount: Double) {
        let adjusted = isFeverActive ? amount * 0.3 : amount
        dopamineMeter = min(100, dopamineMeter + max(0, adjusted))
    }

    func startFever(useTicket: Bool) -> Bool {
        guard !isFeverActive else { return false }

        if useTicket {
            guard feverTickets > 0 else { return false }
            feverTickets -= 1
        } else {
            guard isFeverReady else { return false }
        }

        dopamineMeter = 0
        feverEndTime = Date().addingTimeInterval(feverDuration)
        boostMood(amount: 40)
        persistIfNeeded(force: true)
        return true
    }

    // MARK: - サポート & ショップ

    func purchaseSupporterPack(_ pack: SupporterPack) {
        gems += pack.gems
        feverTickets += pack.tickets
        isSupporter = true
        addDopamine(10)
        persistIfNeeded(force: true)
    }

    func purchaseFeverExchange(_ exchange: FeverExchange) -> Bool {
        guard gems >= exchange.gemCost else { return false }
        gems -= exchange.gemCost
        feverTickets += exchange.tickets
        if exchange.dopamineBonus > 0 {
            addDopamine(exchange.dopamineBonus)
        }
        persistIfNeeded(force: true)
        return true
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
