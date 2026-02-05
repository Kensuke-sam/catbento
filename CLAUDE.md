# CLAUDE.md - CozyIdleBento

## Project Context
猫がお弁当を作る放置ゲーム（iOS）。コインを貯めてキッチンをアップグレードし、猫・具材・弁当箱をコレクションする。オフラインでもコインが貯まる。

- **対象ユーザー**: iOS 17+を持つカジュアルゲーマー
- **開発者**: けん（個人開発）
- **ステータス**: MVP開発中（codex/mvp-fixesブランチ）

## Tech Stack
| 項目 | 技術 |
|------|------|
| 言語 | Swift 5.9+ |
| UI | SwiftUI + SpriteKit |
| 対象 | iOS 17+ |
| 永続化 | UserDefaults |
| IDE | Xcode 15+ |
| VCS | Git / GitHub |

## Directory Map
```
catbento/                      # Git root
├── .claude/                   # Claude Code設定
│   └── skills/                # プロジェクトスキル
├── CozyIdleBento/             # Xcodeプロジェクト
│   ├── CozyIdleBento.xcodeproj
│   └── CozyIdleBento/         # ソースコード
│       ├── CozyIdleBentoApp.swift   # エントリポイント
│       ├── ContentView.swift        # TabView（メインナビ）
│       ├── GameState.swift          # ゲーム状態管理
│       ├── CatalogData.swift        # カタログデータ定義
│       ├── KitchenScene.swift       # SpriteKitシーン（猫・弁当）
│       ├── HomeView.swift           # ホーム画面
│       ├── UpgradeView.swift        # 強化画面
│       ├── CollectionView.swift     # 図鑑画面
│       ├── SettingsView.swift       # 設定画面
│       └── Assets.xcassets/         # アセット
├── study/                     # 学習用（ミスログ等）
└── README.md
```

## Common Commands

### ビルド & 実行
```bash
# Xcodeで開く
open CozyIdleBento/CozyIdleBento.xcodeproj

# CLIビルド（シミュレータ向け）
xcodebuild -project CozyIdleBento/CozyIdleBento.xcodeproj \
  -scheme CozyIdleBento \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build

# シミュレータ起動
xcrun simctl boot "iPhone 15"
```

### Git操作（安全手順）
```bash
# 1. 状況確認
git status
git diff

# 2. ブランチ確認
git branch -v

# 3. 変更をステージ（個別指定推奨）
git add <file>

# 4. コミット
git commit -m "type: 説明"

# 5. プッシュ前に確認
git log --oneline -5
git push origin <branch>
```

## Git/Branch運用

### ブランチ戦略
- `main`: 安定版（直接pushしない）
- `codex/*`: 機能開発ブランチ
- PR経由でmainにマージ

### コミットメッセージ形式
```
type: 日本語で簡潔に説明

- feat: 新機能
- fix: バグ修正
- chore: 雑務（設定変更等）
- refactor: リファクタリング
```

### 事故回避チェックリスト
- [ ] `git status` で意図しないファイルがないか確認
- [ ] `.env` や credentials を含まないか確認
- [ ] force push は原則禁止（必要なら理由を明示）
- [ ] mainへの直接コミット禁止

## Coding Conventions

### Swift
- 命名: lowerCamelCase（変数・関数）、UpperCamelCase（型）
- 日本語コメントOK（UIテキストは日本語）
- `@Observable` でリアクティブ状態管理
- UserDefaultsのキーは文字列リテラルで統一

### SwiftUI / SpriteKit
- Viewは小さく分割
- `@State` / `@Binding` を適切に使い分け
- SpriteKitノードは論理的にグループ化

### エラー処理
- guard-let / if-let で早期リターン
- 致命的エラーのみ fatalError（開発時のみ）
- ユーザー向けエラーは日本語アラート

## Claudeの作業手順

### 基本フロー
1. **観察**: 関連ファイルを読み、現状を把握
2. **計画**: 変更内容を整理（大きな変更は事前に確認）
3. **実装**: 最小限の変更で目的を達成
4. **検証**: ビルド通るか、意図通りか確認
5. **要約**: 変更点を簡潔に報告

### 安全ルール
- 破壊的コマンド（rm -rf、reset --hard、force push等）は必ず事前確認
- 大量ファイル変更は事前に計画を共有
- わからないことは勝手に進めず質問（最大3つ）

### けん向け回答スタイル
1. **今の状況を一文で要約**
2. **次の一手を最大3つ**（実行手順）
3. **理由は短く**

- 指摘は最大2点まで、必ず改善策セット
- 確認質問は最大3つまで（足りなければ仮定→最後に確認）
- 筋トレ比喩OK（理解が進む場面で）
- 前置き短め、結論から

## Quick Reference

| やりたいこと | コマンド/操作 |
|-------------|--------------|
| プロジェクトを開く | `open CozyIdleBento/CozyIdleBento.xcodeproj` |
| 変更確認 | `git status && git diff` |
| 安全にコミット | `git add <file> && git commit -m "type: 説明"` |
| ブランチ一覧 | `git branch -v` |
| ログ確認 | `git log --oneline -10` |
