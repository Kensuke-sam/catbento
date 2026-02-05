# AGENTS (iOS)

## Project Context
- Cozy Idle Bento のiOSアプリ（SwiftUI + SpriteKit）。

## Tech Stack
- iOS 17+
- SwiftUI
- SpriteKit
- UserDefaults
- Xcodeプロジェクト: `CozyIdleBento.xcodeproj`

## Directory Map
```
CozyIdleBento/
├── AGENTS.md
├── CozyIdleBento.xcodeproj
└── CozyIdleBento/
```

## Common Commands
- 起動: Xcodeで `CozyIdleBento.xcodeproj` を開き、iOS 17+ シミュレータで Build & Run
- テスト: Xcodeで Product > Test（Cmd+U）
- スキーム確認コマンド例: `xcodebuild -list -project CozyIdleBento.xcodeproj`

## Coding Conventions
- 型はPascalCase、変数/関数はlowerCamelCase。
- 1ファイル1役割、状態は `GameState` に集約して明示的に渡す。
