import Foundation

struct CatalogItem: Identifiable {
    let id: String
    let name: String
    let multiplier: Double
    let description: String
}

enum CatalogData {
    static let cats: [CatalogItem] = [
        CatalogItem(id: "tama", name: "Tama", multiplier: 1.0, description: "A friendly white cat"),
        CatalogItem(id: "kuro", name: "Kuro", multiplier: 1.2, description: "A sleek black cat"),
        CatalogItem(id: "mike", name: "Mike", multiplier: 1.5, description: "A calico cat"),
    ]

    static let ingredients: [CatalogItem] = [
        CatalogItem(id: "rice", name: "Rice", multiplier: 1.0, description: "Fluffy white rice"),
        CatalogItem(id: "salmon", name: "Salmon", multiplier: 1.2, description: "Grilled salmon fillet"),
        CatalogItem(id: "egg", name: "Egg", multiplier: 1.3, description: "Tamagoyaki"),
        CatalogItem(id: "tonkatsu", name: "Tonkatsu", multiplier: 1.5, description: "Crispy pork cutlet"),
    ]

    static let boxes: [CatalogItem] = [
        CatalogItem(id: "wooden", name: "Wooden Box", multiplier: 1.0, description: "Classic wooden bento box"),
        CatalogItem(id: "lacquer", name: "Lacquer Box", multiplier: 1.3, description: "Beautiful red lacquer box"),
        CatalogItem(id: "wappa", name: "Wappa", multiplier: 1.5, description: "Round cedar bentwood box"),
    ]
}
