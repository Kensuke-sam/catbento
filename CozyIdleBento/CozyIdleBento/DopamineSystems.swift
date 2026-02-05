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
        case .heartRain: return "💕"
        case .rainbowCat: return "🌈"
        case .butterflies: return "🦋"
        case .sparkleExplosion: return "✨"
        case .goldenFish: return "🐠"
        case .sleepyYawn: return "🥱"
        case .happyDance: return "💃"
        case .loveLetter: return "💌"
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
        case .happyDance: return "嬉しくてダンスしちゃうにゃ〜♪"
        case .loveLetter: return "ご主人様にラブレターにゃ💕"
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
        Anniversary(days: 1, title: "はじめまして記念日", emoji: "🎉", coinReward: 50, affinityReward: 5, message: "一緒に過ごした最初の日だにゃ！"),
        Anniversary(days: 3, title: "3日目記念日", emoji: "🌟", coinReward: 100, affinityReward: 10, message: "3日も一緒にいてくれたにゃ！"),
        Anniversary(days: 7, title: "1週間記念日", emoji: "💫", coinReward: 200, affinityReward: 20, message: "1週間！もう親友だにゃ〜"),
        Anniversary(days: 14, title: "2週間記念日", emoji: "🌙", coinReward: 300, affinityReward: 25, message: "2週間ずっと一緒だにゃ！"),
        Anniversary(days: 30, title: "1ヶ月記念日", emoji: "🎂", coinReward: 500, affinityReward: 50, message: "1ヶ月！大切なご主人様にゃ💕"),
        Anniversary(days: 50, title: "50日記念日", emoji: "🏆", coinReward: 750, affinityReward: 75, message: "50日！運命の出会いだったにゃ！"),
        Anniversary(days: 100, title: "100日記念日", emoji: "💎", coinReward: 1000, affinityReward: 100, message: "100日！永遠に一緒にゃ！"),
        Anniversary(days: 365, title: "1周年記念日", emoji: "👑", coinReward: 5000, affinityReward: 500, message: "1年！愛してるにゃ〜！！"),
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
        case .awake: return "😺"
        case .drowsy: return "😪"
        case .lightSleep: return "😴"
        case .deepSleep: return "💤"
        case .dreaming: return "💭"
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
        DreamContent(text: "巨大なマグロに追いかけられてるにゃ...", emoji: "🐟"),
        DreamContent(text: "空を飛んでるにゃ〜ふわふわ...", emoji: "☁️"),
        DreamContent(text: "ご主人様と一緒にお昼寝してるにゃ...", emoji: "💕"),
        DreamContent(text: "おやつの山を発見したにゃ！", emoji: "🍖"),
        DreamContent(text: "蝶々を追いかけてるにゃ〜", emoji: "🦋"),
        DreamContent(text: "温かい日向ぼっこ...最高にゃ...", emoji: "☀️"),
        DreamContent(text: "仲間の猫たちと大冒険にゃ！", emoji: "🐱"),
        DreamContent(text: "ご主人様が帰ってきた！嬉しいにゃ...", emoji: "🏠"),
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
        CatTrick(id: "sit", name: "おすわり", emoji: "🐱", requiredPractice: 5, affinityRequired: 0, coinReward: 20, description: "きちんとおすわりするにゃ"),
        CatTrick(id: "paw", name: "お手", emoji: "🐾", requiredPractice: 10, affinityRequired: 10, coinReward: 30, description: "可愛くお手するにゃ"),
        CatTrick(id: "highfive", name: "ハイタッチ", emoji: "✋", requiredPractice: 15, affinityRequired: 20, coinReward: 40, description: "ハイタッチだにゃ！"),
        CatTrick(id: "roll", name: "ゴロン", emoji: "🔄", requiredPractice: 20, affinityRequired: 30, coinReward: 50, description: "ゴロ〜ンと転がるにゃ"),
        CatTrick(id: "jump", name: "ジャンプ", emoji: "⬆️", requiredPractice: 25, affinityRequired: 40, coinReward: 60, description: "高くジャンプにゃ！"),
        CatTrick(id: "spin", name: "くるくる", emoji: "💫", requiredPractice: 30, affinityRequired: 50, coinReward: 80, description: "くるくる回転にゃ〜"),
        CatTrick(id: "dance", name: "ダンス", emoji: "💃", requiredPractice: 50, affinityRequired: 75, coinReward: 150, description: "可愛くダンスにゃ♪"),
        CatTrick(id: "backflip", name: "バク宙", emoji: "🤸", requiredPractice: 100, affinityRequired: 100, coinReward: 500, description: "すごいでしょ！バク宙にゃ！"),
    ]
}

// MARK: - 写真モード

struct PhotoPose: Identifiable {
    let id: String
    let name: String
    let emoji: String

    static let all: [PhotoPose] = [
        PhotoPose(id: "normal", name: "通常", emoji: "😺"),
        PhotoPose(id: "wink", name: "ウィンク", emoji: "😉"),
        PhotoPose(id: "heart", name: "ハートポーズ", emoji: "💕"),
        PhotoPose(id: "peace", name: "ピース", emoji: "✌️"),
        PhotoPose(id: "sleep", name: "おねんね", emoji: "😴"),
        PhotoPose(id: "surprise", name: "びっくり", emoji: "😲"),
        PhotoPose(id: "love", name: "らぶらぶ", emoji: "🥰"),
        PhotoPose(id: "cool", name: "クール", emoji: "😎"),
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
        case .normal: return "🐱"
        case .christmas: return "🎄"
        case .valentine: return "💝"
        case .halloween: return "🎃"
        case .summer: return "🌻"
        case .spring: return "🌸"
        }
    }

    var greeting: String {
        switch self {
        case .normal: return "今日もよろしくにゃ！"
        case .christmas: return "メリークリスマスにゃ！🎅"
        case .valentine: return "ハッピーバレンタインにゃ💕"
        case .halloween: return "トリックオアトリートにゃ！👻"
        case .summer: return "暑いにゃ〜🍉"
        case .spring: return "桜が綺麗だにゃ〜🌸"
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
    let name: String
    let priceLabel: String
    let gems: Int
    let tickets: Int
    let note: String
    let isBestValue: Bool

    static let all: [SupporterPack] = [
        SupporterPack(
            id: "support_small",
            name: "にゃんサポ小",
            priceLabel: "¥120",
            gems: 12,
            tickets: 1,
            note: "サポーター化 + 小さなお礼",
            isBestValue: false
        ),
        SupporterPack(
            id: "support_medium",
            name: "にゃんサポ中",
            priceLabel: "¥480",
            gems: 45,
            tickets: 4,
            note: "サポーター化 + ボーナス付き",
            isBestValue: true
        ),
        SupporterPack(
            id: "support_large",
            name: "にゃんサポ大",
            priceLabel: "¥980",
            gems: 110,
            tickets: 10,
            note: "サポーター化 + たっぷり応援",
            isBestValue: false
        ),
    ]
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
