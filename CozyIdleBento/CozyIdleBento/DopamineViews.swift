import SwiftUI
import StoreKit

// MARK: - サプライズ演出オーバーレイ

struct SurpriseOverlay: View {
    let event: SurpriseEvent
    var onDismiss: () -> Void

    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var showParticles = false

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            // パーティクル
            if showParticles {
                ParticleView(emoji: event.emoji)
            }

            // メインコンテンツ
            VStack(spacing: 20) {
                Text(event.emoji)
                    .font(.system(size: 80))
                    .scaleEffect(scale)

                Text("â¨ サプライズ！ â¨")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                Text(event.message)
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                HStack(spacing: 16) {
                    Label("+\(Int(event.coinReward))", systemImage: "circle.fill")
                        .foregroundStyle(.yellow)
                    Label(event.rarity.rawValue.uppercased(), systemImage: "star.fill")
                        .foregroundStyle(rarityColor)
                }
                .font(.headline)
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(Capsule())

                Button {
                    onDismiss()
                } label: {
                    Text("わーい！")
                        .font(.headline)
                        .frame(width: 200)
                        .padding()
                        .background(
                            LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.top)
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.2
                opacity = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.3)) {
                    scale = 1.0
                }
                showParticles = true
            }

            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }

    private var rarityColor: Color {
        switch event.rarity {
        case .common: return .gray
        case .rare: return .blue
        case .superRare: return .purple
        case .legendary: return .orange
        }
    }
}

// MARK: - フィーバーオーバーレイ

struct FeverOverlay: View {
    let multiplier: Double
    let timeRemaining: Int

    @State private var pulse = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.orange.opacity(0.25),
                    Color.pink.opacity(0.25),
                    Color.yellow.opacity(0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ParticleView(emoji: "â¨")

            VStack(spacing: 6) {
                Text("ð¥ FEVER TIME ð¥")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.25), radius: 4)

                Text("x\(String(format: "%.1f", multiplier))")
                    .font(.headline.bold())
                    .foregroundStyle(.yellow)

                if timeRemaining > 0 {
                    Text("\(timeRemaining)秒")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
            .scaleEffect(pulse ? 1.03 : 0.97)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
        }
        .allowsHitTesting(false)
        .onAppear {
            pulse = true
        }
    }
}

// MARK: - パーティクルビュー

struct ParticleView: View {
    let emoji: String
    @State private var particles: [(id: UUID, x: CGFloat, y: CGFloat, rotation: Double)] = []

    var body: some View {
        ZStack {
            ForEach(particles, id: \.id) { particle in
                Text(emoji)
                    .font(.system(size: 30))
                    .rotationEffect(.degrees(particle.rotation))
                    .position(x: particle.x, y: particle.y)
            }
        }
        .onAppear {
            for _ in 0..<15 {
                let particle = (
                    id: UUID(),
                    x: CGFloat.random(in: 50...350),
                    y: CGFloat.random(in: 100...600),
                    rotation: Double.random(in: 0...360)
                )
                particles.append(particle)
            }
        }
    }
}

// MARK: - 記念日シート

struct AnniversarySheet: View {
    let anniversary: Anniversary
    var onClaim: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var showConfetti = false

    var body: some View {
        VStack(spacing: 24) {
            Text(anniversary.emoji)
                .font(.system(size: 100))

            Text("ð \(anniversary.title) ð")
                .font(.title.bold())
                .foregroundStyle(.primary)

            Text("一緒に過ごした日: \(anniversary.days)日目")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(anniversary.message)
                .font(.body)
                .italic()
                .foregroundStyle(.pink)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(spacing: 12) {
                HStack {
                    Text("ð°")
                    Text("+\(Int(anniversary.coinReward)) コイン")
                        .font(.headline)
                }
                HStack {
                    Text("â¤ï¸")
                    Text("+\(Int(anniversary.affinityReward)) 親密度")
                        .font(.headline)
                }
            }
            .padding()
            .background(Color.yellow.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                onClaim()
                dismiss()
            } label: {
                Text("受け取る！")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.orange, .pink], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

// MARK: - 特技練習ビュー

struct TrickPracticeView: View {
    var gameState: GameState
    @State private var selectedTrick: CatTrick?
    @State private var showResult = false
    @State private var resultMessage = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CatTrick.all) { trick in
                        TrickRow(
                            trick: trick,
                            gameState: gameState,
                            onTap: { trickAction(trick) }
                        )
                    }
                } header: {
                    Text("ðª 猫の特技")
                }
            }
            .navigationTitle("特技練習")
            .alert("結果", isPresented: $showResult) {
                Button("OK") { }
            } message: {
                Text(resultMessage)
            }
        }
    }

    private func trickAction(_ trick: CatTrick) {
        if gameState.learnedTricks.contains(trick.id) {
            // 習得済み→披露
            if gameState.performTrick(trick) {
                resultMessage = "ð \(trick.name)を披露！+\(Int(trick.coinReward * 0.5))コイン！"
                showResult = true
            }
        } else {
            // 未習得→練習
            if gameState.practiceTrick(trick) {
                let current = gameState.trickPractice[trick.id] ?? 0
                if gameState.learnedTricks.contains(trick.id) {
                    resultMessage = "ð \(trick.name)を習得！！"
                } else {
                    resultMessage = "練習中！(\(current)/\(trick.requiredPractice))"
                }
                showResult = true
            } else {
                resultMessage = "親密度Lv.\(trick.affinityRequired)が必要です"
                showResult = true
            }
        }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}

// MARK: - 特技行

private struct TrickRow: View {
    let trick: CatTrick
    let gameState: GameState
    let onTap: () -> Void

    private var isLearned: Bool {
        gameState.learnedTricks.contains(trick.id)
    }

    private var canLearn: Bool {
        gameState.affinityLevel >= trick.affinityRequired
    }

    private var progress: Double {
        let current = Double(gameState.trickPractice[trick.id] ?? 0)
        return current / Double(trick.requiredPractice)
    }

    var body: some View {
        Button(action: onTap) {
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
                            .font(.headline)
                            .foregroundStyle(canLearn ? .primary : .secondary)

                        if isLearned {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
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
                    Text("ð° \(Int(trick.coinReward))")
                        .font(.caption2)
                        .foregroundStyle(.yellow)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ドーパミンショップ

struct DopamineShopView: View {
    var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var storeProductsByID: [String: Product] = [:]
    @State private var isLoadingStoreProducts = false
    @State private var isPurchasing = false
    @State private var transactionUpdatesTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("所持")) {
                    statRow(title: "コイン", value: formattedCoins, emoji: "ð°")
                    statRow(title: "ジェム", value: "\(gameState.gems)", emoji: "ð")
                    statRow(title: "チケット", value: "\(gameState.feverTickets)", emoji: "ð«")

                    if gameState.isSupporter {
                        HStack {
                            Label("サポーター", systemImage: "star.fill")
                                .foregroundStyle(.orange)
                            Spacer()
                            Text("有効")
                                .foregroundStyle(.green)
                        }
                    }
                }

                Section {
                    ForEach(FeverExchange.all) { exchange in
                        Button {
                            purchaseExchange(exchange)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(exchange.name)
                                        .font(.headline)
                                    Text(exchange.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("ð \(exchange.gemCost)")
                                        .font(.subheadline.bold())
                                    if exchange.tickets > 0 {
                                        Text("ð« +\(exchange.tickets)")
                                            .font(.caption2)
                                            .foregroundStyle(.orange)
                                    } else {
                                        Text("â¡ï¸ +\(Int(exchange.dopamineBonus))")
                                            .font(.caption2)
                                            .foregroundStyle(.pink)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .disabled(gameState.gems < exchange.gemCost)
                    }
                } header: {
                    Text("â¡ï¸ フィーバー交換")
                } footer: {
                    Text("ðはサポーターパックで入手できます")
                }

                Section {
                    ForEach(TimeSkipOffer.all) { offer in
                        Button {
                            purchaseTimeSkip(offer)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(offer.name)
                                        .font(.headline)
                                    Text(offer.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("ð \(offer.gemCost)")
                                        .font(.subheadline.bold())
                                    Text(offer.durationLabel)
                                        .font(.caption2)
                                        .foregroundStyle(.blue)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .disabled(gameState.gems < offer.gemCost)
                    }
                } header: {
                    Text("â³ 時短スキップ")
                } footer: {
                    Text("短いセッションで「あと少し」を作りやすくします")
                }

                Section {
                    ForEach(GemBoostOffer.all) { offer in
                        Button {
                            purchaseGemBoost(offer)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(offer.name)
                                        .font(.headline)
                                    Text(offer.description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("ð \(offer.gemCost)")
                                        .font(.subheadline.bold())
                                    Text("x\(String(format: "%.1f", offer.multiplier)) / \(offer.durationLabel)")
                                        .font(.caption2)
                                        .foregroundStyle(.teal)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .disabled(gameState.gems < offer.gemCost)
                    }
                } header: {
                    Text("ð ジェムブースト")
                } footer: {
                    Text("短時間で一気に稼げる加速ブースト")
                }

                Section {
                    ForEach(SupporterPack.all) { pack in
                        Button {
                            Task {
                                await purchasePack(pack)
                            }
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(pack.name)
                                            .font(.headline)
                                        if pack.isBestValue {
                                            Text("おすすめ")
                                                .font(.caption.bold())
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.orange.opacity(0.2))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    Text(pack.note)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(priceLabel(for: pack))
                                        .font(.subheadline.bold())
                                    Text("ð +\(pack.gems) / ð« +\(pack.tickets)")
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .disabled(isPurchasing || storeProductsByID[pack.productId] == nil)
                    }
                } header: {
                    Text("ð サポーターパック")
                } footer: {
                    Text(supporterPackFooterText)
                }

                Section {
                    Text("・コイン獲得 +10%")
                    Text("・フィーバー倍率アップ")
                    Text("・フィーバー時間 +5秒")
                } header: {
                    Text("サポーター特典")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .navigationTitle("ドーパミンショップ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("再同期") {
                        Task {
                            await syncPurchases()
                        }
                    }
                    .disabled(isPurchasing)
                }
            }
            .alert("ショップ", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
            .task {
                await setupStoreKit()
            }
            .onDisappear {
                transactionUpdatesTask?.cancel()
                transactionUpdatesTask = nil
            }
        }
    }

    private func statRow(title: String, value: String, emoji: String) -> some View {
        HStack {
            Text(emoji)
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.headline)
        }
    }

    private var formattedCoins: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(gameState.coins))) ?? "\(Int(gameState.coins))"
    }

    private var supporterPackFooterText: String {
        if isLoadingStoreProducts {
            return "App Storeの商品情報を取得中..."
        }
        if storeProductsByID.isEmpty {
            return "商品情報を取得できません。Product ID設定を確認してください。"
        }
        return "価格はApp Store Connectの設定から自動表示されます"
    }

    private func priceLabel(for pack: SupporterPack) -> String {
        storeProductsByID[pack.productId]?.displayPrice ?? pack.priceLabel
    }

    @MainActor
    private func setupStoreKit() async {
        startTransactionUpdates()
        await loadStoreProducts()
        await processCurrentEntitlements()
    }

    @MainActor
    private func startTransactionUpdates() {
        guard transactionUpdatesTask == nil else { return }
        transactionUpdatesTask = Task {
            for await update in StoreKit.Transaction.updates {
                guard !Task.isCancelled else { break }
                await applyTransaction(update, showSuccessAlert: true)
            }
        }
    }

    @MainActor
    private func loadStoreProducts() async {
        guard !isLoadingStoreProducts else { return }
        isLoadingStoreProducts = true
        defer { isLoadingStoreProducts = false }

        do {
            let products = try await Product.products(for: SupporterPack.productIds)
            storeProductsByID = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
        } catch {
            alertMessage = "商品情報の取得に失敗しました: \(error.localizedDescription)"
            showAlert = true
        }
    }

    @MainActor
    private func purchasePack(_ pack: SupporterPack) async {
        guard !isPurchasing else { return }

        if storeProductsByID[pack.productId] == nil {
            await loadStoreProducts()
        }
        guard let product = storeProductsByID[pack.productId] else {
            alertMessage = "商品情報が見つかりません: \(pack.productId)"
            showAlert = true
            return
        }

        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                await applyTransaction(verification, showSuccessAlert: true)
            case .pending:
                alertMessage = "購入は保留中です。承認後に自動反映されます。"
                showAlert = true
            case .userCancelled:
                break
            @unknown default:
                alertMessage = "購入状態を判定できませんでした。"
                showAlert = true
            }
        } catch {
            alertMessage = "購入に失敗しました: \(error.localizedDescription)"
            showAlert = true
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }

    @MainActor
    private func syncPurchases() async {
        do {
            try await AppStore.sync()
            await processCurrentEntitlements()
            alertMessage = "購入情報を再同期しました。"
            showAlert = true
        } catch {
            alertMessage = "再同期に失敗しました: \(error.localizedDescription)"
            showAlert = true
        }
    }

    @MainActor
    private func processCurrentEntitlements() async {
        for await entitlement in StoreKit.Transaction.currentEntitlements {
            await applyTransaction(entitlement, showSuccessAlert: false)
        }
    }

    @MainActor
    private func applyTransaction(
        _ result: VerificationResult<StoreKit.Transaction>,
        showSuccessAlert: Bool
    ) async {
        do {
            let transaction = try checkVerified(result)
            let alreadyProcessed = gameState.hasProcessedStoreTransaction(transaction.id)
            let applied = gameState.applyStorePurchase(
                productId: transaction.productID,
                transactionId: transaction.id
            )

            if applied || alreadyProcessed {
                await transaction.finish()
            } else {
                if showSuccessAlert {
                    alertMessage = "未対応の商品IDです。設定確認後に再試行してください。"
                    showAlert = true
                }
                return
            }

            guard applied, showSuccessAlert else { return }

            let packName = SupporterPack.pack(forProductID: transaction.productID)?.name ?? "サポーターパック"
            alertMessage = "購入完了: \(packName)"
            showAlert = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            if showSuccessAlert {
                alertMessage = "購入検証に失敗しました。ネットワークやサインイン状態を確認してください。"
                showAlert = true
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }

    private func purchaseExchange(_ exchange: FeverExchange) {
        if gameState.purchaseFeverExchange(exchange) {
            alertMessage = "交換完了: \(exchange.name)"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } else {
            alertMessage = "ðが足りません"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
        showAlert = true
    }

    private func purchaseTimeSkip(_ offer: TimeSkipOffer) {
        if let earned = gameState.purchaseTimeSkip(offer) {
            alertMessage = "時短完了: +\(formatCoins(earned)) コイン"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } else {
            alertMessage = "ðが足りません"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
        showAlert = true
    }

    private func purchaseGemBoost(_ offer: GemBoostOffer) {
        if gameState.purchaseGemBoost(offer) {
            alertMessage = "ブースト開始: \(offer.name)"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } else {
            alertMessage = "ðが足りません"
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
        showAlert = true
    }

    private func formatCoins(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: Int(value))) ?? "\(Int(value))"
    }
}

// MARK: - レインボーラッシュ演出

struct RainbowRushOverlay: View {
    let rush: RainbowRush
    
    @State private var rainbowPhase: Double = 0
    @State private var scale: CGFloat = 0.5
    
    var body: some View {
        ZStack {
            // レインボー背景
            LinearGradient(
                colors: [
                    Color.red.opacity(0.3),
                    Color.orange.opacity(0.3),
                    Color.yellow.opacity(0.3),
                    Color.green.opacity(0.3),
                    Color.blue.opacity(0.3),
                    Color.purple.opacity(0.3)
                ],
                startPoint: UnitPoint(x: rainbowPhase, y: 0),
                endPoint: UnitPoint(x: rainbowPhase + 1, y: 1)
            )
            .ignoresSafeArea()
            
            // パーティクル
            ForEach(0..<20, id: \.self) { i in
                CatEmoji(.sparkle, size: CGFloat.random(in: 20...40))
                    .position(
                        x: CGFloat.random(in: 50...350),
                        y: CGFloat.random(in: 100...600)
                    )
                    .opacity(Double.random(in: 0.5...1.0))
            }
            
            VStack(spacing: 12) {
                CatEmoji(.rainbow, size: 60)
                    .scaleEffect(scale)
                
                Text(rush.type.displayName)
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.red, .orange, .yellow, .green, .blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 4)
                
                Text("x\(String(format: "%.1f", rush.multiplier))")
                    .font(.title.bold())
                    .foregroundStyle(.white)
                
                Text("\(rush.remainingSeconds)秒")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                scale = 1.2
            }
            withAnimation(.easeInOut(duration: 0.3).delay(0.5)) {
                scale = 1.0
            }
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                rainbowPhase = 1
            }
        }
    }
}

// MARK: - ミラクルドロップ表示

struct MiracleDropView: View {
    let drop: MiracleDrop
    let onClaim: () -> Void
    
    @State private var bounce = false
    @State private var glow = false
    
    var body: some View {
        Button(action: onClaim) {
            ZStack {
                // グロー背景
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [dropColor.opacity(0.6), dropColor.opacity(0)],
                            center: .center,
                            startRadius: 10,
                            endRadius: 60
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(glow ? 1.2 : 1.0)
                
                VStack(spacing: 4) {
                    dropIcon
                        .font(.system(size: 50))
                    
                    Text(drop.type.displayName)
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(dropColor.opacity(0.8))
                        .clipShape(Capsule())
                    
                    Text("タップ!")
                        .font(.caption.bold())
                        .foregroundStyle(dropColor)
                }
            }
            .scaleEffect(bounce ? 1.1 : 1.0)
            .position(drop.position)
        }
        .buttonStyle(.plain)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                bounce = true
            }
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                glow = true
            }
        }
    }
    
    @ViewBuilder
    private var dropIcon: some View {
        switch drop.type {
        case .diamondChest:
            CatEmoji(.gem, size: 50)
        case .goldenCat:
            CatEmoji(.cat, size: 50)
        case .mysteryBox:
            CatEmoji(.gift, size: 50)
        case .luckyClover:
            CatEmoji(.star, size: 50)
        case .shootingStar:
            CatEmoji(.sparkle, size: 50)
        case .legendaryOrb:
            CatEmoji(.crown, size: 50)
        }
    }
    
    private var dropColor: Color {
        switch drop.type {
        case .diamondChest: return .cyan
        case .goldenCat: return .yellow
        case .mysteryBox: return .purple
        case .luckyClover: return .green
        case .shootingStar: return .orange
        case .legendaryOrb: return .pink
        }
    }
}

// MARK: - ミラクル報酬表示

struct MiracleRewardOverlay: View {
    let dropType: MiracleDrop.DropType
    let coins: Int
    let gems: Int
    
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                CatEmoji(.party, size: 60)
                
                Text("MIRACLE!")
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text(dropType.displayName)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                HStack(spacing: 24) {
                    HStack(spacing: 4) {
                        CatEmoji(.coin, size: 24)
                        Text("+\(coins)")
                            .font(.title3.bold())
                            .foregroundStyle(.yellow)
                    }
                    
                    if gems > 0 {
                        HStack(spacing: 4) {
                            CatEmoji(.gem, size: 24)
                            Text("+\(gems)")
                                .font(.title3.bold())
                                .foregroundStyle(.cyan)
                        }
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

// MARK: - メガスロットView

struct MegaSlotResultView: View {
    let result: MegaSlot.SpinResult
    
    @State private var showSymbols = [false, false, false]
    @State private var showReward = false
    
    var body: some View {
        VStack(spacing: 20) {
            // スロットシンボル
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { index in
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black.opacity(0.3))
                            .frame(width: 70, height: 70)
                        
                        if showSymbols[index] {
                            CatEmoji(result.symbols[index], size: 40)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
            }
            
            // 結果
            if showReward && result.isMatch {
                VStack(spacing: 8) {
                    Text(result.reward.message)
                        .font(.title.bold())
                        .foregroundStyle(result.reward.isMegaJackpot ? 
                            AnyShapeStyle(LinearGradient(colors: [.yellow, .orange, .red], startPoint: .leading, endPoint: .trailing)) :
                            AnyShapeStyle(Color.white))
                    
                    HStack(spacing: 16) {
                        HStack(spacing: 4) {
                            CatEmoji(.coin, size: 20)
                            Text("+\(result.reward.coins)")
                                .font(.headline)
                                .foregroundStyle(.yellow)
                        }
                        
                        if result.reward.gems > 0 {
                            HStack(spacing: 4) {
                                CatEmoji(.gem, size: 20)
                                Text("+\(result.reward.gems)")
                                    .font(.headline)
                                    .foregroundStyle(.cyan)
                            }
                        }
                    }
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding()
        .onAppear {
            // シンボルを順番に表示
            for i in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.3) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        showSymbols[i] = true
                    }
                }
            }
            // 報酬表示
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.spring(response: 0.4)) {
                    showReward = true
                }
            }
        }
    }
}

// MARK: - 超興奮タイム演出

struct UltraExciteOverlay: View {
    let exciteTime: UltraExciteTime
    
    @State private var pulse = false
    @State private var sparklePositions: [CGPoint] = []
    
    var body: some View {
        ZStack {
            // 背景エフェクト
            RadialGradient(
                colors: [
                    Color.purple.opacity(0.4),
                    Color.pink.opacity(0.3),
                    Color.orange.opacity(0.2),
                    Color.clear
                ],
                center: .center,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            .scaleEffect(pulse ? 1.1 : 1.0)
            
            // スパークル
            ForEach(0..<15, id: \.self) { i in
                CatEmoji(.sparkle, size: 30)
                    .position(sparklePositions.indices.contains(i) ? sparklePositions[i] : .zero)
                    .opacity(Double.random(in: 0.5...1.0))
            }
            
            VStack(spacing: 16) {
                HStack(spacing: 4) {
                    CatEmoji(.fire, size: 30)
                    Text("ULTRA EXCITE!")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.pink, .orange, .yellow],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    CatEmoji(.fire, size: 30)
                }
                .shadow(color: .black.opacity(0.3), radius: 4)
                
                // 有効ボーナス一覧
                HStack(spacing: 8) {
                    ForEach(exciteTime.bonuses, id: \.displayName) { bonus in
                        Text(bonus.displayName)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                LinearGradient(
                                    colors: [.pink, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(Capsule())
                    }
                }
                
                Text("\(exciteTime.remainingSeconds)秒")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            // スパークル位置を初期化
            for _ in 0..<15 {
                sparklePositions.append(CGPoint(
                    x: CGFloat.random(in: 50...350),
                    y: CGFloat.random(in: 100...600)
                ))
            }
            
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

// MARK: - ストリークボーナス表示

struct StreakBonusIndicator: View {
    let name: String
    let multiplier: Double
    
    @State private var scale: CGFloat = 0.5
    
    var body: some View {
        HStack(spacing: 6) {
            CatEmoji(.bolt, size: 16)
            Text(name)
                .font(.caption.bold())
            Text("x\(String(format: "%.1f", multiplier))")
                .font(.caption2)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            LinearGradient(
                colors: colorForName,
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(Capsule())
        .scaleEffect(scale)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.0
            }
        }
    }
    
    private var colorForName: [Color] {
        switch name {
        case "Good": return [.green, .teal]
        case "Great": return [.blue, .cyan]
        case "Excellent": return [.purple, .pink]
        case "Amazing": return [.orange, .red]
        case "GODLIKE": return [.red, .orange, .yellow]
        default: return [.gray, .secondary]
        }
    }
}

// MARK: - コンボフィーバー演出

struct ComboFeverOverlay: View {
    let reward: ComboFever.ComboFeverReward
    
    @State private var scale: CGFloat = 0.3
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                HStack(spacing: 8) {
                    CatEmoji(.fire, size: 40)
                    CatEmoji(.bolt, size: 40)
                    CatEmoji(.fire, size: 40)
                }
                
                Text(reward.name)
                    .font(.system(size: 32, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.orange, .pink, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                if showContent {
                    VStack(spacing: 8) {
                        Text("x\(String(format: "%.1f", reward.multiplier)) / \(Int(reward.duration))秒")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                CatEmoji(.coin, size: 20)
                                Text("+\(reward.coins)")
                                    .foregroundStyle(.yellow)
                            }
                            
                            if reward.gems > 0 {
                                HStack(spacing: 4) {
                                    CatEmoji(.gem, size: 20)
                                    Text("+\(reward.gems)")
                                        .foregroundStyle(.cyan)
                                }
                            }
                        }
                        .font(.headline)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(scale)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                scale = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.3)) {
                    showContent = true
                }
            }
        }
    }
}

#Preview {
    SurpriseOverlay(event: .rainbowCat) { }
}

