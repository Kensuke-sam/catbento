# 🍱 CozyIdleBento（コージーアイドル弁当）

猫が弁当を作る癒し放置ゲーム for iOS

![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![iOS](https://img.shields.io/badge/iOS-17+-blue)
![SpriteKit](https://img.shields.io/badge/SpriteKit-2D-green)

## 📖 概要

CozyIdleBentoは、かわいい猫シェフが弁当を作り、コインを稼いでくれる放置系ゲームです。
アプリを閉じている間も猫が働いてくれます（最大8時間分）。

## ✨ MVP機能

- **🏠 ホーム画面**: SpriteKitで描かれたキッチンで猫が弁当作り
- **⬆️ 強化画面**: キッチンレベルを上げて収益アップ
- **📚 図鑑画面**: 猫・具材・弁当箱を選択してボーナス獲得
- **⚙️ 設定画面**: BGM/SE切り替え、データ初期化

### ゲームシステム

| 機能           | 説明                                 |
| -------------- | ------------------------------------ |
| 放置収益       | 毎秒コインが自動で増加               |
| オフライン報酬 | アプリを閉じても最大8時間分の収益    |
| タップブースト | キッチンをタップで10秒間+50%ブースト |
| アップグレード | キッチンレベルで収益速度アップ       |

## 🚀 起動方法

### 必要環境

- Xcode 15.0+
- iOS 17.0+
- macOS Ventura以降

### ビルド手順

```bash
# 1. プロジェクトを開く
open CozyIdleBento.xcodeproj

# 2. シミュレータまたは実機を選択してRun (⌘R)
```

### コマンドラインビルド

```bash
xcodebuild -scheme CozyIdleBento \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build
```

## 📱 スクリーンショット

> TODO: スクリーンショットを追加

| ホーム | 強化 | 図鑑 | 設定 |
| :----: | :--: | :--: | :--: |
|   🏠   |  ⬆️  |  📚  |  ⚙️  |

## 🛠 技術スタック

- **UI**: SwiftUI
- **2D Graphics**: SpriteKit (SpriteView)
- **データ永続化**: UserDefaults
- **対応OS**: iOS 17+

## 📁 プロジェクト構成

```
CozyIdleBento/
├── CozyIdleBentoApp.swift  # エントリポイント
├── ContentView.swift       # TabView
├── HomeView.swift          # ホーム画面
├── KitchenScene.swift      # SpriteKitシーン
├── GameState.swift         # ゲーム状態管理
├── UpgradeView.swift       # 強化画面
├── CollectionView.swift    # 図鑑画面
├── SettingsView.swift      # 設定画面
└── CatalogData.swift       # カタログデータ
```

## 📄 ライセンス

MIT License
