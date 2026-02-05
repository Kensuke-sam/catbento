---
name: ubuntu-ops-safe
description: Ubuntu運用や設定変更前の安全チェックをしたいときに使う。
---

# 目的
- SSHやネットワーク設定の事故を防ぐ。

# 安全チェックリスト
- 事前に現状確認（`ip a`、`systemctl status`、`df -h`）
- 変更は差分提示 → 確認 → 適用
- 再起動が必要なら影響範囲と戻し手順を説明

# 使い方例
- 「$ubuntu-ops-safe でチェックして」
