import SwiftUI

struct CollectionView: View {
    var gameState: GameState

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CatalogData.cats) { cat in
                        let isUnlocked = gameState.unlockedCats.contains(cat.id)
                        CatRow(
                            item: cat,
                            isSelected: gameState.selectedCat == cat.id,
                            isUnlocked: isUnlocked
                        ) {
                            guard isUnlocked else { return }
                            withAnimation(.easeInOut(duration: 0.2)) {
                                gameState.selectedCat = cat.id
                            }
                            let generator = UISelectionFeedbackGenerator()
                            generator.selectionChanged()
                        }
                    }
                } header: {
                    HStack {
                        Label("猫", systemImage: "cat")
                        Spacer()
                        Text("\(gameState.unlockedCats.count)/\(CatalogData.cats.count)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    ForEach(CatalogData.ingredients) { ingredient in
                        CatalogRow(
                            item: ingredient,
                            icon: ingredientIcon(for: ingredient.id),
                            isSelected: gameState.selectedIngredient == ingredient.id
                        ) {
                            gameState.selectedIngredient = ingredient.id
                            let generator = UISelectionFeedbackGenerator()
                            generator.selectionChanged()
                        }
                    }
                } header: {
                    Label("具材", systemImage: "fork.knife")
                }

                Section {
                    ForEach(CatalogData.boxes) { box in
                        CatalogRow(
                            item: box,
                            icon: boxIcon(for: box.id),
                            isSelected: gameState.selectedBox == box.id
                        ) {
                            gameState.selectedBox = box.id
                            let generator = UISelectionFeedbackGenerator()
                            generator.selectionChanged()
                        }
                    }
                } header: {
                    Label("弁当箱", systemImage: "shippingbox")
                }
            }
            .navigationTitle("図鑑")
        }
    }

    private func ingredientIcon(for id: String) -> String {
        switch id {
        case "rice": return "🍚"
        case "salmon": return "🐟"
        case "egg": return "🥚"
        case "tonkatsu": return "🍖"
        default: return "🍱"
        }
    }

    private func boxIcon(for id: String) -> String {
        switch id {
        case "wooden": return "🪵"
        case "lacquer": return "🔴"
        case "wappa": return "🪣"
        default: return "📦"
        }
    }
}

// 猫専用の行（レアリティ・アンロック対応）
private struct CatRow: View {
    let item: CatalogItem
    let isSelected: Bool
    let isUnlocked: Bool
    let onSelect: () -> Void

    private var catColor: Color {
        switch item.id {
        case "tama": return .white
        case "kuro": return .gray
        case "mike": return Color(red: 0.85, green: 0.7, blue: 0.55)
        case "saba": return Color(red: 0.6, green: 0.6, blue: 0.58)
        case "momo": return Color(red: 1.0, green: 0.75, blue: 0.8)
        case "sora": return Color(red: 0.6, green: 0.8, blue: 1.0)
        case "hana": return Color(red: 0.95, green: 0.9, blue: 0.85)
        case "maru": return Color(red: 1.0, green: 0.9, blue: 0.7)
        case "nyantaro": return Color(red: 0.4, green: 0.3, blue: 0.25)
        case "king": return Color(red: 1.0, green: 0.85, blue: 0.4)
        case "goddess": return Color(red: 0.9, green: 0.7, blue: 1.0)
        default: return .white
        }
    }

    private var rarityColor: Color {
        switch item.rarity {
        case .common: return .gray
        case .rare: return .blue
        case .superRare: return .purple
        case .legendary: return .orange
        }
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // 猫の色を示す丸
                ZStack {
                    Circle()
                        .fill(isUnlocked ? catColor : Color.gray.opacity(0.3))
                        .stroke(rarityColor, lineWidth: 2)
                        .frame(width: 36, height: 36)

                    if !isUnlocked {
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    } else if item.id != "tama" {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 12, height: 12)
                            .offset(x: 5, y: -5)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(isUnlocked ? item.name : "???")
                            .font(.headline)
                            .foregroundStyle(isUnlocked ? .primary : .secondary)

                        // レアリティバッジ
                        Text(item.rarity.displayName)
                            .font(.caption2)
                            .foregroundStyle(rarityColor)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(rarityColor.opacity(0.15))
                            .clipShape(Capsule())
                    }
                    Text(isUnlocked ? item.description : "ガチャで入手")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isUnlocked {
                    Text(String(format: "x%.1f", item.multiplier))
                        .font(.subheadline.bold())
                        .foregroundStyle(rarityColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(rarityColor.opacity(0.1))
                        .clipShape(Capsule())
                }

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.title3)
                }
            }
        }
        .opacity(isUnlocked ? 1 : 0.7)
    }
}

// 汎用の行（絵文字アイコン付き）
private struct CatalogRow: View {
    let item: CatalogItem
    let icon: String
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                Text(icon)
                    .font(.title2)
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(item.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(String(format: "x%.1f", item.multiplier))
                    .font(.subheadline.bold())
                    .foregroundStyle(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Capsule())

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.title3)
                }
            }
        }
    }
}

#Preview {
    CollectionView(gameState: GameState())
}
