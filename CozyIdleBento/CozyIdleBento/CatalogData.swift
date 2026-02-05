import Foundation

enum Rarity: String, CaseIterable {
    case common = "common"
    case rare = "rare"
    case superRare = "superRare"
    case legendary = "legendary"

    var displayName: String {
        switch self {
        case .common: return "ノーマル"
        case .rare: return "レア"
        case .superRare: return "Sレア"
        case .legendary: return "伝説"
        }
    }

    var color: String {
        switch self {
        case .common: return "gray"
        case .rare: return "blue"
        case .superRare: return "purple"
        case .legendary: return "orange"
        }
    }
}

struct CatalogItem: Identifiable {
    let id: String
    let name: String
    let multiplier: Double
    let description: String
    let rarity: Rarity

    init(id: String, name: String, multiplier: Double, description: String, rarity: Rarity = .common) {
        self.id = id
        self.name = name
        self.multiplier = multiplier
        self.description = description
        self.rarity = rarity
    }
}

enum CatalogData {
    static let cats: [CatalogItem] = [
        // ノーマル（初期解放）
        CatalogItem(id: "tama", name: "たま", multiplier: 1.0, description: "人懐っこい白猫", rarity: .common),
        CatalogItem(id: "kuro", name: "くろ", multiplier: 1.2, description: "クールな灰猫", rarity: .common),
        CatalogItem(id: "mike", name: "みけ", multiplier: 1.5, description: "元気な茶トラ", rarity: .common),
        CatalogItem(id: "saba", name: "さば", multiplier: 1.3, description: "おっとりサバトラ", rarity: .common),

        // レア（ガチャで入手）
        CatalogItem(id: "momo", name: "もも", multiplier: 1.8, description: "ピンクの首輪がお似合い", rarity: .rare),
        CatalogItem(id: "sora", name: "そら", multiplier: 1.9, description: "空色の瞳が美しい", rarity: .rare),
        CatalogItem(id: "hana", name: "はな", multiplier: 2.0, description: "花柄エプロンの料理上手", rarity: .rare),

        // Sレア
        CatalogItem(id: "maru", name: "まる", multiplier: 2.5, description: "まんまるボディが魅力", rarity: .superRare),
        CatalogItem(id: "nyantaro", name: "にゃんたろう", multiplier: 2.8, description: "伝説の弁当職人", rarity: .superRare),

        // 伝説
        CatalogItem(id: "king", name: "キング", multiplier: 4.0, description: "弁当界の王", rarity: .legendary),
        CatalogItem(id: "goddess", name: "女神にゃんこ", multiplier: 5.0, description: "幸運をもたらす女神猫", rarity: .legendary),
    ]

    static let ingredients: [CatalogItem] = [
        CatalogItem(id: "rice", name: "ごはん", multiplier: 1.0, description: "ふっくら白米"),
        CatalogItem(id: "salmon", name: "しゃけ", multiplier: 1.2, description: "こんがり焼き鮭"),
        CatalogItem(id: "egg", name: "たまごやき", multiplier: 1.3, description: "ふわふわ卵焼き"),
        CatalogItem(id: "tonkatsu", name: "とんかつ", multiplier: 1.5, description: "サクサクとんかつ"),
    ]

    static let boxes: [CatalogItem] = [
        CatalogItem(id: "wooden", name: "木の弁当箱", multiplier: 1.0, description: "定番の木製弁当箱"),
        CatalogItem(id: "lacquer", name: "漆塗り", multiplier: 1.3, description: "美しい朱色の漆器"),
        CatalogItem(id: "wappa", name: "わっぱ", multiplier: 1.5, description: "杉の曲げわっぱ"),
    ]

    // ガチャ用：確率設定
    static func rollGacha() -> CatalogItem {
        let roll = Double.random(in: 0...100)
        let pool: [CatalogItem]

        if roll < 1 {
            // 1%: 伝説
            pool = cats.filter { $0.rarity == .legendary }
        } else if roll < 10 {
            // 9%: Sレア
            pool = cats.filter { $0.rarity == .superRare }
        } else if roll < 35 {
            // 25%: レア
            pool = cats.filter { $0.rarity == .rare }
        } else {
            // 65%: ノーマル
            pool = cats.filter { $0.rarity == .common }
        }

        return pool.randomElement() ?? cats[0]
    }
}
