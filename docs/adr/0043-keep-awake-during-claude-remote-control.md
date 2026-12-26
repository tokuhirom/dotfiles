# ADR-0043: Claude Code の Remote Control 中は AC 接続時にスリープさせない

## ステータス
採用

## コンテキスト
Claude Code を Remote Control で外から操作していると、Mac がスリープしてセッションが途切れることがあった。
Claude Code は作業中だけ `caffeinate -i` を張るので、入力待ちになると `pmset` の `sleep` (1 分) で
すぐスリープしてしまう。Caffeine を常に有効にすると、バッテリー駆動時も含めてスリープしなくなり、電池を消耗する。

## 決定
Hammerspoon (`config/.hammerspoon/claude_keepawake.lua`) で 30 秒ごとに `~/.claude/sessions/*.json` を見て、
`bridgeSessionId` を持つ claude のプロセスが生きている間だけ `hs.caffeinate.set("system", true)` にする。

## 理由
- `system` の抑止 (`caffeinate -s` 相当) は macOS の仕様で AC 接続時にしか効かないので、
  「Remote Control 中かつ AC 接続時はスリープしない、バッテリー駆動時は普段どおりスリープ」がそのまま実現できる。
- Hammerspoon は常駐していて設定も dotfiles で管理しているので、LaunchAgent を増やさずに済む。
- `pmset` の `sleep` 自体を変えると、Claude を使っていないときもスリープしなくなる。

## 結果
- AC 接続中は、Remote Control のセッションがある限り蓋を閉じてもスリープしない。
- セッションファイルの形式は Claude Code の内部仕様なので、変わったら判定を直す必要がある。

## 追記 (2026-12-26): Caffeine をやめてメニューバーに統合

Caffeine は有効にしたまま忘れやすく、バッテリー駆動時も電池を消耗するのでアンインストールした。
代わりに `claude_keepawake.lua` でメニューバーに状態 (☕ / 💤) を出し、手動で
「1 時間スリープさせない」(`hs.caffeinate` の `displayIdle`) を選べるようにした。手動の抑止は時間が来たら自動で解除する。
