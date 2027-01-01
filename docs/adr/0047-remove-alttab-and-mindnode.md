# ADR-0047: AltTab と MindNode の利用をやめる

## ステータス
採用

## コンテキスト
AltTab は、ウィンドウ単位で切り替えるために使っていた。
その後、作業がターミナルの herdr (ADR-0033) に集約され、1 つのアプリで複数のウィンドウを開いて
細かく切り替えることが減った。2026 年 8 月に AltTab をアンインストールし、macOS 標準の
ウィンドウ切り替えに戻したが、`Brewfile` には `cask "alt-tab"` が残っていた。

MindNode も使わなくなったが、`Brewfile` に `mas "MindNode Classic"` が残っていた。

## 決定
`Brewfile` から `cask "alt-tab"` と `mas "MindNode Classic"` を削除する。

## 理由
- AltTab: ウィンドウの切り替えは macOS 標準の機能で足りている
- MindNode: 使っていない
- `Brewfile` に残っていると、`bin/brew-sync` を実行したときに再びインストールされる

## 結果
- `bin/brew-sync` で AltTab と MindNode がインストールされなくなる
- MindNode は App Store のアプリなので、マシンに残っている場合は手動で削除する
