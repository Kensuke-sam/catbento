import SwiftUI

struct CollectionView: View {
    var gameState: GameState
    @State private var selectedSection = 0
    @State private var selectedTrick: CatTrick?
    @State private var showTrickResult = false
    @State private var trickResultMessage = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // セグメントピッカー
                Picker("セクション", selection: $selectedSection) {
                    Text("図鑑").tag(0)
                    Text("実績").tag(1)
                    Text("特技").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 4)

                selectedSectionView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("図鑑")
            .background(CozyBackground())
            .alert("結果", isPresented: $showTrickResult) {
                Button("OK") { }
            } message: {
                Text(trickResultMessage)
            }
        }
    }

    @ViewBuilder
    private var selectedSectionView: some View {
        switch selectedSection {
        case 0: catalogList
        case 1: achievementsList
        case 2: tricksList
        default: catalogList
        }
    }

    // MARK: - 図鑑（猫・具材・弁当箱）

    private var catalogList: some View {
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
                        UISelectionFeedbackGenerator().selectionChanged()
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
                        UISelectionFeedbackGenerator().selectionChanged()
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
                        UISelectionFeedbackGenerator().selectionChanged()
                    }
                }
            } header: {
                Label("弁当箱", systemImage: "shippingbox")
            }
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }

    // MARK: - 実績

    private var achievedList: [Achievement] {
        Achievement.all.filter { gameState.achievedIds.contains($0.id) }
    }

    private var notAchievedList: [Achievement] {
        Achievement.all.filter { !gameState.achievedIds.contains($0.id) }
    }

    private var achievementsList: some View {
        List {
            // 進捗サマリー
            Section {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("達成率")
                            .font(.caption)
                            .foregroundStyle(CozyColor.lightBrown)
                        Text("\(achievedList.count)/\(Achievement.all.count)")
                            .font(.title2.bold())
                            .foregroundStyle(CozyColor.warmBrown)
                    }
                    Spacer()
                    CircularProgress(
                        value: Achievement.all.isEmpty ? 0 : Double(achievedList.count) / Double(Achievement.all.count)
                    )
                    .frame(width: 50, height: 50)
                }
            }

            if !achievedList.isEmpty {
                Section {
                    ForEach(achievedList) { a in
                        achievementRow(a, achieved: true)
                    }
                } header: {
                    Label("達成済み", systemImage: "trophy.fill")
                }
            }

            if !notAchievedList.isEmpty {
                Section {
                    ForEach(notAchievedList) { a in
                        achievementRow(a, achieved: false)
                    }
                } header: {
                    Label("チャレンジ中", systemImage: "lock")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }

    @ViewBuilder
    private func achievementRow(_ achievement: Achievement, achieved: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(achieved ? Color.yellow.opacity(0.3) : Color.gray.opacity(0.15))
                    .frame(width: 44, height: 44)
                Text(achievement.icon)
                    .font(.title2)
                    .grayscale(achieved ? 0 : 1)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(achievement.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(achieved ? .primary : .secondary)
                Text(achievement.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if achieved {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.green)
            } else {
                HStack(spacing: 2) {
                    CatEmoji(.coin, size: 12)
                    Text("\(Int(achievement.reward))")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                }
            }
        }
        .opacity(achieved ? 1 : 0.7)
    }

    // MARK: - 特技

    private var tricksList: some View {
        List {
            Section {
                ForEach(CatTrick.all) { trick in
                    trickRow(trick)
                }
            } header: {
                Label("猫の特技", systemImage: "star.circle.fill")
            }
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }

    @ViewBuilder
    private func trickRow(_ trick: CatTrick) -> some View {
        let isLearned = gameState.learnedTricks.contains(trick.id)
        let canLearn = gameState.affinityLevel >= trick.affinityRequired
        let progress: Double = {
            let current = Double(gameState.trickPractice[trick.id] ?? 0)
            return current / Double(trick.requiredPractice)
        }()

        Button {
            trickAction(trick)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isLearned ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 50, height: 50)
                    Text(trick.emoji)
                        .font(.title)
                        .grayscale(canLearn ? 0 : 1)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(trick.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(canLearn ? .primary : .secondary)
                        if isLearned {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                                .font(.caption)
                        }
                    }
                    Text(trick.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if !isLearned {
                        ProgressView(value: progress)
                            .tint(.orange)
                    }
                }

                Spacer()

                VStack(alignment: .trailing) {
                    if isLearned {
                        Text("披露")
                            .font(.caption.bold())
                            .foregroundStyle(.green)
                    } else if canLearn {
                        Text("練習")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                    } else {
                        Text("Lv.\(trick.affinityRequired)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    HStack(spacing: 2) {
                        CatEmoji(.coin, size: 10)
                        Text("\(Int(trick.coinReward))")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func trickAction(_ trick: CatTrick) {
        if gameState.learnedTricks.contains(trick.id) {
            if gameState.performTrick(trick) {
                trickResultMessage = "\(trick.name)を披露！+\(Int(trick.coinReward * 0.5))コイン！"
                showTrickResult = true
            }
        } else {
            if gameState.practiceTrick(trick) {
                let current = gameState.trickPractice[trick.id] ?? 0
                if gameState.learnedTricks.contains(trick.id) {
                    trickResultMessage = "\(trick.name)を習得！！"
                } else {
                    trickResultMessage = "練習中！(\(current)/\(trick.requiredPractice))"
                }
                showTrickResult = true
            } else {
                trickResultMessage = "親密度Lv.\(trick.affinityRequired)が必要です"
                showTrickResult = true
            }
        }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    // MARK: - Helpers

    private func ingredientIcon(for id: String) -> String {
        switch id {
        case "rice": return "ð"
        case "salmon": return "ð"
        case "egg": return "ð¥"
        case "tonkatsu": return "ð"
        default: return "ð±"
        }
    }

    private func boxIcon(for id: String) -> String {
        switch id {
        case "wooden": return "ðªµ"
        case "lacquer": return "ð¥"
        case "wappa": return "ðª£"
        default: return "ð¦"
        }
    }
}

// MARK: - 円形進捗インジケーター

private struct CircularProgress: View {
    let value: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(CozyColor.softPink.opacity(0.2), lineWidth: 5)
            Circle()
                .trim(from: 0, to: value)
                .stroke(CozyColor.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(value * 100))%")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(CozyColor.warmBrown)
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
