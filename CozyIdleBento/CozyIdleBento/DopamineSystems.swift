import Foundation

// MARK: - サプライズ演出システム

enum SurpriseEvent: String, CaseIterable {
    case heartRain = "heart_rain"          // ハートの雨
    case rainbowCat = "rainbow_cat"        // 虹色に光る
    case butterflies = "butterflies"       // 蝶々が舞う
    case sparkleExplosion = "sparkle"      // キラキラ爆発
    case goldenFish = "golden_fish"        // 金魚が泳ぐ
    case sleepyYawn = "yawn"               // 可愛いあくび
    case happyDance = "dance"              // ダンス
    case loveLetter = "love_letter"        // ラブレター

    var emoji: String {
        switch self {
        case .heartRain: return "â¤ï¸"
        case .rainbowCat: return "ð"
        case .butterflies: return "ð¦"
        case .sparkleExplosion: return "â¨"
        case .goldenFish: return "ð "
        case .sleepyYawn: return "ð¥±"
        case .happyDance: return "ð"
        case .loveLetter: return "ð"
        }
    }

    var message: String {
        switch self {
        case .heartRain: return "猫がご主人様を想ってハートを飛ばしたにゃ！"
        case .rainbowCat: return "猫が虹色に輝いているにゃ！奇跡だにゃ！"
        case .butterflies: return "蝶々さんが遊びに来たにゃ〜"
        case .sparkleExplosion: return "キラキラ〜！幸せが溢れてるにゃ！"
        case .goldenFish: return "金魚さん発見にゃ！いいことあるにゃ！"
        case .sleepyYawn: return "ふわぁ〜...大きなあくびにゃ..."
        case .happyDance: return "嬉しくてダンスしちゃうにゃ〜âª"
        case .loveLetter: return "ご主人様にラブレターにゃâ¤ï¸"
        }
    }

    var rarity: Rarity {
        switch self {
        case .heartRain, .sleepyYawn: return .common
        case .butterflies, .sparkleExplosion, .happyDance: return .rare
        case .goldenFish, .loveLetter: return .superRare
        case .rainbowCat: return .legendary
        }
    }

    var coinReward: Double {
        switch rarity {
        case .common: return 10
        case .rare: return 30
        case .superRare: return 100
        case .legendary: return 500
        }
    }

    static func roll() -> SurpriseEvent? {
        // 5%の確率でサプライズ発生
        guard Double.random(in: 0...1) < 0.05 else { return nil }

        let roll = Double.random(in: 0...1)
        if roll < 0.01 {
            return .rainbowCat  // 1% 伝説
        } else if roll < 0.1 {
            return [.goldenFish, .loveLetter].randomElement()  // 9% Sレア
        } else if roll < 0.4 {
            return [.butterflies, .sparkleExplosion, .happyDance].randomElement()  // 30% レア
        } else {
            return [.heartRain, .sleepyYawn].randomElement()  // 60% コモン
        }
    }
}

// MARK: - 記念日システム

struct Anniversary {
    let days: Int
    let title: String
    let emoji: String
    let coinReward: Double
    let affinityReward: Double
    let message: String

    static let milestones: [Anniversary] = [
        Anniversary(days: 1, title: "はじめまして記念日", emoji: "ð", coinReward: 50, affinityReward: 5, message: "一緒に過ごした最初の日だにゃ！"),
        Anniversary(days: 3, title: "3日目記念日", emoji: "â­", coinReward: 100, affinityReward: 10, message: "3日も一緒にいてくれたにゃ！"),
        Anniversary(days: 7, title: "1週間記念日", emoji: "ð«", coinReward: 200, affinityReward: 20, message: "1週間！もう親友だにゃ〜"),
        Anniversary(days: 14, title: "2週間記念日", emoji: "ð", coinReward: 300, affinityReward: 25, message: "2週間ずっと一緒だにゃ！"),
        Anniversary(days: 30, title: "1ヶ月記念日", emoji: "ð", coinReward: 500, affinityReward: 50, message: "1ヶ月！大切なご主人様にゃâ¤ï¸"),
        Anniversary(days: 50, title: "50日記念日", emoji: "ð", coinReward: 750, affinityReward: 75, message: "50日！運命の出会いだったにゃ！"),
        Anniversary(days: 100, title: "100日記念日", emoji: "ð", coinReward: 1000, affinityReward: 100, message: "100日！永遠に一緒にゃ！"),
        Anniversary(days: 365, title: "1周年記念日", emoji: "ð", coinReward: 5000, affinityReward: 500, message: "1年！愛してるにゃ〜！！"),
    ]

    static func forDays(_ days: Int) -> Anniversary? {
        milestones.first { $0.days == days }
    }
}

// MARK: - 睡眠モード

enum SleepState {
    case awake          // 起きてる
    case drowsy         // 眠そう
    case lightSleep     // 浅い眠り
    case deepSleep      // 深い眠り
    case dreaming       // 夢を見てる

    var emoji: String {
        switch self {
        case .awake: return "ðº"
        case .drowsy: return "ðª"
        case .lightSleep: return "ð´"
        case .deepSleep: return "ð¤"
        case .dreaming: return "ð­"
        }
    }

    var message: String {
        switch self {
        case .awake: return "元気いっぱいにゃ！"
        case .drowsy: return "ちょっと眠くなってきたにゃ..."
        case .lightSleep: return "zzZ..."
        case .deepSleep: return "zzZZZ..."
        case .dreaming: return "（夢の中...）"
        }
    }
}

struct DreamContent {
    let text: String
    let emoji: String

    static let dreams: [DreamContent] = [
        DreamContent(text: "巨大なマグロに追いかけられてるにゃ...", emoji: "ð"),
        DreamContent(text: "空を飛んでるにゃ〜ふわふわ...", emoji: "âï¸"),
        DreamContent(text: "ご主人様と一緒にお昼寝してるにゃ...", emoji: "â¤ï¸"),
        DreamContent(text: "おやつの山を発見したにゃ！", emoji: "ð"),
        DreamContent(text: "蝶々を追いかけてるにゃ〜", emoji: "ð¦"),
        DreamContent(text: "温かい日向ぼっこ...最高にゃ...", emoji: "âï¸"),
        DreamContent(text: "仲間の猫たちと大冒険にゃ！", emoji: "ð±"),
        DreamContent(text: "ご主人様が帰ってきた！嬉しいにゃ...", emoji: "ð "),
    ]

    static func random() -> DreamContent {
        dreams.randomElement() ?? dreams[0]
    }
}

// MARK: - 猫の特技システム

struct CatTrick: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let requiredPractice: Int
    let affinityRequired: Int
    let coinReward: Double
    let description: String

    static let all: [CatTrick] = [
        CatTrick(id: "sit", name: "おすわり", emoji: "ð±", requiredPractice: 5, affinityRequired: 0, coinReward: 20, description: "きちんとおすわりするにゃ"),
        CatTrick(id: "paw", name: "お手", emoji: "ð¾", requiredPractice: 10, affinityRequired: 10, coinReward: 30, description: "可愛くお手するにゃ"),
        CatTrick(id: "highfive", name: "ハイタッチ", emoji: "â", requiredPractice: 15, affinityRequired: 20, coinReward: 40, description: "ハイタッチだにゃ！"),
        CatTrick(id: "roll", name: "ゴロン", emoji: "ð", requiredPractice: 20, affinityRequired: 30, coinReward: 50, description: "ゴロ〜ンと転がるにゃ"),
        CatTrick(id: "jump", name: "ジャンプ", emoji: "â¬ï¸", requiredPractice: 25, affinityRequired: 40, coinReward: 60, description: "高くジャンプにゃ！"),
        CatTrick(id: "spin", name: "くるくる", emoji: "ð«", requiredPractice: 30, affinityRequired: 50, coinReward: 80, description: "くるくる回転にゃ〜"),
        CatTrick(id: "dance", name: "ダンス", emoji: "ð", requiredPractice: 50, affinityRequired: 75, coinReward: 150, description: "可愛くダンスにゃâª"),
        CatTrick(id: "backflip", name: "バク宙", emoji: "ð¤¸", requiredPractice: 100, affinityRequired: 100, coinReward: 500, description: "すごいでしょ！バク宙にゃ！"),
    ]
}

// MARK: - 写真モード

struct PhotoPose: Identifiable {
    let id: String
    let name: String
    let emoji: String

    static let all: [PhotoPose] = [
        PhotoPose(id: "normal", name: "通常", emoji: "ðº"),
        PhotoPose(id: "wink", name: "ウィンク", emoji: "ð"),
        PhotoPose(id: "heart", name: "ハートポーズ", emoji: "â¤ï¸"),
        PhotoPose(id: "peace", name: "ピース", emoji: "âï¸"),
        PhotoPose(id: "sleep", name: "おねんね", emoji: "ð´"),
        PhotoPose(id: "surprise", name: "びっくり", emoji: "ð²"),
        PhotoPose(id: "love", name: "らぶらぶ", emoji: "ð¥°"),
        PhotoPose(id: "cool", name: "クール", emoji: "ð"),
    ]
}

struct PhotoFrame: Identifiable {
    let id: String
    let name: String
    let style: String

    static let all: [PhotoFrame] = [
        PhotoFrame(id: "none", name: "なし", style: "none"),
        PhotoFrame(id: "heart", name: "ハート", style: "heart"),
        PhotoFrame(id: "rainbow", name: "レインボー", style: "rainbow"),
        PhotoFrame(id: "sparkle", name: "キラキラ", style: "sparkle"),
        PhotoFrame(id: "cute", name: "かわいい", style: "cute"),
    ]
}

// MARK: - 季節イベント

enum SeasonEvent: String, CaseIterable {
    case normal = "normal"
    case christmas = "christmas"
    case valentine = "valentine"
    case halloween = "halloween"
    case summer = "summer"
    case spring = "spring"

    var emoji: String {
        switch self {
        case .normal: return "ð±"
        case .christmas: return "ð"
        case .valentine: return "ð"
        case .halloween: return "ð"
        case .summer: return "ð»"
        case .spring: return "ð¸"
        }
    }

    var greeting: String {
        switch self {
        case .normal: return "今日もよろしくにゃ！"
        case .christmas: return "メリークリスマスにゃ！ð"
        case .valentine: return "ハッピーバレンタインにゃâ¤ï¸"
        case .halloween: return "トリックオアトリートにゃ！ð»"
        case .summer: return "暑いにゃ〜ð"
        case .spring: return "桜が綺麗だにゃ〜ð¸"
        }
    }

    static func current() -> SeasonEvent {
        let month = Calendar.current.component(.month, from: Date())
        let day = Calendar.current.component(.day, from: Date())

        switch (month, day) {
        case (12, 20...31), (12, 1...25): return .christmas
        case (2, 10...14): return .valentine
        case (10, 25...31): return .halloween
        case (7, _), (8, _): return .summer
        case (3, _), (4, _): return .spring
        default: return .normal
        }
    }
}

// MARK: - 猫の寝言

struct SleepTalk {
    static let phrases: [String] = [
        "にゃむにゃむ...",
        "さかな...おいしい...",
        "ご主人様...好き...",
        "もっと...撫でて...",
        "zzZ...ぐるる...",
        "蝶々...待って...",
        "ふわふわ...雲の上...",
        "おやつ...ちょうだい...",
        "あったかい...幸せ...",
        "夢の中でも...一緒...",
    ]

    static func random() -> String {
        phrases.randomElement() ?? "zzZ..."
    }
}

// MARK: - サポートパック & 交換アイテム

struct SupporterPack: Identifiable {
    let id: String
    let productId: String
    let name: String
    let priceLabel: String
    let gems: Int
    let tickets: Int
    let note: String
    let isBestValue: Bool

    private static var productIdPrefix: String {
        Bundle.main.bundleIdentifier ?? "com.example.CozyIdleBento"
    }

    static let all: [SupporterPack] = [
        SupporterPack(
            id: "support_small",
            productId: "\(productIdPrefix).support_small",
            name: "にゃんサポ小",
            priceLabel: "¥120",
            gems: 12,
            tickets: 1,
            note: "サポーター化 + 小さなお礼",
            isBestValue: false
        ),
        SupporterPack(
            id: "support_medium",
            productId: "\(productIdPrefix).support_medium",
            name: "にゃんサポ中",
            priceLabel: "¥480",
            gems: 45,
            tickets: 4,
            note: "サポーター化 + ボーナス付き",
            isBestValue: true
        ),
        SupporterPack(
            id: "support_large",
            productId: "\(productIdPrefix).support_large",
            name: "にゃんサポ大",
            priceLabel: "¥980",
            gems: 110,
            tickets: 10,
            note: "サポーター化 + たっぷり応援",
            isBestValue: false
        ),
    ]

    static var productIds: [String] {
        all.map(\.productId)
    }

    static func pack(forProductID productId: String) -> SupporterPack? {
        all.first { $0.productId == productId }
    }
}

struct FeverExchange: Identifiable {
    let id: String
    let name: String
    let gemCost: Int
    let tickets: Int
    let dopamineBonus: Double
    let description: String

    static let all: [FeverExchange] = [
        FeverExchange(
            id: "ticket_1",
            name: "フィーバーチケット x1",
            gemCost: 5,
            tickets: 1,
            dopamineBonus: 0,
            description: "即フィーバーにゃ！"
        ),
        FeverExchange(
            id: "ticket_3",
            name: "フィーバーチケット x3",
            gemCost: 12,
            tickets: 3,
            dopamineBonus: 0,
            description: "まとめ買いでお得"
        ),
        FeverExchange(
            id: "charge_50",
            name: "ドーパミンチャージ +50",
            gemCost: 3,
            tickets: 0,
            dopamineBonus: 50,
            description: "ゲージを一気に加速"
        ),
    ]
}

// MARK: - ジェム時短・加速

struct TimeSkipOffer: Identifiable {
    let id: String
    let name: String
    let gemCost: Int
    let seconds: TimeInterval
    let description: String

    var durationLabel: String {
        let minutes = Int(seconds / 60)
        if minutes >= 60 {
            return "\(minutes / 60)時間"
        }
        return "\(minutes)分"
    }

    static let all: [TimeSkipOffer] = [
        TimeSkipOffer(
            id: "skip_30m",
            name: "クイック調理",
            gemCost: 3,
            seconds: 30 * 60,
            description: "30分分の収益を即回収"
        ),
        TimeSkipOffer(
            id: "skip_2h",
            name: "お昼寝スキップ",
            gemCost: 8,
            seconds: 2 * 60 * 60,
            description: "2時間分の収益を即回収"
        ),
        TimeSkipOffer(
            id: "skip_6h",
            name: "夜通し仕込み",
            gemCost: 18,
            seconds: 6 * 60 * 60,
            description: "6時間分の収益を即回収"
        ),
    ]
}

struct GemBoostOffer: Identifiable {
    let id: String
    let name: String
    let gemCost: Int
    let multiplier: Double
    let duration: TimeInterval
    let description: String

    var durationLabel: String {
        "\(Int(duration))秒"
    }

    static let all: [GemBoostOffer] = [
        GemBoostOffer(
            id: "boost_2x_60",
            name: "ターボ調理",
            gemCost: 4,
            multiplier: 2.0,
            duration: 60,
            description: "60秒間 2倍"
        ),
        GemBoostOffer(
            id: "boost_3x_45",
            name: "超ターボ調理",
            gemCost: 7,
            multiplier: 3.0,
            duration: 45,
            description: "45秒間 3倍"
        ),
    ]
}

// MARK: - デイリーミッションシステム

enum MissionType: String, CaseIterable, Codable {
    case petCat = "pet_cat"           // 猫を撫でる
    case collectCoins = "coins"        // コイン獲得
    case useTreat = "treat"            // おやつをあげる
    case pullGacha = "gacha"           // ガチャを引く
    case activateFever = "fever"       // フィーバー発動
    case tapCombo = "combo"            // コンボ達成
    case playMiniGame = "minigame"     // ミニゲームプレイ
    case upgradeKitchen = "upgrade"     // キッチンアップグレード

    var icon: String {
        switch self {
        case .petCat: return "ð±"
        case .collectCoins: return "ð°"
        case .useTreat: return "ð"
        case .pullGacha: return "ð°"
        case .activateFever: return "ð¥"
        case .tapCombo: return "â¡ï¸"
        case .playMiniGame: return "ð®"
        case .upgradeKitchen: return "ð "
        }
    }

    var nameFormat: String {
        switch self {
        case .petCat: return "猫を%d回撫でる"
        case .collectCoins: return "%dコイン獲得"
        case .useTreat: return "おやつを%d回あげる"
        case .pullGacha: return "ガチャを%d回引く"
        case .activateFever: return "フィーバーを%d回発動"
        case .tapCombo: return "%dコンボ達成"
        case .playMiniGame: return "ミニゲームを%d回プレイ"
        case .upgradeKitchen: return "キッチンを%d回アップグレード"
        }
    }
}

struct DailyMission: Identifiable, Codable {
    let id: String
    let type: MissionType
    let target: Int
    var progress: Int
    let gemReward: Int

    var isCompleted: Bool { progress >= target }
    var progressRatio: Double { min(Double(progress) / Double(target), 1.0) }

    var name: String {
        String(format: type.nameFormat, target)
    }

    static func generateDaily(seed: Date) -> [DailyMission] {
        // 日付ベースでランダムに3つのミッションを生成
        var rng = SeededRandomNumberGenerator(seed: seed.timeIntervalSince1970)

        let easyMissions: [(MissionType, Int, Int)] = [
            (.petCat, 10, 1),
            (.collectCoins, 100, 1),
            (.playMiniGame, 1, 1),
        ]

        let mediumMissions: [(MissionType, Int, Int)] = [
            (.petCat, 30, 2),
            (.collectCoins, 500, 2),
            (.useTreat, 1, 2),
            (.tapCombo, 10, 2),
        ]

        let hardMissions: [(MissionType, Int, Int)] = [
            (.petCat, 100, 5),
            (.collectCoins, 2000, 5),
            (.pullGacha, 2, 3),
            (.activateFever, 1, 3),
            (.tapCombo, 30, 4),
            (.upgradeKitchen, 1, 3),
        ]

        let easy = easyMissions.randomElement(using: &rng)!
        let medium = mediumMissions.randomElement(using: &rng)!
        let hard = hardMissions.randomElement(using: &rng)!

        return [
            DailyMission(id: "easy", type: easy.0, target: easy.1, progress: 0, gemReward: easy.2),
            DailyMission(id: "medium", type: medium.0, target: medium.1, progress: 0, gemReward: medium.2),
            DailyMission(id: "hard", type: hard.0, target: hard.1, progress: 0, gemReward: hard.2),
        ]
    }
}

// シード付き乱数ジェネレータ
struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: Double) {
        self.state = UInt64(abs(seed * 1000000))
    }

    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

// MARK: - ラッキースピンシステム

enum SpinReward: CaseIterable {
    case coins50
    case coins100
    case coins200
    case coins500
    case gem1
    case gem3
    case gem5
    case feverTicket
    case jackpot

    var probability: Double {
        switch self {
        case .coins50: return 0.30
        case .coins100: return 0.25
        case .coins200: return 0.15
        case .coins500: return 0.08
        case .gem1: return 0.10
        case .gem3: return 0.05
        case .gem5: return 0.03
        case .feverTicket: return 0.03
        case .jackpot: return 0.01
        }
    }

    var displayName: String {
        switch self {
        case .coins50: return "50コイン"
        case .coins100: return "100コイン"
        case .coins200: return "200コイン"
        case .coins500: return "500コイン"
        case .gem1: return "1ジェム"
        case .gem3: return "3ジェム"
        case .gem5: return "5ジェム"
        case .feverTicket: return "フィーバーチケット"
        case .jackpot: return "ð JACKPOT 1000コイン+10ジェム!"
        }
    }

    var emoji: String {
        switch self {
        case .coins50, .coins100: return "ð°"
        case .coins200, .coins500: return "ð°"
        case .gem1: return "ð"
        case .gem3: return "ðð"
        case .gem5: return "ððð"
        case .feverTicket: return "ð«"
        case .jackpot: return "ð"
        }
    }

    var color: String {
        switch self {
        case .coins50, .coins100: return "yellow"
        case .coins200, .coins500: return "orange"
        case .gem1, .gem3, .gem5: return "blue"
        case .feverTicket: return "purple"
        case .jackpot: return "rainbow"
        }
    }

    static func roll() -> SpinReward {
        let roll = Double.random(in: 0...1)
        var cumulative: Double = 0

        for reward in SpinReward.allCases {
            cumulative += reward.probability
            if roll < cumulative {
                return reward
            }
        }
        return .coins50
    }
}

// MARK: - コンボシステム

struct ComboConfig {
    static let baseMultiplier: Double = 1.0
    static let maxCombo: Int = 999
    static let comboDecayTime: TimeInterval = 2.0  // 2秒で途切れる
    static let milestoneRewardCooldown: TimeInterval = 120  // 同一閾値の連続報酬防止

    // コンボ数に応じた倍率（10コンボごとに+0.05x）
    static func multiplier(for combo: Int) -> Double {
        let bonus = Double(min(combo, maxCombo)) / 10.0 * 0.05
        return baseMultiplier + bonus  // 最大で約6x
    }

    // コンボマイルストーン（特別な報酬タイミング）
    static let milestones: [Int] = [10, 25, 50, 100, 200, 500, 999]

    static func milestoneReward(for combo: Int) -> (coins: Double, dopamine: Double)? {
        guard milestones.contains(combo) else { return nil }
        switch combo {
        case 10: return (10, 2)
        case 25: return (25, 5)
        case 50: return (50, 10)
        case 100: return (100, 15)
        case 200: return (200, 20)
        case 500: return (500, 30)
        case 999: return (999, 50)
        default: return nil
        }
    }
}

// MARK: - プレゼントボックスシステム（ランダムドロップ）

struct GiftBox: Identifiable {
    let id = UUID()
    let type: GiftBoxType
    let position: CGPoint
    let createdAt: Date

    var isExpired: Bool {
        Date().timeIntervalSince(createdAt) > 10  // 10秒で消える
    }
}

enum GiftBoxType: CaseIterable {
    case small
    case medium
    case large
    case golden

    var emoji: String {
        switch self {
        case .small: return "ð"
        case .medium: return "ð"
        case .large: return "ð¦"
        case .golden: return "ð"
        }
    }

    var probability: Double {
        switch self {
        case .small: return 0.50
        case .medium: return 0.30
        case .large: return 0.15
        case .golden: return 0.05
        }
    }

    var coinReward: ClosedRange<Int> {
        switch self {
        case .small: return 10...30
        case .medium: return 30...80
        case .large: return 80...200
        case .golden: return 200...500
        }
    }

    var gemChance: Double {
        switch self {
        case .small: return 0.05
        case .medium: return 0.15
        case .large: return 0.30
        case .golden: return 0.80
        }
    }

    static func random() -> GiftBoxType {
        let roll = Double.random(in: 0...1)
        var cumulative: Double = 0
        for type in GiftBoxType.allCases {
            cumulative += type.probability
            if roll < cumulative {
                return type
            }
        }
        return .small
    }
}

// MARK: - ラッキータイムシステム

struct LuckyTime {
    let startTime: Date
    let duration: TimeInterval
    let multiplier: Double

    var endTime: Date {
        startTime.addingTimeInterval(duration)
    }

    var isActive: Bool {
        Date() < endTime
    }

    var remainingSeconds: Int {
        max(0, Int(endTime.timeIntervalSince(Date())))
    }

    // ラッキータイム発生確率（1分に1回チェック）
    static func shouldTrigger() -> Bool {
        Double.random(in: 0...1) < 0.015  // 1.5%で発生
    }

    static func generate() -> LuckyTime {
        let multipliers: [(Double, Double)] = [
            (1.5, 0.55),   // 55%: 1.5倍
            (2.0, 0.30),   // 30%: 2倍
            (3.0, 0.12),   // 12%: 3倍
            (4.0, 0.03),   // 3%: 4倍
        ]

        let roll = Double.random(in: 0...1)
        var cumulative: Double = 0
        var selectedMultiplier = 2.0

        for (mult, prob) in multipliers {
            cumulative += prob
            if roll < cumulative {
                selectedMultiplier = mult
                break
            }
        }

        let duration: TimeInterval = selectedMultiplier >= 3.0 ? 12 : 20

        return LuckyTime(
            startTime: Date(),
            duration: duration,
            multiplier: selectedMultiplier
        )
    }
}

// MARK: - 連続ログイン倍率

struct LoginStreakBonus {
    static func multiplier(for streak: Int) -> Double {
        switch streak {
        case 0...6: return 1.0       // 1週間未満: ボーナスなし
        case 7...13: return 1.03     // 1週間: +3%
        case 14...29: return 1.06    // 2週間: +6%
        case 30...59: return 1.09    // 1ヶ月: +9%
        case 60...89: return 1.12    // 2ヶ月: +12%
        case 90...179: return 1.15   // 3ヶ月: +15%
        case 180...364: return 1.20  // 半年: +20%
        default: return 1.25         // 1年以上: +25%
        }
    }

    static func title(for streak: Int) -> String? {
        switch streak {
        case 7...13: return "1週間の絆"
        case 14...29: return "2週間の信頼"
        case 30...59: return "1ヶ月の友情"
        case 60...89: return "2ヶ月の愛情"
        case 90...179: return "3ヶ月の絆"
        case 180...364: return "半年の深い絆"
        case 365...: return "永遠の親友"
        default: return nil
        }
    }

    static func nextMilestone(for streak: Int) -> (days: Int, bonus: String)? {
        let milestones = [7, 14, 30, 60, 90, 180, 365]
        guard let next = milestones.first(where: { $0 > streak }) else { return nil }
        let bonus = String(format: "+%.0f%%", (multiplier(for: next) - 1) * 100)
        return (next, bonus)
    }
}

// MARK: - 猫のレアセリフシステム

struct CollectibleDialogue: Identifiable, Codable, Equatable {
    let id: String
    let text: String
    let rarity: DialogueRarity
    let condition: DialogueCondition

    static func == (lhs: CollectibleDialogue, rhs: CollectibleDialogue) -> Bool {
        lhs.id == rhs.id
    }
}

enum DialogueRarity: String, Codable {
    case common
    case uncommon
    case rare
    case legendary

    var color: String {
        switch self {
        case .common: return "gray"
        case .uncommon: return "green"
        case .rare: return "blue"
        case .legendary: return "orange"
        }
    }

    var label: String {
        switch self {
        case .common: return "ノーマル"
        case .uncommon: return "レア"
        case .rare: return "Sレア"
        case .legendary: return "伝説"
        }
    }
}

enum DialogueCondition: String, Codable {
    case random          // ランダムに出る
    case highAffinity    // 親密度が高いとき
    case morning         // 朝
    case night           // 夜
    case fever           // フィーバー中
    case streak7         // 7日連続ログイン
    case streak30        // 30日連続ログイン
    case combo100        // 100コンボ達成
    case firstMeet       // 初回起動

    func isMet(gameState: Any) -> Bool {
        // GameStateを渡して条件判定（型消去で循環参照回避）
        return true // 実際の判定はGameState側で
    }
}

// MARK: - 猫占いシステム

struct CatFortune {
    let rank: FortuneRank
    let message: String
    let luckyItem: String
    let bonusMultiplier: Double
    let luckyTime: Int  // 0-23時

    enum FortuneRank: String, CaseIterable {
        case superLucky = "大吉"
        case lucky = "吉"
        case smallLucky = "小吉"
        case normal = "中吉"
        case unlucky = "末吉"

        var emoji: String {
            switch self {
            case .superLucky: return "🌟"
            case .lucky: return "⭐️"
            case .smallLucky: return "✨"
            case .normal: return "🔮"
            case .unlucky: return "🍀"
            }
        }

        var color: String {
            switch self {
            case .superLucky: return "gold"
            case .lucky: return "orange"
            case .smallLucky: return "yellow"
            case .normal: return "blue"
            case .unlucky: return "green"
            }
        }

        var bonusRange: ClosedRange<Double> {
            switch self {
            case .superLucky: return 1.15...1.20
            case .lucky: return 1.10...1.15
            case .smallLucky: return 1.05...1.10
            case .normal: return 1.0...1.05
            case .unlucky: return 1.0...1.02
            }
        }
    }

    static let messages: [FortuneRank: [String]] = [
        .superLucky: [
            "今日は最高の日にゃ！全てがうまくいくにゃ！",
            "奇跡が起きる予感にゃ！！",
            "ご主人様に幸運が降り注ぐにゃ〜✨",
        ],
        .lucky: [
            "いい日になりそうにゃ！",
            "今日はツイてるにゃ〜",
            "素敵な出会いがあるかもにゃ！",
        ],
        .smallLucky: [
            "まあまあいい日にゃ",
            "小さな幸せが見つかるにゃ",
            "のんびり過ごすといいにゃ〜",
        ],
        .normal: [
            "普通の日だけど、それもいいにゃ",
            "コツコツ頑張るといいことあるにゃ",
            "平和な一日になりそうにゃ",
        ],
        .unlucky: [
            "今日は慎重にいくにゃ...",
            "でも頑張れば運気アップにゃ！",
            "猫と一緒にいれば大丈夫にゃ！",
        ],
    ]

    static let luckyItems = [
        "またたび", "かつお節", "毛糸玉", "日向ぼっこ", "お魚",
        "肉球", "猫じゃらし", "段ボール", "こたつ", "お弁当",
    ]

    static func generate(for date: Date) -> CatFortune {
        // 日付ベースでシード生成（毎日同じ結果）
        let calendar = Calendar.current
        let day = calendar.component(.day, from: date)
        let month = calendar.component(.month, from: date)
        let year = calendar.component(.year, from: date)
        let seed = day + month * 31 + year * 366

        var rng = SeededRandomNumberGenerator(seed: Double(seed))

        // 運勢を決定（大吉5%、吉25%、小吉30%、中吉30%、末吉10%）
        let roll = Double.random(in: 0...1, using: &rng)
        let rank: FortuneRank
        if roll < 0.05 {
            rank = .superLucky
        } else if roll < 0.30 {
            rank = .lucky
        } else if roll < 0.60 {
            rank = .smallLucky
        } else if roll < 0.90 {
            rank = .normal
        } else {
            rank = .unlucky
        }

        let message = messages[rank]!.randomElement(using: &rng)!
        let luckyItem = luckyItems.randomElement(using: &rng)!
        let bonusMultiplier = Double.random(in: rank.bonusRange, using: &rng)
        let luckyTime = Int.random(in: 0...23, using: &rng)

        return CatFortune(
            rank: rank,
            message: message,
            luckyItem: luckyItem,
            bonusMultiplier: bonusMultiplier,
            luckyTime: luckyTime
        )
    }
}

// MARK: - タップチャレンジシステム

struct TapChallenge {
    let id = UUID()
    let targetTaps: Int
    let timeLimit: TimeInterval
    let coinReward: Int
    let gemReward: Int
    let createdAt: Date

    var isExpired: Bool {
        Date().timeIntervalSince(createdAt) > 5  // 5秒以内に開始しないと消える
    }

    static func random() -> TapChallenge {
        let difficulties: [(taps: Int, time: TimeInterval, coins: Int, gems: Int)] = [
            (15, 10, 50, 0),      // Easy
            (25, 10, 100, 0),     // Medium
            (40, 10, 200, 1),     // Hard
            (60, 15, 500, 3),     // Expert
        ]

        let roll = Double.random(in: 0...1)
        let difficulty: (taps: Int, time: TimeInterval, coins: Int, gems: Int)
        if roll < 0.50 {
            difficulty = difficulties[0]
        } else if roll < 0.80 {
            difficulty = difficulties[1]
        } else if roll < 0.95 {
            difficulty = difficulties[2]
        } else {
            difficulty = difficulties[3]
        }

        return TapChallenge(
            targetTaps: difficulty.taps,
            timeLimit: difficulty.time,
            coinReward: difficulty.coins,
            gemReward: difficulty.gems,
            createdAt: Date()
        )
    }

    // 発生確率（2分に1回チェック、5%で発生）
    static func shouldTrigger() -> Bool {
        Double.random(in: 0...1) < 0.05
    }
}

// MARK: - 隠し実績システム

struct HiddenAchievement: Identifiable {
    let id: String
    let name: String
    let description: String
    let hint: String  // 解除前のヒント
    let emoji: String
    let coinReward: Double
    let gemReward: Int

    static let all: [HiddenAchievement] = [
        HiddenAchievement(
            id: "secret_night_owl",
            name: "夜更かし猫",
            description: "深夜3時にゲームを起動",
            hint: "真夜中に何かが...",
            emoji: "🦉",
            coinReward: 300,
            gemReward: 3
        ),
        HiddenAchievement(
            id: "secret_speed_demon",
            name: "高速タッパー",
            description: "1秒間に10回以上タップ",
            hint: "素早く、もっと素早く...",
            emoji: "⚡️",
            coinReward: 200,
            gemReward: 2
        ),
        HiddenAchievement(
            id: "secret_patient",
            name: "忍耐の達人",
            description: "10分間何も操作せずに画面を見続ける",
            hint: "じっと待つことも大切...",
            emoji: "🧘",
            coinReward: 500,
            gemReward: 5
        ),
        HiddenAchievement(
            id: "secret_millionaire",
            name: "コインコレクター",
            description: "合計100,000コイン獲得",
            hint: "コツコツ貯めると...",
            emoji: "💰",
            coinReward: 1000,
            gemReward: 10
        ),
        HiddenAchievement(
            id: "secret_first_fever",
            name: "初めてのフィーバー",
            description: "フィーバーを初めて発動",
            hint: "ゲージがMAXになったら...",
            emoji: "🎆",
            coinReward: 100,
            gemReward: 1
        ),
        HiddenAchievement(
            id: "secret_lucky_7",
            name: "ラッキーセブン",
            description: "コインがちょうど777になる",
            hint: "7が3つ揃うと...",
            emoji: "🎰",
            coinReward: 777,
            gemReward: 7
        ),
        HiddenAchievement(
            id: "secret_early_bird",
            name: "早起き猫",
            description: "朝5時〜6時にゲームを起動",
            hint: "朝日とともに...",
            emoji: "🌅",
            coinReward: 200,
            gemReward: 2
        ),
        HiddenAchievement(
            id: "secret_combo_master",
            name: "コンボの極み",
            description: "500コンボ達成",
            hint: "止まらない連鎖...",
            emoji: "🔥",
            coinReward: 500,
            gemReward: 5
        ),
        HiddenAchievement(
            id: "secret_treasure_hunter",
            name: "トレジャーハンター",
            description: "隠しスポットを5回発見",
            hint: "画面のどこかに秘密が...",
            emoji: "🗺️",
            coinReward: 300,
            gemReward: 3
        ),
        HiddenAchievement(
            id: "secret_jackpot",
            name: "ジャックポット！",
            description: "スピンでJACKPOTを当てる",
            hint: "運を信じて...",
            emoji: "👑",
            coinReward: 500,
            gemReward: 5
        ),
    ]
}

// MARK: - お宝スポットシステム

struct TreasureSpot {
    let id: String
    let position: CGPoint  // 0-1の相対座標
    let radius: CGFloat
    let coinReward: ClosedRange<Int>
    let gemChance: Double
    let cooldown: TimeInterval  // 再発見までの時間

    static let spots: [TreasureSpot] = [
        TreasureSpot(id: "corner_tl", position: CGPoint(x: 0.05, y: 0.95), radius: 0.08, coinReward: 10...30, gemChance: 0.05, cooldown: 300),
        TreasureSpot(id: "corner_tr", position: CGPoint(x: 0.95, y: 0.95), radius: 0.08, coinReward: 10...30, gemChance: 0.05, cooldown: 300),
        TreasureSpot(id: "corner_bl", position: CGPoint(x: 0.05, y: 0.05), radius: 0.08, coinReward: 10...30, gemChance: 0.05, cooldown: 300),
        TreasureSpot(id: "corner_br", position: CGPoint(x: 0.95, y: 0.05), radius: 0.08, coinReward: 10...30, gemChance: 0.05, cooldown: 300),
        TreasureSpot(id: "center_secret", position: CGPoint(x: 0.5, y: 0.5), radius: 0.05, coinReward: 50...100, gemChance: 0.20, cooldown: 600),
    ]
}

// MARK: - 偽ランキングシステム

struct FakePlayer {
    let name: String
    let score: Int
    let avatar: String

    static let names = [
        "ねこすき", "にゃんこ大好き", "もふもふ", "みけねこ", "くろねこ",
        "しろねこ", "とらねこ", "にゃん太郎", "たまちゃん", "ミーちゃん",
        "猫マスター", "弁当職人", "キッチンの達人", "料理猫", "グルメ猫",
    ]

    static let avatars = ["🐱", "😺", "😸", "😻", "🐈", "🐈‍⬛"]

    static func generateRanking(playerScore: Int, playerName: String = "あなた") -> [(rank: Int, name: String, score: Int, avatar: String, isPlayer: Bool)] {
        var players: [(name: String, score: Int, avatar: String, isPlayer: Bool)] = []

        // プレイヤーを追加
        players.append((playerName, playerScore, "👤", true))

        // AIプレイヤーを生成（プレイヤーの前後にスコアを配置）
        let baseScore = playerScore
        for i in 0..<14 {
            let variance = Double.random(in: 0.7...1.3)
            let scoreOffset = Int(Double(baseScore) * variance * Double(i - 7) / 10)
            let score = max(0, baseScore + scoreOffset + Int.random(in: -100...100))
            let name = names.randomElement() ?? "ねこすき"
            let avatar = avatars.randomElement() ?? "🐱"
            players.append((name, score, avatar, false))
        }

        // スコアでソート
        players.sort { $0.score > $1.score }

        // ランクを付与
        return players.enumerated().map { (index, player) in
            (index + 1, player.name, player.score, player.avatar, player.isPlayer)
        }
    }
}

struct CollectibleDialogueData {
    static let all: [CollectibleDialogue] = [
        // ノーマル（いつでも出る）
        CollectibleDialogue(id: "c1", text: "にゃ〜んâª", rarity: .common, condition: .random),
        CollectibleDialogue(id: "c2", text: "今日もよろしくにゃ！", rarity: .common, condition: .random),
        CollectibleDialogue(id: "c3", text: "お弁当、美味しくできたにゃ！", rarity: .common, condition: .random),
        CollectibleDialogue(id: "c4", text: "撫でてくれてありがとにゃ〜", rarity: .common, condition: .random),
        CollectibleDialogue(id: "c5", text: "ゴロゴロ...幸せにゃ...", rarity: .common, condition: .random),

        // レア（時々出る）
        CollectibleDialogue(id: "u1", text: "ご主人様のこと、大好きにゃ！", rarity: .uncommon, condition: .random),
        CollectibleDialogue(id: "u2", text: "一緒にいると安心するにゃ...", rarity: .uncommon, condition: .random),
        CollectibleDialogue(id: "u3", text: "今日の弁当は特別な気合いにゃ！", rarity: .uncommon, condition: .random),
        CollectibleDialogue(id: "u4", text: "ずっとここにいたいにゃ〜", rarity: .uncommon, condition: .random),

        // Sレア（特別な時に出る）
        CollectibleDialogue(id: "r1", text: "ご主人様がいないと寂しいにゃ...", rarity: .rare, condition: .highAffinity),
        CollectibleDialogue(id: "r2", text: "朝だにゃ！一緒に頑張るにゃ！", rarity: .rare, condition: .morning),
        CollectibleDialogue(id: "r3", text: "夜は静かで落ち着くにゃ...", rarity: .rare, condition: .night),
        CollectibleDialogue(id: "r4", text: "フィーバー！全力で行くにゃ！！", rarity: .rare, condition: .fever),
        CollectibleDialogue(id: "r5", text: "1週間ありがとうにゃ！嬉しいにゃ〜", rarity: .rare, condition: .streak7),

        // 伝説（超レア）
        CollectibleDialogue(id: "l1", text: "ご主人様...愛してるにゃâ¤ï¸", rarity: .legendary, condition: .highAffinity),
        CollectibleDialogue(id: "l2", text: "1ヶ月も一緒...夢みたいにゃ...", rarity: .legendary, condition: .streak30),
        CollectibleDialogue(id: "l3", text: "100コンボ！ご主人様すごいにゃ！！", rarity: .legendary, condition: .combo100),
        CollectibleDialogue(id: "l4", text: "はじめまして！よろしくにゃâª", rarity: .legendary, condition: .firstMeet),
        CollectibleDialogue(id: "l5", text: "運命の出会いだったにゃ...ずっと一緒にゃ！", rarity: .legendary, condition: .random),
    ]

    static func randomDialogue(affinity: Double, streak: Int, isCombo100: Bool, isFever: Bool, isFirstMeet: Bool) -> CollectibleDialogue {
        let hour = Calendar.current.component(.hour, from: Date())
        let isMorning = hour >= 5 && hour < 10
        let isNight = hour >= 21 || hour < 5

        var candidates: [CollectibleDialogue] = []

        for dialogue in all {
            var canAppear = false

            switch dialogue.condition {
            case .random:
                canAppear = true
            case .highAffinity:
                canAppear = affinity >= 100
            case .morning:
                canAppear = isMorning
            case .night:
                canAppear = isNight
            case .fever:
                canAppear = isFever
            case .streak7:
                canAppear = streak >= 7
            case .streak30:
                canAppear = streak >= 30
            case .combo100:
                canAppear = isCombo100
            case .firstMeet:
                canAppear = isFirstMeet
            }

            if canAppear {
                // レアリティに応じた重み付け
                let weight: Int
                switch dialogue.rarity {
                case .common: weight = 100
                case .uncommon: weight = 30
                case .rare: weight = 10
                case .legendary: weight = 2
                }
                for _ in 0..<weight {
                    candidates.append(dialogue)
                }
            }
        }

        return candidates.randomElement() ?? all[0]
    }
}

// MARK: - メガスロットシステム（連続当たりでジャックポット）

struct MegaSlot {
    static let symbols: [SlotSymbol] = [
        SlotSymbol(id: "coin", weight: 30),
        SlotSymbol(id: "gem", weight: 10),
        SlotSymbol(id: "star", weight: 25),
        SlotSymbol(id: "heart", weight: 20),
        SlotSymbol(id: "cat", weight: 12),
        SlotSymbol(id: "crown", weight: 3)
    ]
    
    struct SlotSymbol {
        let id: String
        let weight: Int
    }
    
    struct SpinResult {
        let symbols: [String]
        let isMatch: Bool
        let matchCount: Int
        let reward: SlotReward
    }
    
    struct SlotReward {
        let coins: Int
        let gems: Int
        let isMegaJackpot: Bool
        let message: String
    }
    
    static func spin() -> SpinResult {
        // 重み付き抽選で3つのシンボルを決定
        var results: [String] = []
        for _ in 0..<3 {
            results.append(weightedRandomSymbol())
        }
        
        // マッチ判定
        let set = Set(results)
        let matchCount = set.count == 1 ? 3 : (results[0] == results[1] || results[1] == results[2] || results[0] == results[2]) ? 2 : 0
        
        let reward: SlotReward
        if matchCount == 3 {
            // 3つ揃い！
            switch results[0] {
            case "crown":
                reward = SlotReward(coins: 5000, gems: 50, isMegaJackpot: true, message: "MEGA JACKPOT!!!")
            case "cat":
                reward = SlotReward(coins: 1000, gems: 10, isMegaJackpot: false, message: "CAT FEVER!")
            case "gem":
                reward = SlotReward(coins: 500, gems: 20, isMegaJackpot: false, message: "GEM RUSH!")
            case "coin":
                reward = SlotReward(coins: 300, gems: 0, isMegaJackpot: false, message: "COIN SHOWER!")
            case "star":
                reward = SlotReward(coins: 400, gems: 5, isMegaJackpot: false, message: "STAR BURST!")
            case "heart":
                reward = SlotReward(coins: 250, gems: 3, isMegaJackpot: false, message: "LOVE BONUS!")
            default:
                reward = SlotReward(coins: 200, gems: 0, isMegaJackpot: false, message: "TRIPLE!")
            }
        } else if matchCount == 2 {
            reward = SlotReward(coins: 50, gems: 0, isMegaJackpot: false, message: "DOUBLE!")
        } else {
            reward = SlotReward(coins: 10, gems: 0, isMegaJackpot: false, message: "")
        }
        
        return SpinResult(symbols: results, isMatch: matchCount > 0, matchCount: matchCount, reward: reward)
    }
    
    private static func weightedRandomSymbol() -> String {
        let totalWeight = symbols.reduce(0) { $0 + $1.weight }
        var roll = Int.random(in: 0..<totalWeight)
        
        for symbol in symbols {
            roll -= symbol.weight
            if roll < 0 {
                return symbol.id
            }
        }
        return symbols[0].id
    }
}

// MARK: - レインボーラッシュシステム（虹色エフェクトの特大ボーナス）

struct RainbowRush {
    let id = UUID()
    let startTime: Date
    let duration: TimeInterval
    let multiplier: Double
    let type: RushType
    
    var endTime: Date {
        startTime.addingTimeInterval(duration)
    }
    
    var isActive: Bool {
        Date() < endTime
    }
    
    var remainingSeconds: Int {
        max(0, Int(endTime.timeIntervalSince(Date())))
    }
    
    enum RushType: String, CaseIterable {
        case coinRush = "coin_rush"      // コイン爆発
        case gemRush = "gem_rush"        // ジェムラッシュ
        case ultraRush = "ultra_rush"    // 全てが倍増
        
        var displayName: String {
            switch self {
            case .coinRush: return "COIN RUSH"
            case .gemRush: return "GEM RUSH"
            case .ultraRush: return "ULTRA RUSH"
            }
        }
        
        var baseMultiplier: Double {
            switch self {
            case .coinRush: return 3.0
            case .gemRush: return 2.0
            case .ultraRush: return 5.0
            }
        }
        
        var baseDuration: TimeInterval {
            switch self {
            case .coinRush: return 15
            case .gemRush: return 12
            case .ultraRush: return 8
            }
        }
    }
    
    // 発生確率（低確率で超レア）
    static func shouldTrigger() -> Bool {
        Double.random(in: 0...1) < 0.008  // 0.8%
    }
    
    static func generate() -> RainbowRush {
        let roll = Double.random(in: 0...1)
        let type: RushType
        if roll < 0.60 {
            type = .coinRush
        } else if roll < 0.90 {
            type = .gemRush
        } else {
            type = .ultraRush
        }
        
        return RainbowRush(
            startTime: Date(),
            duration: type.baseDuration,
            multiplier: type.baseMultiplier,
            type: type
        )
    }
}

// MARK: - コンボフィーバーシステム（一定コンボで自動フィーバー）

struct ComboFever {
    static let thresholds: [Int: ComboFeverReward] = [
        50: ComboFeverReward(name: "ミニフィーバー", duration: 5, multiplier: 1.5, coins: 50, gems: 0),
        100: ComboFeverReward(name: "フィーバー", duration: 8, multiplier: 2.0, coins: 100, gems: 1),
        200: ComboFeverReward(name: "スーパーフィーバー", duration: 10, multiplier: 2.5, coins: 200, gems: 2),
        300: ComboFeverReward(name: "ハイパーフィーバー", duration: 12, multiplier: 3.0, coins: 300, gems: 3),
        500: ComboFeverReward(name: "ウルトラフィーバー", duration: 15, multiplier: 4.0, coins: 500, gems: 5),
        999: ComboFeverReward(name: "GOD FEVER", duration: 20, multiplier: 5.0, coins: 999, gems: 10)
    ]
    
    struct ComboFeverReward {
        let name: String
        let duration: TimeInterval
        let multiplier: Double
        let coins: Int
        let gems: Int
    }
    
    static func rewardForCombo(_ combo: Int) -> ComboFeverReward? {
        thresholds[combo]
    }
}

// MARK: - ストリークボーナスシステム（タップ速度に応じた追加報酬）

struct StreakBonus {
    static let tapsPerSecondThresholds: [(tps: Double, multiplier: Double, name: String)] = [
        (3.0, 1.1, "Good"),
        (5.0, 1.25, "Great"),
        (7.0, 1.5, "Excellent"),
        (10.0, 2.0, "Amazing"),
        (15.0, 3.0, "GODLIKE")
    ]
    
    static func multiplierForTPS(_ tapsPerSecond: Double) -> (multiplier: Double, name: String?) {
        for (_, threshold) in tapsPerSecondThresholds.enumerated().reversed() {
            if tapsPerSecond >= threshold.tps {
                return (threshold.multiplier, threshold.name)
            }
        }
        return (1.0, nil)
    }
    
    static func calculateTPS(tapTimestamps: [Date]) -> Double {
        guard tapTimestamps.count >= 2 else { return 0 }
        
        let recent = tapTimestamps.suffix(10)
        guard let first = recent.first, let last = recent.last else { return 0 }
        
        let duration = last.timeIntervalSince(first)
        guard duration > 0 else { return 0 }
        
        return Double(recent.count - 1) / duration
    }
}

// MARK: - ミラクルドロップシステム（超レアアイテムのサプライズドロップ）

struct MiracleDrop {
    let id = UUID()
    let type: DropType
    let position: CGPoint
    let createdAt: Date
    
    var isExpired: Bool {
        Date().timeIntervalSince(createdAt) > 8  // 8秒で消える
    }
    
    enum DropType: CaseIterable {
        case diamondChest    // ダイヤモンドチェスト
        case goldenCat       // 金の猫像
        case mysteryBox      // ミステリーボックス
        case luckyClover     // 四つ葉のクローバー
        case shootingStar    // 流れ星
        case legendaryOrb    // 伝説のオーブ
        
        var displayName: String {
            switch self {
            case .diamondChest: return "ダイヤモンドチェスト"
            case .goldenCat: return "金の猫像"
            case .mysteryBox: return "ミステリーボックス"
            case .luckyClover: return "四つ葉のクローバー"
            case .shootingStar: return "流れ星"
            case .legendaryOrb: return "伝説のオーブ"
            }
        }
        
        var probability: Double {
            switch self {
            case .diamondChest: return 0.30
            case .goldenCat: return 0.20
            case .mysteryBox: return 0.25
            case .luckyClover: return 0.15
            case .shootingStar: return 0.08
            case .legendaryOrb: return 0.02
            }
        }
        
        var coinReward: ClosedRange<Int> {
            switch self {
            case .diamondChest: return 300...800
            case .goldenCat: return 200...500
            case .mysteryBox: return 100...1000  // ランダム幅広い
            case .luckyClover: return 150...400
            case .shootingStar: return 400...700
            case .legendaryOrb: return 1000...3000
            }
        }
        
        var gemReward: ClosedRange<Int> {
            switch self {
            case .diamondChest: return 5...15
            case .goldenCat: return 3...8
            case .mysteryBox: return 0...20
            case .luckyClover: return 2...5
            case .shootingStar: return 5...10
            case .legendaryOrb: return 15...50
            }
        }
    }
    
    // 発生確率（非常に低確率）
    static func shouldTrigger() -> Bool {
        Double.random(in: 0...1) < 0.003  // 0.3%
    }
    
    static func generate(in size: CGSize) -> MiracleDrop {
        // 重み付き抽選
        let roll = Double.random(in: 0...1)
        var cumulative: Double = 0
        var selectedType: DropType = .diamondChest
        
        for type in DropType.allCases {
            cumulative += type.probability
            if roll < cumulative {
                selectedType = type
                break
            }
        }
        
        return MiracleDrop(
            type: selectedType,
            position: CGPoint(
                x: CGFloat.random(in: 50...(size.width - 50)),
                y: CGFloat.random(in: 100...(size.height - 100))
            ),
            createdAt: Date()
        )
    }
    
    func claim() -> (coins: Int, gems: Int) {
        return (
            Int.random(in: type.coinReward),
            Int.random(in: type.gemReward)
        )
    }
}

// MARK: - 超興奮タイム（複数ボーナス同時発動）

struct UltraExciteTime {
    let startTime: Date
    let duration: TimeInterval = 30  // 30秒間
    let bonuses: [ExciteBonus]
    
    var endTime: Date {
        startTime.addingTimeInterval(duration)
    }
    
    var isActive: Bool {
        Date() < endTime
    }
    
    var remainingSeconds: Int {
        max(0, Int(endTime.timeIntervalSince(Date())))
    }
    
    var totalMultiplier: Double {
        bonuses.reduce(1.0) { $0 * $1.multiplier }
    }
    
    enum ExciteBonus: CaseIterable {
        case doubleCoin
        case tripleExp
        case gemBoost
        case feverExtend
        case comboKeep
        
        var displayName: String {
            switch self {
            case .doubleCoin: return "コイン2倍"
            case .tripleExp: return "親密度3倍"
            case .gemBoost: return "ジェム確率UP"
            case .feverExtend: return "フィーバー延長"
            case .comboKeep: return "コンボ維持"
            }
        }
        
        var multiplier: Double {
            switch self {
            case .doubleCoin: return 2.0
            case .tripleExp: return 3.0
            case .gemBoost: return 1.5
            case .feverExtend: return 1.0
            case .comboKeep: return 1.0
            }
        }
    }
    
    // 非常にレアな発動（1時間に1回チェック、1%）
    static func shouldTrigger() -> Bool {
        Double.random(in: 0...1) < 0.01
    }
    
    static func generate() -> UltraExciteTime {
        // ランダムに2-4個のボーナスを選択
        let count = Int.random(in: 2...4)
        var bonuses = ExciteBonus.allCases.shuffled()
        bonuses = Array(bonuses.prefix(count))
        
        return UltraExciteTime(startTime: Date(), bonuses: bonuses)
    }
}

// MARK: - ✨ ラッキーコインシステム

/// タップするたびに1%の確率で通常の10倍のコインを獲得
struct LuckyCoinSystem {
    /// ラッキーコイン発生確率
    static let probability: Double = 0.01  // 1%
    
    /// ラッキーコイン倍率
    static let multiplier: Double = 10.0
    
    /// 連続ラッキーコインのボーナス倍率（最大3連）
    static let streakBonusMultipliers: [Double] = [1.0, 1.5, 2.0, 3.0]
    
    /// ラッキーコインが出るかチェック
    static func roll() -> Bool {
        Double.random(in: 0...1) < probability
    }
    
    /// 連続数に応じた最終倍率
    static func finalMultiplier(streak: Int) -> Double {
        let clampedStreak = min(streak, streakBonusMultipliers.count - 1)
        return multiplier * streakBonusMultipliers[clampedStreak]
    }
}

/// ラッキーコイン結果
struct LuckyCoinResult {
    let baseCoins: Double
    let multiplier: Double
    let streak: Int
    let wasJackpot: Bool  // 連続3回で発動
    
    var totalCoins: Double {
        baseCoins * multiplier
    }
    
    var message: String {
        if wasJackpot {
            return "🎊 ジャックポット！！ラッキーコイン3連！！🎊"
        } else if streak > 1 {
            return "🍀 ラッキーコイン\(streak)連続！ x\(Int(multiplier))倍！"
        }
        return "🍀 ラッキーコイン！ x10倍！"
    }
}

// MARK: - 📦 時間経過報酬ボックス（ミステリーボックスカウントダウン）

/// 時間経過で段階的にボックスが準備されるシステム
struct TimedRewardBox: Identifiable, Codable {
    let id: String
    let tier: BoxTier
    var startTime: Date
    var isCollected: Bool
    
    /// 必要な待ち時間
    var requiredSeconds: TimeInterval {
        tier.requiredSeconds
    }
    
    /// 準備完了か
    var isReady: Bool {
        Date().timeIntervalSince(startTime) >= requiredSeconds
    }
    
    /// 残り時間（秒）
    var remainingSeconds: Int {
        max(0, Int(requiredSeconds - Date().timeIntervalSince(startTime)))
    }
    
    /// 進捗率（0.0〜1.0）
    var progress: Double {
        min(1.0, Date().timeIntervalSince(startTime) / requiredSeconds)
    }
    
    enum BoxTier: String, CaseIterable, Codable {
        case quick = "quick"      // 15分
        case short = "short"      // 30分
        case medium = "medium"    // 1時間
        case long = "long"        // 3時間
        
        var requiredSeconds: TimeInterval {
            switch self {
            case .quick: return 15 * 60     // 15分
            case .short: return 30 * 60     // 30分
            case .medium: return 60 * 60    // 1時間
            case .long: return 3 * 60 * 60  // 3時間
            }
        }
        
        var displayName: String {
            switch self {
            case .quick: return "クイックボックス"
            case .short: return "ショートボックス"
            case .medium: return "ミディアムボックス"
            case .long: return "プレミアムボックス"
            }
        }
        
        var emoji: String {
            switch self {
            case .quick: return "🎁"
            case .short: return "🎀"
            case .medium: return "📦"
            case .long: return "👑"
            }
        }
        
        var coinReward: ClosedRange<Int> {
            switch self {
            case .quick: return 20...50
            case .short: return 50...120
            case .medium: return 100...250
            case .long: return 300...600
            }
        }
        
        var gemReward: ClosedRange<Int> {
            switch self {
            case .quick: return 0...0
            case .short: return 0...1
            case .medium: return 0...2
            case .long: return 1...5
            }
        }
        
        var gemChance: Double {
            switch self {
            case .quick: return 0.05
            case .short: return 0.15
            case .medium: return 0.30
            case .long: return 0.60
            }
        }
    }
    
    /// ボックスを開封した時の報酬
    func collect() -> (coins: Int, gems: Int) {
        let coins = Int.random(in: tier.coinReward)
        let gems = Double.random(in: 0...1) < tier.gemChance
            ? Int.random(in: tier.gemReward)
            : 0
        return (coins, gems)
    }
    
    /// 次のボックスをすべてのティアで初期化
    static func initializeAll() -> [TimedRewardBox] {
        BoxTier.allCases.map { tier in
            TimedRewardBox(id: tier.rawValue, tier: tier, startTime: Date(), isCollected: false)
        }
    }
}

// MARK: - 🎯 今日の目標システム

/// 毎日更新される3つのシンプルな目標
struct DailyGoal: Identifiable, Codable {
    let id: String
    let type: GoalType
    let target: Int
    var progress: Int
    var isClaimed: Bool
    let reward: GoalReward
    
    var isCompleted: Bool { progress >= target }
    var progressRatio: Double { min(Double(progress) / Double(target), 1.0) }
    
    var displayText: String {
        String(format: type.formatString, target)
    }
    
    enum GoalType: String, CaseIterable, Codable {
        case tap = "tap"              // タップ
        case earnCoins = "earn"       // コイン獲得
        case useTreat = "treat"       // おやつ
        case playTime = "time"        // プレイ時間
        case combo = "combo"          // コンボ達成
        case gacha = "gacha"          // ガチャ
        
        var emoji: String {
            switch self {
            case .tap: return "👆"
            case .earnCoins: return "💰"
            case .useTreat: return "🍬"
            case .playTime: return "⏰"
            case .combo: return "⚡"
            case .gacha: return "🎰"
            }
        }
        
        var formatString: String {
            switch self {
            case .tap: return "%d回タップ"
            case .earnCoins: return "%dコイン獲得"
            case .useTreat: return "おやつを%d回あげる"
            case .playTime: return "%d分プレイ"
            case .combo: return "%dコンボ達成"
            case .gacha: return "ガチャを%d回"
            }
        }
    }
    
    struct GoalReward: Codable {
        let coins: Int
        let gems: Int
        let dopamine: Double
    }

    enum CodingKeys: String, CodingKey {
        case id, type, target, progress, isClaimed, reward
    }

    init(
        id: String,
        type: GoalType,
        target: Int,
        progress: Int,
        isClaimed: Bool = false,
        reward: GoalReward
    ) {
        self.id = id
        self.type = type
        self.target = target
        self.progress = progress
        self.isClaimed = isClaimed
        self.reward = reward
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        type = try container.decode(GoalType.self, forKey: .type)
        target = try container.decode(Int.self, forKey: .target)
        progress = try container.decode(Int.self, forKey: .progress)
        isClaimed = try container.decodeIfPresent(Bool.self, forKey: .isClaimed) ?? false
        reward = try container.decode(GoalReward.self, forKey: .reward)
    }
    
    /// 毎日の目標を生成（簡単・中程度・やや難しいの3つ）
    static func generateDaily(seed: Date) -> [DailyGoal] {
        let dayNumber = Calendar.current.component(.day, from: seed)
        let monthNumber = Calendar.current.component(.month, from: seed)
        let seed = Double(dayNumber * monthNumber)
        var rng = SeededRandomNumberGenerator(seed: seed)
        
        // 簡単な目標
        let easyGoals: [(GoalType, Int, GoalReward)] = [
            (.tap, 30, GoalReward(coins: 30, gems: 0, dopamine: 3)),
            (.earnCoins, 50, GoalReward(coins: 20, gems: 0, dopamine: 2)),
            (.playTime, 5, GoalReward(coins: 25, gems: 0, dopamine: 2)),
        ]
        
        // 中程度の目標
        let mediumGoals: [(GoalType, Int, GoalReward)] = [
            (.tap, 100, GoalReward(coins: 60, gems: 1, dopamine: 5)),
            (.earnCoins, 200, GoalReward(coins: 50, gems: 1, dopamine: 4)),
            (.combo, 15, GoalReward(coins: 50, gems: 1, dopamine: 5)),
            (.useTreat, 1, GoalReward(coins: 40, gems: 1, dopamine: 3)),
        ]
        
        // 難しい目標
        let hardGoals: [(GoalType, Int, GoalReward)] = [
            (.tap, 300, GoalReward(coins: 100, gems: 2, dopamine: 8)),
            (.earnCoins, 500, GoalReward(coins: 80, gems: 2, dopamine: 7)),
            (.combo, 50, GoalReward(coins: 100, gems: 3, dopamine: 10)),
            (.gacha, 2, GoalReward(coins: 80, gems: 2, dopamine: 6)),
        ]
        
        let easy = easyGoals.randomElement(using: &rng)!
        let medium = mediumGoals.randomElement(using: &rng)!
        let hard = hardGoals.randomElement(using: &rng)!
        
        return [
            DailyGoal(id: "goal_easy", type: easy.0, target: easy.1, progress: 0, reward: easy.2),
            DailyGoal(id: "goal_medium", type: medium.0, target: medium.1, progress: 0, reward: medium.2),
            DailyGoal(id: "goal_hard", type: hard.0, target: hard.1, progress: 0, reward: hard.2),
        ]
    }
}

// MARK: - 📔 猫のひとこと日記システム

struct CatDiaryEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let text: String
    let emoji: String
    let stats: DayStats
    
    struct DayStats: Codable {
        let taps: Int
        let coinsEarned: Int
        let treatsGiven: Int
        let maxCombo: Int
        let playTimeMinutes: Int
    }
    
    /// 今日の活動に基づいてコメントを生成
    static func generate(stats: DayStats) -> CatDiaryEntry {
        let (text, emoji) = generateComment(stats: stats)
        return CatDiaryEntry(
            id: UUID(),
            date: Date(),
            text: text,
            emoji: emoji,
            stats: stats
        )
    }
    
    private static func generateComment(stats: DayStats) -> (String, String) {
        // 優先度の高いコメントから判定
        
        // たくさん遊んでくれた
        if stats.taps > 200 {
            return ("今日はすっごくいっぱい遊んでくれたにゃ！🎉 ご主人様大好きにゃ！", "🥰")
        }
        
        // おやつをたくさんもらった
        if stats.treatsGiven >= 3 {
            return ("おやつパラダイスだったにゃ〜😋 幸せすぎて夢みたいにゃ！", "😋")
        }
        
        // コンボが素晴らしい
        if stats.maxCombo >= 50 {
            return ("\(stats.maxCombo)コンボ！！すごすぎるにゃ！感動で涙が出そうにゃ...", "🌟")
        }
        
        // 長時間遊んでくれた
        if stats.playTimeMinutes >= 30 {
            return ("今日は\(stats.playTimeMinutes)分も一緒だったにゃ！毎日こうだといいにゃ〜", "☺️")
        }
        
        // コインをたくさん稼いだ
        if stats.coinsEarned >= 500 {
            return ("たくさんお仕事したにゃ！\(stats.coinsEarned)コインも稼いだにゃ〜", "💪")
        }
        
        // おやつをもらった
        if stats.treatsGiven >= 1 {
            return ("おやつ美味しかったにゃ♪ 明日ももらえるといいにゃ...", "😊")
        }
        
        // ちょっと遊んだ
        if stats.taps >= 50 {
            return ("今日もご主人様と遊べて嬉しかったにゃ〜♪", "😺")
        }
        
        // 少しだけ遊んだ
        if stats.taps > 0 {
            return ("もうちょっと一緒にいたかったにゃ...明日は長く遊んでほしいにゃ...", "🥺")
        }
        
        // 遊んでくれなかった
        return ("今日はご主人様に会えなかったにゃ...寂しかったにゃ...", "😢")
    }
}

/// 日記マネージャー
struct CatDiary {
    /// 最大保存日数
    static let maxEntries = 30
    
    /// 日記を表示する際のフォーマット
    static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "M月d日(E)"
        return formatter.string(from: date)
    }
}
