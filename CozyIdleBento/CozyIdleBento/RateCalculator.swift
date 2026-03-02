import Foundation

/// レート計算を担当する構造体
/// GameStateから分離して、計算ロジックをテスタブルにする
struct RateCalculator {
    
    // MARK: - Constants
    
    private enum Constants {
        static let baseRate: Double = 0.4
        static let levelRateBonus: Double = 0.12
        static let maxDynamicMultiplier: Double = 4.0
        static let affinityBonusCap: Double = 0.5
        static let affinityBonusDivisor: Double = 200.0
        static let supporterMultiplier: Double = 1.1
    }
    
    // MARK: - Rate Calculation
    
    /// 現在のレートを計算
    static func calculateCurrentRate(
        kitchenLevel: Int,
        catMultiplier: Double,
        boxMultiplier: Double,
        ingredientMultiplier: Double,
        affinity: Double,
        catMoodModifier: Double,
        costumeBonus: Double,
        isSupporter: Bool,
        boostMultiplier: Double,
        feverMultiplier: Double,
        comboMultiplier: Double,
        loginStreakMultiplier: Double,
        luckyTimeMultiplier: Double,
        fortuneMultiplier: Double
    ) -> Double {
        // 基本レート計算
        let levelRate = Constants.baseRate * (1.0 + Constants.levelRateBonus * Double(kitchenLevel))
        let equipmentMultiplier = catMultiplier * boxMultiplier * ingredientMultiplier
        
        // 動的倍率を組み合わせ
        var dynamicMultiplier = 1.0
        dynamicMultiplier *= affinityRateMultiplier(affinity: affinity)
        dynamicMultiplier *= catMoodModifier
        dynamicMultiplier *= (1.0 + costumeBonus)
        dynamicMultiplier *= isSupporter ? Constants.supporterMultiplier : 1.0
        dynamicMultiplier *= boostMultiplier
        dynamicMultiplier *= feverMultiplier
        dynamicMultiplier *= comboMultiplier
        dynamicMultiplier *= loginStreakMultiplier
        dynamicMultiplier *= luckyTimeMultiplier
        dynamicMultiplier *= fortuneMultiplier
        
        // 倍率上限を適用
        let cappedDynamic = min(dynamicMultiplier, Constants.maxDynamicMultiplier)
        return levelRate * equipmentMultiplier * cappedDynamic
    }
    
    /// 親密度による倍率（最大+50%）
    private static func affinityRateMultiplier(affinity: Double) -> Double {
        1.0 + min(affinity / Constants.affinityBonusDivisor, Constants.affinityBonusCap)
    }
    
    /// アップグレードコストを計算
    static func calculateUpgradeCost(kitchenLevel: Int) -> Double {
        50.0 * pow(1.30, Double(kitchenLevel))
    }
    
    /// ジェムでのアップグレードコストを計算
    static func calculateUpgradeGemCost(coins: Double, upgradeCost: Double) -> Int {
        let targetCost = upgradeCost.rounded(.up)
        let missing = max(0, targetCost - coins)
        guard missing > 0 else { return 0 }
        let chunk = max(1.0, targetCost * 0.2) // 20%単位でジェム換算
        return Int(ceil(missing / chunk))
    }
    
    /// オフライン収益を計算
    static func calculateOfflineEarnings(
        elapsed: TimeInterval,
        kitchenLevel: Int,
        catMultiplier: Double,
        boxMultiplier: Double,
        ingredientMultiplier: Double,
        isSupporter: Bool
    ) -> Double {
        var offlineRate = Constants.baseRate * (1.0 + Constants.levelRateBonus * Double(kitchenLevel))
        offlineRate *= catMultiplier * boxMultiplier * ingredientMultiplier
        if isSupporter {
            offlineRate *= Constants.supporterMultiplier
        }
        return offlineRate * elapsed
    }
}
