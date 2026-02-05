---
name: git-safe
description: Git操作を安全にガイドする。コミット、プッシュ、ブランチ操作、マージ、リベースなどGit関連の相談で自動発火。
---

# git-safe

Git操作を安全に行うためのガイド。事故を防ぎ、履歴をきれいに保つ。

## 基本フロー（この順番を守る）

### 1. 状況確認（必須）
```bash
git status                    # 何が変更されているか
git diff                      # 具体的な差分
git branch -v                 # 今どのブランチにいるか
```

### 2. 変更をステージ
```bash
git add <具体的なファイル名>   # 個別に追加（推奨）
# git add . は使わない（意図しないファイルが入る）
```

### 3. コミット
```bash
git commit -m "type: 説明"
```
**type一覧**: feat / fix / chore / refactor / docs / test

### 4. プッシュ前確認
```bash
git log --oneline -5          # 直近のコミット確認
git diff origin/<branch>      # リモートとの差分
```

### 5. プッシュ
```bash
git push origin <branch>
```

## 危険操作チェックリスト

以下のコマンドは **必ず事前確認** が必要：

| コマンド | 危険度 | 理由 |
|---------|-------|------|
| `git reset --hard` | 高 | 変更が消える |
| `git push --force` | 高 | リモート履歴が壊れる |
| `git rebase` | 中 | 履歴が書き換わる |
| `git clean -fd` | 高 | 未追跡ファイルが消える |
| `git checkout .` | 中 | 作業中の変更が消える |

### 安全な代替案

```bash
# reset --hard の代わりに
git stash                     # 一時退避（復元可能）

# force push の代わりに
git push --force-with-lease   # 他人の変更があれば失敗する

# checkout . の代わりに
git diff                      # まず差分を確認
git stash                     # 退避してから作業
```

## よくあるシナリオ

### コンフリクト解消
```bash
git fetch origin
git rebase origin/main        # または git merge origin/main
# コンフリクトを修正
git add <修正したファイル>
git rebase --continue         # または git commit
```

### 直前のコミットを修正
```bash
git add <追加の修正>
git commit --amend            # 直前のコミットに追加
# 注意: プッシュ済みなら --force-with-lease が必要
```

### ブランチを間違えた
```bash
git stash                     # 変更を退避
git checkout <正しいブランチ>
git stash pop                 # 変更を復元
```

### やらかした時
```bash
git reflog                    # 履歴を確認
git reset --hard HEAD@{n}     # n番目の状態に戻す
```

## PR作成の流れ

```bash
# 1. 最新を取得
git fetch origin

# 2. mainから最新を取り込む
git rebase origin/main

# 3. プッシュ
git push origin <branch>

# 4. PR作成
gh pr create --title "タイトル" --body "説明"
```

## 事故回避チェックリスト

コミット前に確認：
- [ ] `git status` で意図しないファイルがないか
- [ ] `.env` や credentials が含まれていないか
- [ ] 大きすぎるファイル（画像、バイナリ）がないか

プッシュ前に確認：
- [ ] `git log` でコミット内容が正しいか
- [ ] 正しいブランチにいるか
- [ ] mainへの直接プッシュではないか

## 禁止事項
- `main`/`master` への直接プッシュ
- `--force` プッシュ（`--force-with-lease` を使う）
- コミットメッセージなしのコミット
- `.gitignore` 無視してのコミット
