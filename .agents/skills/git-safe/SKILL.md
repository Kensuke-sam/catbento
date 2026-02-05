---
name: git-safe
description: Git操作を安全に進めるための手順とチェックを提示する。
---

# 目的
- 事故（履歴破壊・強制push・意図しない上書き）を防ぐ。

# 基本フロー
- `git status` → `git diff` → `git switch -c <branch>` → `git add -p` → `git commit` → `git push` → PR

# 事故回避チェックリスト
- `reset --hard` / `rebase` / `push --force` は理由・代替案・影響範囲を示し、事前確認を取る
- 変更が多いときは `git diff --stat` で規模確認
- 他人の変更がある場合は先に `git fetch` → 取り込み方針を説明
- 生成物や機密は `.gitignore` を確認

# 使い方例
- 「$git-safe で進め方を出して」
- 「安全なGit手順を教えて」
