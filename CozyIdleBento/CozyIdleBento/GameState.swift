import Foundation
import Observation

// MARK: - Game Constants
private enum GameConstants {
    // Rate calculation limits
    static let maxDynamicMultiplier: Double = 4.0
    static let affinityBonusCap: Double = 0.5
    static let affinityBonusDivisor: Double = 200.0
    
    // Timing intervals (seconds)
    static let surpriseCooldown: TimeInterval = 60
    static let dialogueRefreshInterval: TimeInterval = 30
    static let giftBoxCheckInterval: TimeInterval = 30
    static let luckyTimeCheckInterval: TimeInterval = 60
    static let tapChallengeCheckInterval: TimeInterval = 120
    static let luckyStreakResetThreshold: TimeInterval = 5
    
    // Probabilities
    static let giftBoxSpawnChance: Double = 0.10
    
    // Offline earnings
    static let maxOfflineHours: TimeInterval = 8 * 3600
    
    // Buffs
    static let buffDuration: TimeInterval = 10
    static let buffMultiplier: Double = 1.5
    static let supporterMultiplier: Double = 1.1
}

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

    var lastMiniGamePlayedAt: Date {
        didSet { markDirty() }
    }

    var miniGameCooldownRemaining: Int {
        max(0, Int(Self.miniGameCooldown - Date().timeIntervalSince(lastMiniGamePlayedAt)))
    }

    var canPlayMiniGame: Bool {
        miniGameCooldownRemaining == 0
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

    var processedStoreTransactionIDs: Set<String> {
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

    // MARK: - コンボシステム
    var currentCombo: Int = 0
    var maxCombo: Int {
        didSet { markDirty() }
    }
    var lastComboTime: Date = .distantPast
    var comboMilestoneReached: Int?  // UIで表示用

    var comboMultiplier: Double {
        ComboConfig.multiplier(for: currentCombo)
    }

    var isComboActive: Bool {
        Date().timeIntervalSince(lastComboTime) < ComboConfig.comboDecayTime
    }

    // MARK: - デイリーミッション
    var dailyMissions: [DailyMission] {
        didSet { markDirty() }
    }
    var lastMissionDate: Date {
        didSet { markDirty() }
    }
    var dailyMissionCoinsCollected: Double = 0  // 今日のコイン獲得追跡用

    // MARK: - ラッキースピン
    var lastSpinDate: Date {
        didSet { markDirty() }
    }
    var totalSpins: Int {
        didSet { markDirty() }
    }

    var canFreeSpin: Bool {
        !Calendar.current.isDateInToday(lastSpinDate)
    }

    static let spinCostGems: Int = 5
    static let miniGameCooldown: TimeInterval = 45

    // MARK: - プレゼントボックス
    var pendingGiftBox: GiftBox?
    var lastGiftBoxTime: Date = .distantPast

    // MARK: - ラッキータイム
    var currentLuckyTime: LuckyTime?
    var lastLuckyTimeCheck: Date = .distantPast

    var isLuckyTimeActive: Bool {
        currentLuckyTime?.isActive ?? false
    }

    var luckyTimeMultiplier: Double {
        currentLuckyTime?.multiplier ?? 1.0
    }

    // MARK: - 猫のセリフコレクション
    var unlockedDialogues: Set<String> {
        didSet { markDirty() }
    }
    var lastDialogue: CollectibleDialogue?
    var lastDialogueTime: Date = .distantPast

    // MARK: - 猫占いシステム
    var lastFortuneDate: Date {
        didSet { markDirty() }
    }
    var todayFortune: CatFortune?

    var canViewFortune: Bool {
        !Calendar.current.isDateInToday(lastFortuneDate)
    }

    var fortuneMultiplier: Double {
        if let fortune = todayFortune,
           Calendar.current.isDateInToday(lastFortuneDate) {
            return fortune.bonusMultiplier
        }
        return 1.0
    }

    // MARK: - タップチャレンジシステム
    var currentTapChallenge: TapChallenge?
    var lastTapChallengeCheck: Date = .distantPast
    var tapChallengeWins: Int {
        didSet { markDirty() }
    }

    // MARK: - 隠し実績システム
    var unlockedHiddenAchievements: Set<String> {
        didSet { markDirty() }
    }
    var totalCoinsEarned: Double {
        didSet { markDirty() }
    }
    var treasureFindsCount: Int {
        didSet { markDirty() }
    }
    var tapsInLastSecond: [Date] = []

    // MARK: - お宝スポットシステム
    var lastTreasureSpotFinds: [String: Date] {
        didSet { markDirty() }
    }

    // ログインストリーク倍率
    var loginStreakMultiplier: Double {
        LoginStreakBonus.multiplier(for: loginStreak)
    }

    var loginStreakTitle: String? {
        LoginStreakBonus.title(for: loginStreak)
    }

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

    // MARK: - ✨ 新中毒性機能
    
    // ラッキーコイン連続回数
    var luckyCoinsToday: Int = 0
    var luckyStreak: Int = 0
    var lastLuckyCoinTime: Date = .distantPast
    var pendingLuckyCoinResult: LuckyCoinResult?
    
    // 時間経過報酬ボックス
    var timedRewardBoxes: [TimedRewardBox] = []
    var pendingTimedBoxReward: (coins: Int, gems: Int)?
    var lastTimedBoxCheck: Date = .distantPast
    
    // 今日の目標
    var dailyGoals: [DailyGoal] {
        didSet { markDirty() }
    }
    var lastDailyGoalDate: Date {
        didSet { markDirty() }
    }
    var dailyGoalsCompleteBonus: Bool {
        didSet { markDirty() }
    }
    
    // 猫の日記
    var catDiaryEntries: [CatDiaryEntry] {
        didSet { markDirty() }
    }
    var todayTapCount: Int {
        didSet { markDirty() }
    }
    var todayCoinsEarned: Int {
        didSet { markDirty() }
    }
    var todayTreatsGiven: Int {
        didSet { markDirty() }
    }
    var todayMaxCombo: Int {
        didSet { markDirty() }
    }
    var lastStatDate: Date {
        didSet { markDirty() }
    }
    var playStartTime: Date = Date()

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var lastTickAt: Date?
    @ObservationIgnored private var needsPersist = false
    @ObservationIgnored private var lastPersistAt: Date = .distantPast
    @ObservationIgnored private let persistInterval: TimeInterval = 15  // 10秒から15秒に延長
    @ObservationIgnored private var comboMilestoneLastRewardAt: [Int: Date] = [:]
    @ObservationIgnored private var coinProgressRemainder: Double = 0

    // Tap buff state (not persisted)
    var buffEndTime: Date = .distantPast
    var pendingOfflineEarnings: Double = 0

    var isBuffActive: Bool {
        Date() < buffEndTime
    }

    // ジェムブースト（課金誘導用の時短・加速）
    var gemBoostEndTime: Date = .distantPast
    var gemBoostMultiplier: Double = 1.0

    var isGemBoostActive: Bool {
        Date() < gemBoostEndTime
    }

    // MARK: - Rate Calculation

    private let baseRate: Double = 0.4
    private let levelRateBonus: Double = 0.12

    var catMultiplier: Double {
        CatalogData.cats.first { $0.id == selectedCat }?.multiplier ?? 1.0
    }

    var boxMultiplier: Double {
        CatalogData.boxes.first { $0.id == selectedBox }?.multiplier ?? 1.0
    }

    var ingredientMultiplier: Double {
        CatalogData.ingredients.first { $0.id == selectedIngredient }?.multiplier ?? 1.0
    }

    // MARK: - Rate Calculation Helpers
    
    /// 親密度による倍率（最大+50%）
    private var affinityRateMultiplier: Double {
        1.0 + min(affinity / GameConstants.affinityBonusDivisor, GameConstants.affinityBonusCap)
    }
    
    /// コスチュームによる倍率
    private var costumeRateMultiplier: Double {
        guard let costume = Costume.all.first(where: { $0.id == selectedCostume }) else {
            return 1.0
        }
        return 1.0 + costume.rateBonus
    }
    
    /// 一時バフによる倍率(おやつ/撫でる/ジェム)
    private var boostRateMultiplier: Double {
        if isTreatBoostActive {
            return treatBoostMultiplier
        } else if isBuffActive {
            return GameConstants.buffMultiplier
        } else if isGemBoostActive {
            return gemBoostMultiplier
        }
        return 1.0
    }
    
    /// コンボによる倍率
    private var comboRateMultiplier: Double {
        guard isComboActive && currentCombo > 0 else { return 1.0 }
        return comboMultiplier
    }
    
    /// ラッキータイムによる倍率
    private var luckyTimeRateMultiplier: Double {
        isLuckyTimeActive ? luckyTimeMultiplier : 1.0
    }
    
    /// フィーバーによる倍率
    private var feverRateMultiplier: Double {
        isFeverActive ? feverMultiplier : 1.0
    }

    var currentRate: Double {
        // RateCalculatorに委譲
        RateCalculator.calculateCurrentRate(
            kitchenLevel: kitchenLevel,
            catMultiplier: catMultiplier,
            boxMultiplier: boxMultiplier,
            ingredientMultiplier: ingredientMultiplier,
            affinity: affinity,
            catMoodModifier: catMood.rateModifier,
            costumeBonus: (costumeRateMultiplier - 1.0),
            isSupporter: isSupporter,
            boostMultiplier: boostRateMultiplier,
            feverMultiplier: feverRateMultiplier,
            comboMultiplier: comboRateMultiplier,
            loginStreakMultiplier: loginStreakMultiplier,
            luckyTimeMultiplier: luckyTimeRateMultiplier,
            fortuneMultiplier: fortuneMultiplier
        )
    }

    var affinityLevel: Int {
        Int(affinity / 10) // 10ポイントで1レベル
    }

    var nextAffinityThreshold: Double {
        Double((affinityLevel + 1) * 10)
    }

    var upgradeCost: Double {
        RateCalculator.calculateUpgradeCost(kitchenLevel: kitchenLevel)
    }

    var upgradeGemCost: Int {
        RateCalculator.calculateUpgradeGemCost(coins: coins, upgradeCost: upgradeCost)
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
        let miniGameTs = ud.double(forKey: "lastMiniGamePlayedAt")
        self.lastMiniGamePlayedAt = miniGameTs > 0 ? Date(timeIntervalSince1970: miniGameTs) : .distantPast

        // ドーパミン & サポート
        self.dopamineMeter = max(0, ud.double(forKey: "dopamineMeter"))
        self.feverTickets = max(0, ud.integer(forKey: "feverTickets"))
        self.gems = max(0, ud.integer(forKey: "gems"))
        self.isSupporter = ud.bool(forKey: "isSupporter")
        self.processedStoreTransactionIDs = Set(ud.stringArray(forKey: "processedStoreTransactionIDs") ?? [])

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

        // コンボシステム
        self.maxCombo = max(0, ud.integer(forKey: "maxCombo"))

        // デイリーミッション - まず一時変数で読み込み
        let missionTs = ud.double(forKey: "lastMissionDate")
        let tempLastMissionDate = missionTs > 0 ? Date(timeIntervalSince1970: missionTs) : Date.distantPast
        self.lastMissionDate = tempLastMissionDate

        if let missionData = ud.data(forKey: "dailyMissions"),
           let missions = try? JSONDecoder().decode([DailyMission].self, from: missionData),
           Calendar.current.isDateInToday(tempLastMissionDate) {
            self.dailyMissions = missions
        } else {
            // 新しい日なのでミッション生成
            self.dailyMissions = DailyMission.generateDaily(seed: Date())
            self.lastMissionDate = Date()
        }

        // ラッキースピン
        let spinTs = ud.double(forKey: "lastSpinDate")
        self.lastSpinDate = spinTs > 0 ? Date(timeIntervalSince1970: spinTs) : .distantPast
        self.totalSpins = max(0, ud.integer(forKey: "totalSpins"))

        // 猫のセリフコレクション
        let dialogueArray = ud.stringArray(forKey: "unlockedDialogues") ?? []
        self.unlockedDialogues = Set(dialogueArray)

        // 猫占い
        let fortuneTs = ud.double(forKey: "lastFortuneDate")
        self.lastFortuneDate = fortuneTs > 0 ? Date(timeIntervalSince1970: fortuneTs) : .distantPast

        // タップチャレンジ
        self.tapChallengeWins = max(0, ud.integer(forKey: "tapChallengeWins"))

        // 隠し実績
        let hiddenArray = ud.stringArray(forKey: "unlockedHiddenAchievements") ?? []
        self.unlockedHiddenAchievements = Set(hiddenArray)
        self.totalCoinsEarned = max(0, ud.double(forKey: "totalCoinsEarned"))
        self.treasureFindsCount = max(0, ud.integer(forKey: "treasureFindsCount"))

        // お宝スポット
        if let spotDict = ud.dictionary(forKey: "lastTreasureSpotFinds") as? [String: Double] {
            var finds: [String: Date] = [:]
            for (key, ts) in spotDict {
                finds[key] = Date(timeIntervalSince1970: ts)
            }
            self.lastTreasureSpotFinds = finds
        } else {
            self.lastTreasureSpotFinds = [:]
        }
        
        // ✨ 新中毒性機能の初期化
        
        // 今日の目標
        let goalTs = ud.double(forKey: "lastDailyGoalDate")
        let tempGoalDate = goalTs > 0 ? Date(timeIntervalSince1970: goalTs) : Date.distantPast
        self.lastDailyGoalDate = tempGoalDate
        self.dailyGoalsCompleteBonus = ud.bool(forKey: "dailyGoalsCompleteBonus")
        
        if let goalData = ud.data(forKey: "dailyGoals"),
           let goals = try? JSONDecoder().decode([DailyGoal].self, from: goalData),
           Calendar.current.isDateInToday(tempGoalDate) {
            self.dailyGoals = goals
        } else {
            // 新しい日なので目標生成
            self.dailyGoals = DailyGoal.generateDaily(seed: Date())
            self.lastDailyGoalDate = Date()
            self.dailyGoalsCompleteBonus = false
        }
        
        // 時間経過報酬ボックス
        if let boxData = ud.data(forKey: "timedRewardBoxes"),
           let boxes = try? JSONDecoder().decode([TimedRewardBox].self, from: boxData) {
            self.timedRewardBoxes = boxes
        } else {
            self.timedRewardBoxes = TimedRewardBox.initializeAll()
        }
        
        // 猫の日記
        if let diaryData = ud.data(forKey: "catDiaryEntries"),
           let entries = try? JSONDecoder().decode([CatDiaryEntry].self, from: diaryData) {
            self.catDiaryEntries = entries
        } else {
            self.catDiaryEntries = []
        }

        // 観測対象プロパティは self 利用前に初期値を入れる
        self.todayTapCount = 0
        self.todayCoinsEarned = 0
        self.todayTreatsGiven = 0
        self.todayMaxCombo = 0
        let lastStatTimestamp = ud.double(forKey: "lastStatDate")
        self.lastStatDate = lastStatTimestamp > 0
            ? Date(timeIntervalSince1970: lastStatTimestamp)
            : .distantPast
        
        // 今日の統計（日付が変わったらリセット）
        if lastStatTimestamp > 0, Calendar.current.isDateInToday(self.lastStatDate) {
            self.todayTapCount = ud.integer(forKey: "todayTapCount")
            self.todayCoinsEarned = ud.integer(forKey: "todayCoinsEarned")
            self.todayTreatsGiven = ud.integer(forKey: "todayTreatsGiven")
            self.todayMaxCombo = ud.integer(forKey: "todayMaxCombo")
        } else {
            // 日付が変わった場合、昨日の日記を生成して統計リセット
            if lastStatTimestamp > 0 {
                let stats = CatDiaryEntry.DayStats(
                    taps: ud.integer(forKey: "todayTapCount"),
                    coinsEarned: ud.integer(forKey: "todayCoinsEarned"),
                    treatsGiven: ud.integer(forKey: "todayTreatsGiven"),
                    maxCombo: ud.integer(forKey: "todayMaxCombo"),
                    playTimeMinutes: 0
                )
                if stats.taps > 0
                    || stats.coinsEarned > 0
                    || stats.treatsGiven > 0
                    || stats.maxCombo > 0 {
                    let entry = CatDiaryEntry.generate(stats: stats)
                    self.catDiaryEntries.insert(entry, at: 0)
                    // 最大30日分を保持
                    if self.catDiaryEntries.count > CatDiary.maxEntries {
                        self.catDiaryEntries = Array(self.catDiaryEntries.prefix(CatDiary.maxEntries))
                    }
                }
            }
            self.todayTapCount = 0
            self.todayCoinsEarned = 0
            self.todayTreatsGiven = 0
            self.todayMaxCombo = 0
            self.lastStatDate = Date()
        }
        
        self.playStartTime = Date()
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
        // 日次状態の更新（1日1回のみ）
        refreshDailyStateIfNeeded()
        
        // プレイ時間の更新（絶対値で設定）
        updateDailyGoalProgress(.playTime, amount: todayPlayTimeMinutes, isAbsolute: true)
        
        // コイン獲得（メイン処理）
        let earned = currentRate * delta
        applyCoinEarnings(earned)
        
        // コンボタイムアウトチェック（軽量）
        resetComboIfNeeded()
        
        // 以下の処理は頻度を下げて実行
        let tickCount = Int(now.timeIntervalSince1970) % 30
        
        // プレゼントボックス（30秒に1回）
        if tickCount == 0 {
            checkGiftBoxSpawn()
        }
        clearExpiredGiftBox()
        
        // ラッキータイム（60秒に1回）
        if tickCount == 0 || tickCount == 30 {
            checkLuckyTime()
        }
        
        // タップチャレンジ（120秒に1回）
        if tickCount == 0 {
            checkTapChallenge()
        }
    }

    private var now: Date {
        Date()
    }

    private func applyCoinEarnings(_ amount: Double) {
        earnCoins(amount, countTowardMission: true)
    }

    func earnCoins(_ amount: Double, countTowardMission: Bool = false) {
        guard amount > 0 else { return }
        refreshDailyStateIfNeeded()
        coins += amount
        trackCoinsEarned(amount)

        if countTowardMission {
            dailyMissionCoinsCollected += amount
            updateMissionProgress(.collectCoins, value: Int(dailyMissionCoinsCollected), isAbsolute: true)
        }
    }

    func activateBuff() {
        buffEndTime = Date().addingTimeInterval(GameConstants.buffDuration)
    }

    // MARK: - ジェム時短・加速

    func purchaseTimeSkip(_ offer: TimeSkipOffer) -> Double? {
        guard gems >= offer.gemCost else { return nil }
        gems -= offer.gemCost
        let earned = currentRate * offer.seconds
        applyCoinEarnings(earned)
        addDopamine(5)
        persistIfNeeded(force: true)
        return earned
    }

    func purchaseGemBoost(_ offer: GemBoostOffer) -> Bool {
        guard gems >= offer.gemCost else { return false }
        gems -= offer.gemCost
        let now = Date()
        let base = max(now, gemBoostEndTime)
        gemBoostMultiplier = max(gemBoostMultiplier, offer.multiplier)
        gemBoostEndTime = base.addingTimeInterval(offer.duration)
        addDopamine(6)
        persistIfNeeded(force: true)
        return true
    }

    // MARK: - 猫との触れ合い

    /// 猫を撫でた時に呼ばれる
    func petCat() {
        petCount += 1
        recordTap()
        // 撫でるごとに親密度+0.5
        affinity += 0.5
        addDopamine(0.6)
        // ミッション進捗
        updateMissionProgress(.petCat)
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
        recordTreatUsed()
        boostMood(amount: 30)  // おやつで気分アップ
        addDopamine(12)
        updateMissionProgress(.useTreat)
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
        recordGacha()
        boostMood(amount: 20)  // ガチャで気分アップ
        addDopamine(10)
        updateMissionProgress(.pullGacha)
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
        recordGacha()
        boostMood(amount: 20)
        addDopamine(10)
        updateMissionProgress(.pullGacha)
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
        earnCoins(reward.coins)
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
        updateMissionProgress(.upgradeKitchen)
        persistIfNeeded(force: true)
        return true
    }

    func purchaseUpgradeWithGems() -> Bool {
        let targetCost = upgradeCost.rounded(.up)
        let missing = max(0, targetCost - coins)
        let gemCost = upgradeGemCost
        guard missing > 0, gemCost > 0, gems >= gemCost else { return false }
        gems -= gemCost
        coins = max(0, coins - targetCost)
        kitchenLevel += 1
        addDopamine(6)
        updateMissionProgress(.upgradeKitchen)
        persistIfNeeded(force: true)
        return true
    }

    func calculateOfflineEarnings() -> Double {
        let now = Date()
        refreshDailyStateIfNeeded(now: now)
        let elapsed = min(now.timeIntervalSince(lastActiveAt), GameConstants.maxOfflineHours)
        guard elapsed > 1 else { return 0 }
        
        // RateCalculatorに委譲
        let earned = RateCalculator.calculateOfflineEarnings(
            elapsed: elapsed,
            kitchenLevel: kitchenLevel,
            catMultiplier: catMultiplier,
            boxMultiplier: boxMultiplier,
            ingredientMultiplier: ingredientMultiplier,
            isSupporter: isSupporter
        )
        
        earnCoins(earned, countTowardMission: true)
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
        gemBoostEndTime = .distantPast
        gemBoostMultiplier = 1.0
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
        lastMiniGamePlayedAt = .distantPast
        dopamineMeter = 0
        feverTickets = 0
        gems = 0
        isSupporter = false
        processedStoreTransactionIDs = []
        feverEndTime = .distantPast
        firstLaunchDate = Date()
        claimedAnniversaries = []
        trickPractice = [:]
        learnedTricks = []
        lastSurpriseDate = .distantPast
        pendingSurprise = nil

        // コンボ・ミッション・スピン
        currentCombo = 0
        maxCombo = 0
        lastComboTime = .distantPast
        comboMilestoneReached = nil
        comboMilestoneLastRewardAt = [:]
        dailyMissions = DailyMission.generateDaily(seed: Date())
        lastMissionDate = Date()
        dailyMissionCoinsCollected = 0
        lastSpinDate = .distantPast
        totalSpins = 0
        timedRewardBoxes = TimedRewardBox.initializeAll()
        pendingTimedBoxReward = nil
        lastTimedBoxCheck = .distantPast

        // 追加機能
        pendingGiftBox = nil
        lastGiftBoxTime = .distantPast
        currentLuckyTime = nil
        lastLuckyTimeCheck = .distantPast
        luckyCoinsToday = 0
        luckyStreak = 0
        lastLuckyCoinTime = .distantPast
        pendingLuckyCoinResult = nil
        unlockedDialogues = []
        lastDialogue = nil
        lastDialogueTime = .distantPast

        // 新機能
        lastFortuneDate = .distantPast
        todayFortune = nil
        currentTapChallenge = nil
        lastTapChallengeCheck = .distantPast
        tapChallengeWins = 0
        unlockedHiddenAchievements = []
        totalCoinsEarned = 0
        treasureFindsCount = 0
        tapsInLastSecond = []
        lastTreasureSpotFinds = [:]
        dailyGoals = DailyGoal.generateDaily(seed: Date())
        lastDailyGoalDate = Date()
        dailyGoalsCompleteBonus = false
        catDiaryEntries = []
        todayTapCount = 0
        todayCoinsEarned = 0
        todayTreatsGiven = 0
        todayMaxCombo = 0
        lastStatDate = Date()
        playStartTime = Date()
        coinProgressRemainder = 0

        persistIfNeeded(force: true)
    }

    // MARK: - Persistence

    private func markDirty() {
        needsPersist = true
    }

    private func refreshDailyStateIfNeeded(now: Date = Date()) {
        let calendar = Calendar.current

        if !calendar.isDate(lastMissionDate, inSameDayAs: now) {
            dailyMissions = DailyMission.generateDaily(seed: now)
            lastMissionDate = now
            dailyMissionCoinsCollected = 0
        }

        if !calendar.isDate(lastDailyGoalDate, inSameDayAs: now) {
            dailyGoals = DailyGoal.generateDaily(seed: now)
            lastDailyGoalDate = now
            dailyGoalsCompleteBonus = false
        }

        if !calendar.isDate(lastStatDate, inSameDayAs: now) {
            appendCatDiaryEntryIfNeeded(playTimeMinutes: todayPlayTimeMinutes)
            todayTapCount = 0
            todayCoinsEarned = 0
            todayTreatsGiven = 0
            todayMaxCombo = 0
            lastStatDate = now
            playStartTime = now
            coinProgressRemainder = 0
        }
    }

    private func appendCatDiaryEntryIfNeeded(playTimeMinutes: Int) {
        let stats = CatDiaryEntry.DayStats(
            taps: todayTapCount,
            coinsEarned: todayCoinsEarned,
            treatsGiven: todayTreatsGiven,
            maxCombo: todayMaxCombo,
            playTimeMinutes: playTimeMinutes
        )

        guard stats.taps > 0
            || stats.coinsEarned > 0
            || stats.treatsGiven > 0
            || stats.maxCombo > 0
            || stats.playTimeMinutes > 0 else {
            return
        }

        let entry = CatDiaryEntry.generate(stats: stats)
        catDiaryEntries.insert(entry, at: 0)
        if catDiaryEntries.count > CatDiary.maxEntries {
            catDiaryEntries = Array(catDiaryEntries.prefix(CatDiary.maxEntries))
        }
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
        ud.set(lastMiniGamePlayedAt.timeIntervalSince1970, forKey: "lastMiniGamePlayedAt")
        ud.set(dopamineMeter, forKey: "dopamineMeter")
        ud.set(feverTickets, forKey: "feverTickets")
        ud.set(gems, forKey: "gems")
        ud.set(isSupporter, forKey: "isSupporter")
        ud.set(Array(processedStoreTransactionIDs), forKey: "processedStoreTransactionIDs")
        ud.set(firstLaunchDate.timeIntervalSince1970, forKey: "firstLaunchDate")
        ud.set(Array(claimedAnniversaries), forKey: "claimedAnniversaries")
        ud.set(trickPractice, forKey: "trickPractice")
        ud.set(Array(learnedTricks), forKey: "learnedTricks")

        // コンボ
        ud.set(maxCombo, forKey: "maxCombo")

        // デイリーミッション
        ud.set(lastMissionDate.timeIntervalSince1970, forKey: "lastMissionDate")
        if let missionData = try? JSONEncoder().encode(dailyMissions) {
            ud.set(missionData, forKey: "dailyMissions")
        }

        // ラッキースピン
        ud.set(lastSpinDate.timeIntervalSince1970, forKey: "lastSpinDate")
        ud.set(totalSpins, forKey: "totalSpins")

        // セリフコレクション
        ud.set(Array(unlockedDialogues), forKey: "unlockedDialogues")

        // 猫占い
        ud.set(lastFortuneDate.timeIntervalSince1970, forKey: "lastFortuneDate")

        // タップチャレンジ
        ud.set(tapChallengeWins, forKey: "tapChallengeWins")

        // 隠し実績
        ud.set(Array(unlockedHiddenAchievements), forKey: "unlockedHiddenAchievements")
        ud.set(totalCoinsEarned, forKey: "totalCoinsEarned")
        ud.set(treasureFindsCount, forKey: "treasureFindsCount")

        // お宝スポット (DateをDoubleに変換)
        var spotDict: [String: Double] = [:]
        for (key, date) in lastTreasureSpotFinds {
            spotDict[key] = date.timeIntervalSince1970
        }
        ud.set(spotDict, forKey: "lastTreasureSpotFinds")
        
        // ✨ 新中毒性機能
        
        // 今日の目標
        ud.set(lastDailyGoalDate.timeIntervalSince1970, forKey: "lastDailyGoalDate")
        ud.set(dailyGoalsCompleteBonus, forKey: "dailyGoalsCompleteBonus")
        if let goalData = try? JSONEncoder().encode(dailyGoals) {
            ud.set(goalData, forKey: "dailyGoals")
        }
        
        // 時間経過報酬ボックス
        if let boxData = try? JSONEncoder().encode(timedRewardBoxes) {
            ud.set(boxData, forKey: "timedRewardBoxes")
        }
        
        // 猫の日記
        if let diaryData = try? JSONEncoder().encode(catDiaryEntries) {
            ud.set(diaryData, forKey: "catDiaryEntries")
        }
        
        // 今日の統計
        ud.set(todayTapCount, forKey: "todayTapCount")
        ud.set(todayCoinsEarned, forKey: "todayCoinsEarned")
        ud.set(todayTreatsGiven, forKey: "todayTreatsGiven")
        ud.set(todayMaxCombo, forKey: "todayMaxCombo")
        ud.set(lastStatDate.timeIntervalSince1970, forKey: "lastStatDate")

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
                earnCoins(achievement.reward)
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
        earnCoins(anniversary.coinReward)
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
            earnCoins(trick.coinReward)
            boostMood(amount: 30)
        }

        addDopamine(4)
        persistIfNeeded(force: true)
        return true
    }

    func performTrick(_ trick: CatTrick) -> Bool {
        guard learnedTricks.contains(trick.id) else { return false }
        earnCoins(trick.coinReward * 0.5)
        affinity += 2
        boostMood(amount: 15)
        addDopamine(6)
        persistIfNeeded(force: true)
        return true
    }

    // MARK: - サプライズシステム

    func rollSurprise() -> SurpriseEvent? {
        guard Date().timeIntervalSince(lastSurpriseDate) > GameConstants.surpriseCooldown else { return nil }

        if let surprise = SurpriseEvent.roll() {
            lastSurpriseDate = Date()
            pendingSurprise = surprise
            earnCoins(surprise.coinReward)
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
        updateMissionProgress(.activateFever)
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

    @discardableResult
    func applyStorePurchase(productId: String, transactionId: UInt64) -> Bool {
        guard let pack = SupporterPack.pack(forProductID: productId) else { return false }
        let transactionKey = String(transactionId)
        guard !processedStoreTransactionIDs.contains(transactionKey) else { return false }

        processedStoreTransactionIDs.insert(transactionKey)
        purchaseSupporterPack(pack)
        return true
    }

    func hasProcessedStoreTransaction(_ transactionId: UInt64) -> Bool {
        processedStoreTransactionIDs.contains(String(transactionId))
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

    // MARK: - コンボシステム

    /// タップ時にコンボを加算
    func incrementCombo() {
        let now = Date()
        if now.timeIntervalSince(lastComboTime) > ComboConfig.comboDecayTime {
            // コンボが途切れた
            currentCombo = 0
        }

        currentCombo = min(currentCombo + 1, ComboConfig.maxCombo)
        lastComboTime = now

        // 最大コンボ更新
        if currentCombo > maxCombo {
            maxCombo = currentCombo
        }

        // マイルストーン報酬
        if let reward = ComboConfig.milestoneReward(for: currentCombo) {
            let lastAwardedAt = comboMilestoneLastRewardAt[currentCombo] ?? .distantPast
            if now.timeIntervalSince(lastAwardedAt) >= ComboConfig.milestoneRewardCooldown {
                comboMilestoneLastRewardAt[currentCombo] = now
                earnCoins(reward.coins)
                addDopamine(reward.dopamine)
                comboMilestoneReached = currentCombo
            }
        }

        // コンボでドーパミン微増
        if currentCombo % 5 == 0 {
            addDopamine(1)
        }

        // ミッション進捗
        updateMissionProgress(.tapCombo, value: currentCombo, isAbsolute: true)
        recordCombo(currentCombo)
    }

    /// コンボリセット（タイムアウト時）
    func resetComboIfNeeded() {
        if !isComboActive && currentCombo > 0 {
            currentCombo = 0
            comboMilestoneReached = nil
        }
    }

    // MARK: - デイリーミッションシステム

    /// ミッション進捗を更新
    func updateMissionProgress(_ type: MissionType, value: Int = 1, isAbsolute: Bool = false) {
        refreshDailyStateIfNeeded()

        var changed = false

        for i in dailyMissions.indices {
            if dailyMissions[i].type == type
                && dailyMissions[i].progress >= 0
                && !dailyMissions[i].isCompleted {
                if isAbsolute {
                    let newProgress = max(dailyMissions[i].progress, value)
                    changed = changed || (newProgress != dailyMissions[i].progress)
                    dailyMissions[i].progress = newProgress
                } else {
                    changed = true
                    dailyMissions[i].progress += value
                }
            }
        }

        if changed {
            markDirty()
        }
    }

    /// ミッション報酬を受け取る
    func claimMissionReward(missionId: String) -> Int? {
        refreshDailyStateIfNeeded()
        guard let index = dailyMissions.firstIndex(where: { $0.id == missionId }),
              dailyMissions[index].isCompleted else {
            return nil
        }

        let reward = dailyMissions[index].gemReward
        gems += reward
        addDopamine(Double(reward) * 2)

        // 報酬受取済みマーク（進捗をマイナスにする特殊値）
        dailyMissions[index].progress = -999

        persistIfNeeded(force: true)
        return reward
    }

    /// ミッションが報酬受取可能か
    func canClaimMission(_ missionId: String) -> Bool {
        guard let mission = dailyMissions.first(where: { $0.id == missionId }) else { return false }
        return mission.isCompleted && mission.progress >= 0
    }

    /// 全ミッション完了ボーナス
    var allMissionsCompleted: Bool {
        dailyMissions.allSatisfy { $0.isCompleted || $0.progress < 0 }
    }

    // MARK: - ラッキースピン

    /// 無料スピンを回す
    func spinFree() -> SpinReward? {
        guard canFreeSpin else { return nil }
        lastSpinDate = Date()
        totalSpins += 1
        let reward = SpinReward.roll()
        applySpinReward(reward)
        addDopamine(8)
        persistIfNeeded(force: true)
        return reward
    }

    /// ジェムでスピン
    func spinWithGems() -> SpinReward? {
        guard gems >= GameState.spinCostGems else { return nil }
        gems -= GameState.spinCostGems
        totalSpins += 1
        let reward = SpinReward.roll()
        applySpinReward(reward)
        addDopamine(10)
        persistIfNeeded(force: true)
        return reward
    }

    private func applySpinReward(_ reward: SpinReward) {
        switch reward {
        case .coins50: earnCoins(50)
        case .coins100: earnCoins(100)
        case .coins200: earnCoins(200)
        case .coins500: earnCoins(500)
        case .gem1: gems += 1
        case .gem3: gems += 3
        case .gem5: gems += 5
        case .feverTicket: feverTickets += 1
        case .jackpot:
            earnCoins(1000)
            gems += 10
        }
    }

    // MARK: - プレゼントボックス

    /// プレゼントボックスの発生チェック（tick内で呼ぶ）
    func checkGiftBoxSpawn() {
        // 30秒に1回チェック
        guard Date().timeIntervalSince(lastGiftBoxTime) > GameConstants.giftBoxCheckInterval else { return }
        guard pendingGiftBox == nil else { return }

        // 10%でスポーン
        if Double.random(in: 0...1) < GameConstants.giftBoxSpawnChance {
            let screenWidth: CGFloat = 350
            let screenHeight: CGFloat = 250
            let position = CGPoint(
                x: CGFloat.random(in: 50...(screenWidth - 50)),
                y: CGFloat.random(in: 50...(screenHeight - 50))
            )
            pendingGiftBox = GiftBox(
                type: GiftBoxType.random(),
                position: position,
                createdAt: Date()
            )
            lastGiftBoxTime = Date()
        }
    }

    /// プレゼントボックスを開ける
    func openGiftBox() -> (coins: Int, gems: Int)? {
        guard let box = pendingGiftBox, !box.isExpired else {
            pendingGiftBox = nil
            return nil
        }

        let coinReward = Int.random(in: box.type.coinReward)
        let gemReward = Double.random(in: 0...1) < box.type.gemChance ? 1 : 0

        earnCoins(Double(coinReward))
        gems += gemReward
        addDopamine(Double(coinReward) / 10)

        pendingGiftBox = nil
        persistIfNeeded(force: true)

        return (coinReward, gemReward)
    }

    /// 期限切れボックスのクリア
    func clearExpiredGiftBox() {
        if pendingGiftBox?.isExpired == true {
            pendingGiftBox = nil
        }
    }

    // MARK: - ラッキータイム

    /// ラッキータイムのチェック（tick内で呼ぶ）
    func checkLuckyTime() {
        // すでにアクティブなら何もしない
        if isLuckyTimeActive { return }

        // 終了したらクリア
        if currentLuckyTime != nil && !isLuckyTimeActive {
            currentLuckyTime = nil
        }

        // 1分に1回チェック
        guard Date().timeIntervalSince(lastLuckyTimeCheck) > GameConstants.luckyTimeCheckInterval else { return }
        lastLuckyTimeCheck = Date()

        if LuckyTime.shouldTrigger() {
            currentLuckyTime = LuckyTime.generate()
            addDopamine(15)
        }
    }

    // MARK: - 猫のセリフ

    /// セリフを取得（一定間隔で更新）
    func getDialogue() -> CollectibleDialogue? {
        // 30秒に1回更新
        guard Date().timeIntervalSince(lastDialogueTime) > GameConstants.dialogueRefreshInterval else {
            return lastDialogue
        }

        let dialogue = CollectibleDialogueData.randomDialogue(
            affinity: affinity,
            streak: loginStreak,
            isCombo100: maxCombo >= 100,
            isFever: isFeverActive,
            isFirstMeet: daysTogether == 1
        )

        // 新しいセリフをアンロック
        if !unlockedDialogues.contains(dialogue.id) {
            unlockedDialogues.insert(dialogue.id)
            addDopamine(5)  // 新セリフ発見ボーナス
        }

        lastDialogue = dialogue
        lastDialogueTime = Date()

        return dialogue
    }

    /// コレクション進捗
    var dialogueCollectionProgress: (unlocked: Int, total: Int) {
        (unlockedDialogues.count, CollectibleDialogueData.all.count)
    }

    // MARK: - 猫占いシステム

    /// 今日の運勢を見る
    func viewFortune() -> CatFortune? {
        guard canViewFortune else {
            return todayFortune
        }

        let fortune = CatFortune.generate(for: Date())
        todayFortune = fortune
        lastFortuneDate = Date()
        addDopamine(10)
        persistIfNeeded(force: true)
        return fortune
    }

    // MARK: - タップチャレンジシステム

    /// チャレンジの発生チェック（tick内で呼ぶ）
    func checkTapChallenge() {
        // すでにチャレンジ中なら何もしない
        guard currentTapChallenge == nil else { return }

        // 2分に1回チェック
        guard Date().timeIntervalSince(lastTapChallengeCheck) > GameConstants.tapChallengeCheckInterval else { return }
        lastTapChallengeCheck = Date()

        if TapChallenge.shouldTrigger() {
            currentTapChallenge = TapChallenge.random()
        }
    }

    /// チャレンジを開始（期限切れチェック）
    func startTapChallenge() -> TapChallenge? {
        guard let challenge = currentTapChallenge, !challenge.isExpired else {
            currentTapChallenge = nil
            return nil
        }
        return challenge
    }

    /// チャレンジ完了
    func completeTapChallenge(taps: Int) -> (coins: Int, gems: Int)? {
        guard let challenge = currentTapChallenge else { return nil }

        if taps >= challenge.targetTaps {
            // 成功！
            earnCoins(Double(challenge.coinReward))
            gems += challenge.gemReward
            tapChallengeWins += 1
            addDopamine(20)
            currentTapChallenge = nil
            persistIfNeeded(force: true)
            return (challenge.coinReward, challenge.gemReward)
        } else {
            // 失敗
            currentTapChallenge = nil
            return nil
        }
    }

    /// チャレンジをキャンセル
    func cancelTapChallenge() {
        currentTapChallenge = nil
    }

    // MARK: - 隠し実績システム

    /// 隠し実績のチェック
    func checkHiddenAchievements() -> HiddenAchievement? {
        let hour = Calendar.current.component(.hour, from: Date())

        for achievement in HiddenAchievement.all {
            guard !unlockedHiddenAchievements.contains(achievement.id) else { continue }

            var unlocked = false

            switch achievement.id {
            case "secret_night_owl":
                unlocked = hour == 3
            case "secret_speed_demon":
                // 1秒以内のタップを記録
                let now = Date()
                tapsInLastSecond = tapsInLastSecond.filter { now.timeIntervalSince($0) < 1.0 }
                unlocked = tapsInLastSecond.count >= 10
            case "secret_patient":
                // 別途実装が必要（画面監視）
                unlocked = false
            case "secret_millionaire":
                unlocked = totalCoinsEarned >= 100_000
            case "secret_first_fever":
                unlocked = isFeverActive
            case "secret_lucky_7":
                unlocked = Int(coins) == 777
            case "secret_early_bird":
                unlocked = hour >= 5 && hour < 6
            case "secret_combo_master":
                unlocked = maxCombo >= 500
            case "secret_treasure_hunter":
                unlocked = treasureFindsCount >= 5
            case "secret_jackpot":
                // スピン結果で判定（別途呼び出し）
                unlocked = false
            default:
                break
            }

            if unlocked {
                unlockedHiddenAchievements.insert(achievement.id)
                earnCoins(achievement.coinReward)
                gems += achievement.gemReward
                addDopamine(30)
                persistIfNeeded(force: true)
                return achievement
            }
        }

        return nil
    }

    /// タップ記録（高速タッパー用）
    func recordTap() {
        let now = Date()
        tapsInLastSecond.append(now)
        tapsInLastSecond = tapsInLastSecond.filter { now.timeIntervalSince($0) < 1.0 }
        todayTapCount += 1
        updateDailyGoalProgress(.tap)
    }

    // MARK: - お宝スポットシステム

    /// お宝スポットをチェック
    func checkTreasureSpot(at relativePosition: CGPoint) -> (coins: Int, gems: Int)? {
        let now = Date()

        for spot in TreasureSpot.spots {
            // 範囲内かチェック
            let dx = relativePosition.x - spot.position.x
            let dy = relativePosition.y - spot.position.y
            let distance = sqrt(dx * dx + dy * dy)

            if distance <= spot.radius {
                // クールダウンチェック
                if let lastFind = lastTreasureSpotFinds[spot.id],
                   now.timeIntervalSince(lastFind) < spot.cooldown {
                    continue
                }

                // お宝発見！
                let coinReward = Int.random(in: spot.coinReward)
                let gemReward = Double.random(in: 0...1) < spot.gemChance ? 1 : 0

                earnCoins(Double(coinReward))
                gems += gemReward
                treasureFindsCount += 1
                lastTreasureSpotFinds[spot.id] = now
                addDopamine(15)
                persistIfNeeded(force: true)

                return (coinReward, gemReward)
            }
        }

        return nil
    }

    // MARK: - コイン獲得追跡

    /// コイン獲得時に呼ぶ（隠し実績用）
    func trackCoinsEarned(_ amount: Double) {
        guard amount > 0 else { return }
        totalCoinsEarned += amount

        coinProgressRemainder += amount
        let wholeCoins = Int(coinProgressRemainder)
        guard wholeCoins > 0 else { return }

        coinProgressRemainder -= Double(wholeCoins)
        recordCoinsEarned(wholeCoins)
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
            return LoginBonusReward(day: dayInCycle, coins: 500, affinity: 15, isSpecial: true, message: "ð 7日連続達成! ð")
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
        case .matatabi: return "ð¿"
        case .katsuobushi: return "ð"
        case .chururu: return "ð§´"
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

// MARK: - ✨ GameState 新中毒性機能 Extension

extension GameState {
    
    // MARK: - ラッキーコイン
    
    /// タップ時にラッキーコインを判定
    func checkLuckyCoin(baseEarning: Double) -> LuckyCoinResult? {
        guard LuckyCoinSystem.roll() else {
            // 外れた場合、5秒以上経過していればストリークリセット
            if Date().timeIntervalSince(lastLuckyCoinTime) > GameConstants.luckyStreakResetThreshold {
                luckyStreak = 0
            }
            return nil
        }
        
        // ラッキーコイン発生！
        luckyStreak += 1
        luckyCoinsToday += 1
        lastLuckyCoinTime = Date()
        
        let wasJackpot = luckyStreak >= 3
        let multiplier = LuckyCoinSystem.finalMultiplier(streak: luckyStreak)
        
        let result = LuckyCoinResult(
            baseCoins: baseEarning,
            multiplier: multiplier,
            streak: luckyStreak,
            wasJackpot: wasJackpot
        )
        
        // ジャックポット後はストリークリセット
        if wasJackpot {
            luckyStreak = 0
        }
        
        pendingLuckyCoinResult = result
        return result
    }
    
    /// ラッキーコイン結果をクリア
    func clearLuckyCoinResult() {
        pendingLuckyCoinResult = nil
    }
    
    // MARK: - 今日の目標
    
    /// 目標進捗を更新
    func updateDailyGoalProgress(_ type: DailyGoal.GoalType, amount: Int = 1, isAbsolute: Bool = false) {
        refreshDailyStateIfNeeded()
        var changed = false

        for i in 0..<dailyGoals.count {
            if dailyGoals[i].type == type && !dailyGoals[i].isClaimed {
                let newProgress: Int
                if isAbsolute {
                    newProgress = max(dailyGoals[i].progress, amount)
                } else if !dailyGoals[i].isCompleted {
                    newProgress = dailyGoals[i].progress + amount
                } else {
                    continue
                }

                if newProgress != dailyGoals[i].progress {
                    dailyGoals[i].progress = newProgress
                    changed = true
                }
            }
        }

        if changed {
            markDirty()
        }
    }
    
    /// 目標報酬を受け取る
    func claimDailyGoalReward(goalId: String) -> DailyGoal.GoalReward? {
        refreshDailyStateIfNeeded()
        guard let index = dailyGoals.firstIndex(where: { $0.id == goalId && $0.isCompleted && !$0.isClaimed }) else {
            return nil
        }
        
        let reward = dailyGoals[index].reward
        dailyGoals[index].isClaimed = true
        earnCoins(Double(reward.coins))
        gems += reward.gems
        addDopamine(reward.dopamine)
        
        // 全目標クリアボーナス
        if !dailyGoalsCompleteBonus && dailyGoals.allSatisfy({ $0.isCompleted }) {
            dailyGoalsCompleteBonus = true
            earnCoins(100)
            gems += 3
            addDopamine(15)
        }
        
        persistIfNeeded(force: true)
        return reward
    }
    
    /// 全目標達成ボーナスが受け取り可能か
    var canClaimDailyGoalsBonus: Bool {
        !dailyGoalsCompleteBonus && dailyGoals.allSatisfy({ $0.isCompleted })
    }
    
    // MARK: - 時間経過報酬ボックス
    
    /// 準備完了のボックスがあるか
    var hasReadyTimedBox: Bool {
        timedRewardBoxes.contains { $0.isReady && !$0.isCollected }
    }
    
    /// 準備完了ボックスの数
    var readyTimedBoxCount: Int {
        timedRewardBoxes.filter { $0.isReady && !$0.isCollected }.count
    }
    
    /// ボックスを収集
    func collectTimedBox(_ boxId: String) -> (coins: Int, gems: Int)? {
        guard let index = timedRewardBoxes.firstIndex(where: { $0.id == boxId && $0.isReady && !$0.isCollected }) else {
            return nil
        }
        
        let reward = timedRewardBoxes[index].collect()
        earnCoins(Double(reward.coins))
        gems += reward.gems
        
        // 次のカウントダウンを開始（startTimeをリセット）
        timedRewardBoxes[index].startTime = Date()
        
        addDopamine(5)
        persistIfNeeded(force: true)
        
        return reward
    }
    
    // MARK: - タップ統計更新
    
    /// コイン獲得を記録
    func recordCoinsEarned(_ amount: Int) {
        guard amount > 0 else { return }
        todayCoinsEarned += amount
        updateDailyGoalProgress(.earnCoins, amount: amount)
    }
    
    /// おやつ使用を記録
    func recordTreatUsed() {
        todayTreatsGiven += 1
        updateDailyGoalProgress(.useTreat)
    }
    
    /// コンボを記録
    func recordCombo(_ combo: Int) {
        if combo > todayMaxCombo {
            todayMaxCombo = combo
        }
        updateDailyGoalProgress(.combo, amount: combo, isAbsolute: true)
    }
    
    /// ガチャを記録
    func recordGacha() {
        updateDailyGoalProgress(.gacha)
    }
    
    /// プレイ時間を取得（分）
    var todayPlayTimeMinutes: Int {
        Int(Date().timeIntervalSince(playStartTime) / 60)
    }
}
