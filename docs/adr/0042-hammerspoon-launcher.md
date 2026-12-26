# ADR-0042: Hammerspoon でランチャーと QuickLink を作る

## ステータス
採用

## コンテキスト
Raycast を Brewfile からコメントアウトした (未インストール) が、アプリを名前で起動するランチャーと、
よく開く URL や検索をキーワードで開く QuickLink 的な機能は欲しい。
Hammerspoon はすでにアプリトグル・ウィンドウ配置で使っている (ADR-0001)。

## 決定
Hammerspoon の `hs.chooser` でランチャーを自作する。

- `config/.hammerspoon/launcher.lua`: `Alt+Space` で開く。
  `/Applications` などをスキャンしてアプリを名前で絞り込み、起動する
  (前方一致 > 頭文字 > 部分一致 > あいまい一致、同順位は起動回数順。回数は `hs.settings` に保存)。
- `config/.hammerspoon/quicklinks.lua`: QuickLink の定義。`{query}` を含むリンクは
  `キーワード 検索語` で検索語を埋め込んで開く。
- ホットキーは aerospace / Hammerspoon の既存キー、Spotlight (`Cmd+Space`)、
  入力ソース切り替え (`Ctrl+Space`) と被らない `Alt+Space` にした。
- `hs.http.encodeForQuery` はこの環境で stack overflow を起こしたため、URL エンコードは自前で実装した。
- 動作確認のため `init.lua` で `hs.ipc` を読み込み、`hs` CLI から操作できるようにした。

## 理由
- Raycast ほどの機能は要らず、アプリ起動と URL を開くだけなら Hammerspoon で十分。
- 追加のアプリが不要で、設定 (リンク定義) を dotfiles で管理できる。

## 結果
- `Alt+Space` でランチャーが開く。QuickLink は `quicklinks.lua` を編集して `Ctrl+Alt+R` でリロードする。
- `cheat hammerspoon` で使い方を見られる。
