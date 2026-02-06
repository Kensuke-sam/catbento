import Foundation

// MARK: - 猫の気分

enum CatMood: String, CaseIterable {
    case happy = "happy"           // 幸せ（通常）
    case sleepy = "sleepy"         // 眠い
    case hungry = "hungry"         // お腹すいた
    case playful = "playful"       // 遊びたい
    case loving = "loving"         // 甘えたい
    case excited = "excited"       // 興奮

    var emoji: String {
        switch self {
        case .happy: return "ð"
        case .sleepy: return "ð´"
        case .hungry: return "ð½ï¸"
        case .playful: return "ð¾"
        case .loving: return "ð¥°"
        case .excited: return "â¨"
        }
    }

    var message: String {
        switch self {
        case .happy: return "ご機嫌だにゃ〜"
        case .sleepy: return "zzZ...眠いにゃ..."
        case .hungry: return "お腹すいたにゃ..."
        case .playful: return "遊んで遊んでにゃ！"
        case .loving: return "撫でてほしいにゃâ¤ï¸"
        case .excited: return "わーい！楽しいにゃ！"
        }
    }

    var rateModifier: Double {
        switch self {
        case .happy: return 1.0
        case .sleepy: return 0.5      // 眠いと働かない
        case .hungry: return 0.7      // お腹すくと効率低下
        case .playful: return 1.2     // 遊びたい時は元気
        case .loving: return 1.3      // 甘えると効率UP
        case .excited: return 1.5     // 興奮時は最高効率
        }
    }
}

// MARK: - コスチューム

struct Costume: Identifiable {
    let id: String
    let name: String
    let icon: String
    let rarity: Rarity
    let unlockCondition: String
    let rateBonus: Double

    static let all: [Costume] = [
        // 初期装備
        Costume(id: "chef_hat", name: "コック帽", icon: "ð¨âð³", rarity: .common, unlockCondition: "初期装備", rateBonus: 0),
        Costume(id: "none", name: "なし", icon: "ð±", rarity: .common, unlockCondition: "初期装備", rateBonus: 0),

        // レア
        Costume(id: "ribbon", name: "リボン", icon: "ð", rarity: .rare, unlockCondition: "親密度Lv.5", rateBonus: 0.1),
        Costume(id: "glasses", name: "メガネ", icon: "ð", rarity: .rare, unlockCondition: "親密度Lv.10", rateBonus: 0.1),
        Costume(id: "scarf", name: "マフラー", icon: "ð§£", rarity: .rare, unlockCondition: "ガチャ", rateBonus: 0.15),

        // Sレア
        Costume(id: "crown", name: "王冠", icon: "ð", rarity: .superRare, unlockCondition: "連続ログイン30日", rateBonus: 0.25),
        Costume(id: "halo", name: "天使の輪", icon: "ð", rarity: .superRare, unlockCondition: "ガチャ", rateBonus: 0.3),

        // 伝説
        Costume(id: "dragon", name: "ドラゴン装備", icon: "ð", rarity: .legendary, unlockCondition: "全猫コンプリート", rateBonus: 0.5),
    ]
}

// MARK: - 猫のセリフ

struct CatDialogue {
    static let greetings = [
        "おはにゃ〜！",
        "今日も一緒に頑張るにゃ！",
        "待ってたにゃよ〜",
        "やっと来たにゃ！",
    ]

    static let happy = [
        "幸せだにゃ〜âª",
        "ご主人様大好きにゃ！",
        "今日もいい日だにゃ〜",
        "にゃふふ〜â¤ï¸",
        "最高の気分にゃ！",
    ]

    static let petting = [
        "にゃ〜んâ¤ï¸",
        "そこそこ気持ちいいにゃ...",
        "もっと撫でてにゃ...",
        "ゴロゴロ...â¤ï¸",
        "ずっとこうしてたいにゃ...",
        "幸せにゃ〜...",
    ]

    static let treat = [
        "わーい！おやつにゃ！",
        "大好物にゃ〜！",
        "もぐもぐ...美味しいにゃ！",
        "ご主人様最高にゃ！",
        "もっとちょうだいにゃ！",
    ]

    static let sleepy = [
        "zzZ...にゃむにゃむ...",
        "眠いにゃ〜...",
        "お昼寝したいにゃ...",
        "ふわぁ...あくびにゃ",
    ]

    static let hungry = [
        "お腹すいたにゃ...",
        "ごはんまだかにゃ？",
        "何か食べたいにゃ...",
        "おやつプリーズにゃ！",
    ]

    static let playful = [
        "遊ぼう遊ぼうにゃ！",
        "つまんないにゃ〜",
        "猫じゃらし出してにゃ！",
        "ジャンプにゃ！",
    ]

    static let gacha = [
        "新しい仲間かにゃ？",
        "ドキドキにゃ...",
        "何が出るかにゃ〜",
        "わくわくにゃ！",
    ]

    static let rare = [
        "すごいにゃ！！",
        "やったにゃ〜！！",
        "大当たりにゃ！！",
        "奇跡だにゃ！！",
    ]

    static func random(for mood: CatMood) -> String {
        switch mood {
        case .happy: return happy.randomElement() ?? ""
        case .sleepy: return sleepy.randomElement() ?? ""
        case .hungry: return hungry.randomElement() ?? ""
        case .playful: return playful.randomElement() ?? ""
        case .loving: return petting.randomElement() ?? ""
        case .excited: return rare.randomElement() ?? ""
        }
    }
}

// MARK: - 実績

struct Achievement: Identifiable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let reward: Double  // コイン報酬

    static let all: [Achievement] = [
        // 撫でる系
        Achievement(id: "pet_10", name: "なでなで初心者", description: "10回撫でる", icon: "ð¾", reward: 50),
        Achievement(id: "pet_100", name: "なでなでマスター", description: "100回撫でる", icon: "â", reward: 200),
        Achievement(id: "pet_1000", name: "なでなで神", description: "1000回撫でる", icon: "ð", reward: 1000),

        // ガチャ系
        Achievement(id: "gacha_first", name: "初めてのガチャ", description: "ガチャを1回引く", icon: "ð°", reward: 30),
        Achievement(id: "gacha_10", name: "ガチャ好き", description: "ガチャを10回引く", icon: "ð²", reward: 100),
        Achievement(id: "rare_cat", name: "レア発見！", description: "レア以上の猫を入手", icon: "â­", reward: 150),
        Achievement(id: "legendary", name: "伝説との出会い", description: "伝説の猫を入手", icon: "â­", reward: 500),

        // コレクション系
        Achievement(id: "cats_5", name: "猫集め中", description: "5種類の猫を収集", icon: "ð±", reward: 100),
        Achievement(id: "cats_all", name: "猫コンプリート", description: "全猫を収集", icon: "ð", reward: 2000),

        // ログイン系
        Achievement(id: "login_7", name: "1週間の絆", description: "7日連続ログイン", icon: "ð", reward: 100),
        Achievement(id: "login_30", name: "1ヶ月の絆", description: "30日連続ログイン", icon: "ðï¸", reward: 500),

        // 親密度系
        Achievement(id: "affinity_10", name: "仲良しさん", description: "親密度Lv.10達成", icon: "â¤ï¸", reward: 150),
        Achievement(id: "affinity_50", name: "ベストフレンド", description: "親密度Lv.50達成", icon: "â¤ï¸", reward: 500),

        // おやつ系
        Achievement(id: "treat_first", name: "おやつデビュー", description: "初めておやつをあげる", icon: "ð", reward: 30),
        Achievement(id: "treat_chururu", name: "ちゅーる大好き", description: "ちゅーるを10回あげる", icon: "ð§´", reward: 200),
    ]
}

// MARK: - ミニゲーム結果

struct MiniGameResult {
    let score: Int
    let coins: Double
    let affinity: Double

    static func calculate(taps: Int, duration: TimeInterval) -> MiniGameResult {
        let score = taps
        let coins = Double(score) * 1.2
        let affinity = Double(score) / 10.0
        return MiniGameResult(score: score, coins: coins, affinity: affinity)
    }
}
