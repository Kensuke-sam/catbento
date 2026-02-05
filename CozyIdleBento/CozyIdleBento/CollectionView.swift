import SwiftUI

struct CollectionView: View {
    var gameState: GameState

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CatalogData.cats) { cat in
                        CatRow(
                            item: cat,
                            isSelected: gameState.selectedCat == cat.id
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                gameState.selectedCat = cat.id
                            }
                            // 触覚フィードバック
                            let generator = UISelectionFeedbackGenerator()
                            generator.selectionChanged()
                        }
                    }
                } header: {
                    Label("猫", systemImage: "cat")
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

// 猫専用の行（色付きドット表示）
private struct CatRow: View {
    let item: CatalogItem
    let isSelected: Bool
    let onSelect: () -> Void

    private var catColor: Color {
        switch item.id {
        case "tama": return .white
        case "kuro": return .gray
        case "mike": return Color(red: 0.85, green: 0.7, blue: 0.55)
        case "saba": return Color(red: 0.6, green: 0.6, blue: 0.58)
        default: return .white
        }
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // 猫の色を示す丸
                Circle()
                    .fill(catColor)
                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    .frame(width: 32, height: 32)
                    .overlay {
                        if item.id != "tama" {
                            // 模様を示す小さな丸
                            Circle()
                                .fill(Color.white)
                                .frame(width: 12, height: 12)
                                .offset(x: 5, y: -5)
                        }
                    }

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
