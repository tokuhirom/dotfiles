# Hammerspoon

`~/.hammerspoon/` に symlink される (mise.macos.toml の `[dotfiles]`)。
設定を変えたら `Ctrl+Alt+R` でリロードする。

## ファイル

| ファイル | 内容 |
|---|---|
| `init.lua` | アプリトグル・ウィンドウ配置・ランチャーの読み込み |
| `launcher.lua` | ランチャー本体 (ADR-0042) |
| `quicklinks.lua` | ランチャーの QuickLink 定義 |
| `claude_keepawake.lua` | スリープ抑止とメニューバーのインジケーター (ADR-0043) |

## ショートカット

### ランチャー (ADR-0042)

| キー | 動作 |
|---|---|
| `Alt+Space` | ランチャーを開く / 閉じる |
| `Enter` | 選択した項目を開く |
| `Esc` | 閉じる |

- アプリ名で検索して起動する。前方一致 > 頭文字 (`vsc` → Visual Studio Code) > 部分一致 > あいまい一致の順。
  同じ一致度なら、よく起動するものが上に来る。
- 開いている間は IME をオフ (英数) にし、閉じたら元の入力ソースに戻す。
  使う入力ソースは `launcher.lua` の `ASCII_SOURCES` で、ABC → U.S. → Google 日本語入力の英数の順に探す。
- QuickLink は `quicklinks.lua` に書く。`{query}` を含むリンクは `キーワード 検索語` で開く。

| 入力例 | 動作 |
|---|---|
| `g hammerspoon` | Google 検索 |
| `gh dotfiles` | GitHub のリポジトリ検索 |
| `eow 単語` | 英辞郎で検索 |
| `tr hello` | Google 翻訳 |
| `cpan Moo` | MetaCPAN 検索 |
| `go chi` | pkg.go.dev 検索 |

キーワードだけを入れて選ぶと、`キーワード ` が入った状態で開き直すので続けて検索語を打てる。

### アプリトグル (`Ctrl+Alt+キー`)

| キー | アプリ |
|---|---|
| `t` | WezTerm |
| `b` | Google Chrome |
| `f` | Firefox |
| `g` | GoLand |
| `v` | Visual Studio Code |
| `m` | NoteBeam |
| `o` | Obsidian |
| `p` | Pike |
| `s` | Slack (サブモニター) |
| `l` | LINE (サブモニター) |
| `j` | Logseq (サブモニター) |
| `z` | zoom.us (サブモニター) |
| `c` | Calendar (サブモニター) |
| `1` | 1Password (サブモニター) |

最前面のアプリのキーを素早く連打すると、ウィンドウサイズが
左半分 → 右半分 → 中央 70% → 左 1/3 → 中央 1/3 → 右 1/3 → フルスクリーン と切り替わる。

### ウィンドウ配置 (`Ctrl+Alt+Shift+キー`)

| キー | 配置 |
|---|---|
| `z` / `x` | 左半分 / 右半分 |
| `a` / `s` / `d` | 左 / 中央 / 右 1/3 |
| `c` | 中央 70% |
| `f` | フルスクリーン |

### その他

| キー | 動作 |
|---|---|
| `Ctrl+Alt+R` | 設定をリロード |

## スリープ抑止 (ADR-0043)

メニューバーに ☕ (抑止中) / 💤 (抑止なし、普段どおりスリープする) を出す。Caffeine の代わり。

### 手動

- メニューバーの 💤 から「1 時間スリープさせない」を選ぶ。ディスプレイも消えない。
- 1 時間で自動的に解除される (切り忘れ防止)。メニューから延長・解除もできる。

### 自動 (Claude Code の Remote Control)

- Remote Control が有効な claude が動いている間、`hs.caffeinate` の `system` を有効にする (3 分ごとに確認)。
- `caffeinate -s` と同じく **AC 接続時だけ** 効く。蓋を閉じてもスリープしない。
- バッテリー駆動時や、Remote Control のセッションがないときは普段どおりスリープする。
- 判定: `~/.claude/sessions/<pid>.json` に `bridgeSessionId` があり、その pid の claude が生きていること。
- 状態の確認: `pmset -g assertions | grep hs.caffeinate`

## CLI

`init.lua` で `hs.ipc` を読み込んでいるので、CLI から Lua を実行できる:

```bash
/Applications/Hammerspoon.app/Contents/Frameworks/hs/hs -c 'return 1+1'
```
