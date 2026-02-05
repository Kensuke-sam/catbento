import SwiftUI

struct CollectionView: View {
    var gameState: GameState

    var body: some View {
        NavigationStack {
            List {
                Section("Cats") {
                    ForEach(CatalogData.cats) { cat in
                        CatalogRow(
                            item: cat,
                            isSelected: gameState.selectedCat == cat.id
                        ) {
                            gameState.selectedCat = cat.id
                        }
                    }
                }

                Section("Ingredients") {
                    ForEach(CatalogData.ingredients) { ingredient in
                        CatalogRow(
                            item: ingredient,
                            isSelected: gameState.selectedIngredient == ingredient.id
                        ) {
                            gameState.selectedIngredient = ingredient.id
                        }
                    }
                }

                Section("Bento Boxes") {
                    ForEach(CatalogData.boxes) { box in
                        CatalogRow(
                            item: box,
                            isSelected: gameState.selectedBox == box.id
                        ) {
                            gameState.selectedBox = box.id
                        }
                    }
                }
            }
            .navigationTitle("Collection")
        }
    }
}

private struct CatalogRow: View {
    let item: CatalogItem
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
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
                    .font(.subheadline)
                    .foregroundStyle(.blue)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
        }
    }
}

#Preview {
    CollectionView(gameState: GameState())
}
