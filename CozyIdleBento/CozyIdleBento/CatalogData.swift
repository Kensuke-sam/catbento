import Foundation

struct CatalogItem: Identifiable {
    let id: String
    let name: String
    let multiplier: Double
    let description: String
}

enum CatalogData {
    static let cats: [CatalogItem] = [
        CatalogItem(id: "tama", name: "たま", multiplier: 1.0, description: "人懐っこい白猫"),
        CatalogItem(id: "kuro", name: "くろ", multiplier: 1.2, description: "クールな灰猫"),
        CatalogItem(id: "mike", name: "みけ", multiplier: 1.5, description: "元気な茶トラ"),
        CatalogItem(id: "saba", name: "さば", multiplier: 1.3, description: "おっとりサバトラ"),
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
}
