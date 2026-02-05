# AGENTS

## Project Context
- Cozy Idle Bento のリポジトリ。
- iOSアプリ本体は `CozyIdleBento/` 配下。iOS専用ルールは `CozyIdleBento/AGENTS.md` を参照。

## Tech Stack
- Swift（`*.swift`）
- Xcodeプロジェクト（`CozyIdleBento/CozyIdleBento.xcodeproj`）

## Directory Map
```
.
├── AGENTS.md
├── README.md
├── CozyIdleBento/
├── study/
└── .agents/skills/
```

## Common Commands
- まず `README.md` と各サブディレクトリの `AGENTS.md` を確認。
- iOSアプリの実行/テストは `CozyIdleBento/AGENTS.md` に記載。

## Git運用
- 基本: `git status` → `git diff` → `git switch -c <branch>` → `git add -p` → `git commit` → `git push` → PR
- 危険操作は理由・影響範囲・代替案を示し、事前確認必須。

## Coding Conventions
- 変更は小さく、意図が読める命名を優先。
- エラー時の挙動は明示（ログ or 返り値）にする。

## Agent Working Agreements
- 観察 → 計画 → 編集 → 検証 → 要約。
- 破壊的/不可逆操作は必ず事前確認。
- 質問は最大3つ。足りない場合は仮定を明記。

## けん向け返し方
1. 今の状況を一文で要約
2. 次の一手を最大3つ
3. 理由は短く
- 指摘は最大2点まで（改善策セット）
- 確認質問は最大3つ
