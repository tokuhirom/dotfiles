# ADR-0044: aerospace / yabai / sketchybar / yay の利用をやめる

## ステータス
採用

## コンテキスト
ADR-0001 で Hammerspoon を導入し、将来的に aerospace から移行する可能性があるとしていた。
その後、アプリトグル、ウィンドウ配置、ランチャー (ADR-0042) を Hammerspoon で使うようになり、
aerospace と yabai (およびその設定で使う skhd) は使わなくなった。
sketchybar も、使ってみたがあまり便利ではなかったため使わなくなった。
yay も使わなくなったが、ラッパースクリプトだけが `bin/` に残っていた。

## 決定
- aerospace / yabai / skhd / sketchybar の設定を mise の `[dotfiles]` から外す
- これらに依存するスクリプト (`app-toggle`, `aerospace-focus-handler`, `yabai-focus.pl`) と
  `yay-*` を `bin/` から削除する
- 設定ファイルの実体 (`config/.config/aerospace/`, `config/.config/sketchybar/`, `config/.yabairc`, `config/.skhdrc`) は残す

## 理由
- macOS のウィンドウ操作は Hammerspoon で足りている
- 使わないスクリプトやリンクが残っていると、何が現役なのか分かりにくい
- 設定ファイルはまた使う可能性があるため、リポジトリの方針どおり残す

## 結果
- ショートカットキーの競合確認の対象は、aerospace ではなく Hammerspoon になる
- 適用済みのマシンに残っている symlink は、必要に応じて手動で削除する
