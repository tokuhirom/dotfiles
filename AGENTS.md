# dotfiles プロジェクト用 AI エージェント指示

## 基本ルール

### ドキュメント言語
- **すべてのドキュメントは日本語で記述すること**
- README.md、各種設定ファイルの説明文など、すべて日本語で書く
- コード内のコメントも日本語を推奨

### 設定ファイルの保持
- **アプリをアンインストールしても設定ファイル（`config/.config/` 以下）は残す**
- また使う可能性があるため、設定ファイルは削除しない

## プロジェクト構造

このプロジェクトは **mise bootstrap** と **Homebrew** で管理されている (ADR-0027)。

```
dotfiles/
├── setup.sh               # セットアップの入口（mise bootstrap -E <os> を呼ぶ）
├── mise.toml              # bootstrap / 共通 dotfiles 定義（ADR-0027）
├── mise.macos.toml        # macOS 固有 dotfiles
├── mise.linux.toml        # Linux 固有 dotfiles
├── Brewfile               # Homebrew パッケージ定義（CLI, GUI, Mac App Store）
├── config/                # dotfiles の実体（mise [dotfiles] でリンク）
├── bin/                   # カスタムスクリプト
├── setup/                 # OS セットアップスクリプト（bootstrap タスクから呼ぶ）
├── cheat/                 # チートシート（cheat コマンド用）
└── docs/adr/              # 設計判断の記録
```

dotfiles の symlink 定義を追加・変更したら、`config/` 配下に実体を置いた上で
`mise.toml`（共通）または `mise.{macos,linux}.toml`（OS 固有）の `[dotfiles]` に
エントリを追加する。`mise dotfiles status -E <os>` で適用状態を確認できる。

## パッケージ管理

**ADR-0015: macOS では Homebrew を優先する**

### パッケージの追加場所

| 種類 | 追加先 | 例 |
|------|--------|-----|
| CLI ツール | `Brewfile` の `brew` | fzf, ripgrep, bat |
| GUI アプリ（Cask） | `Brewfile` の `cask` | wezterm, 1password |
| Mac App Store | `Brewfile` の `mas` | Xcode, LINE |

### Homebrew の適用

```bash
# Brewfile を同期（インストール + 不要パッケージ削除）
bin/brew-sync
```

## 主要な設定ファイルのパス

- **aerospace**: `config/.config/aerospace/aerospace.toml`
- **sketchybar**: `config/.config/sketchybar/sketchybarrc`
- **zellij**: `config/.config/zellij/config.kdl`
- **wezterm**: `config/.config/wezterm/wezterm.lua`
- **zsh**: `config/.zshrc`
- **neovim**: `config/.config/nvim/`

## ショートカットキーの設定

ショートカットキーを設定する際は、aerospace のキーバインドと競合しないように注意すること。

aerospace で使用中のキー:
- `Alt + h/j/k/l` - フォーカス移動
- `Alt + Shift + h/j/k/l` - ウィンドウ移動
- `Alt + 1/2` - ワークスペース切り替え
- `Alt + Shift + 1/2/0` - ウィンドウをワークスペースに移動
- `Ctrl + Alt + t/b/g/v` - アプリトグル ws1（WezTerm/Chrome/GoLand/VSCode）
- `Ctrl + Alt + o/s/l/j/z/c` - アプリトグル ws2（Obsidian/Slack/LINE/Logseq/Zoom/Calendar）

設定前に `config/.config/aerospace/aerospace.toml` を確認すること。

## config/.config 下の設定ファイル

`config/.config/` 以下に設定を追加・変更した場合:

1. そのディレクトリに `README.md` を作成してショートカットキーや使い方を記載する
2. `cheat/` ディレクトリにシンボリックリンクを作成して `cheat <name>` でアクセスできるようにする

```bash
# 例: zellij の場合
ln -s ../config/.config/zellij/README.md cheat/zellij.md
```

現在 cheat でアクセスできる設定:
- `cheat aerospace` - aerospace
- `cheat zellij` / `cheat zj` - zellij
- `cheat wezterm` - wezterm
- `cheat xremap` - xremap (Linux)
- `cheat mise` - mise (lockfile の更新手順など)
- `cheat herdr` - herdr (AI エージェント向けターミナルワークスペースマネージャ)
- `cheat hammerspoon` - Hammerspoon (ランチャー・アプリトグル・ウィンドウ配置)

## bin/ コマンド

便利なコマンドは `bin/` に追加する:
- `app-toggle <bundle-id> <app-name>` - アプリを workspace 1/9 間でトグル
- `brew-sync` - Brewfile を同期（インストール + 不要パッケージ削除）
- `brew-autoupgrade` - Homebrew の定期アップグレード（LaunchAgent から実行, ADR-0041）
- `cheat <name>` - 設定ファイルのチートシート表示
- `claude-statusline` - Claude Code の statusline (モデル名 + 週次レート制限のペース, ADR-0040)
- `git-template-apply [dir...]` - 既存リポジトリに git hook テンプレートを配る (ADR-0037)

## Git 運用

このリポジトリでは **main ブランチに直接コミット** してよい。PR を作成する必要はない。

## 設定の適用

```bash
# セットアップ全体（dotfiles symlink + tools + OS パッケージ）
./setup.sh

# dotfiles の symlink だけを適用
mise dotfiles apply -E macos   # または -E linux

# Homebrew パッケージを同期
bin/brew-sync
```

### 設定変更後のアナウンス

`config/` 以下の設定ファイルは symlink なので変更は即座に反映される。
新しいパッケージを `Brewfile` に追加した場合は `bin/brew-sync` の実行を促すこと。

## macOS 設定

macOS のシステム設定は `setup/setup-mac-settings.sh` で管理。

```bash
# macOS 設定を適用
./setup/setup-mac-settings.sh
```

## ADR (Architecture Decision Records)

設定変更の意思決定を `docs/adr/` に記録する。

### ADR を書くタイミング

- 新しいツール・アプリを追加するとき
- 既存のツールを別のものに置き換えるとき
- 設定の方針を変更するとき

### ADR のフォーマット

```markdown
# ADR-NNNN: タイトル

## ステータス
採用 / 却下 / 廃止

## コンテキスト
なぜこの決定が必要になったのか

## 決定
何を決定したか

## 理由
なぜその決定をしたか

## 結果
この決定によって何が変わるか
```

### 運用ルール

- ファイル名: `NNNN-kebab-case-title.md`（例: `0001-add-hammerspoon.md`）
- AI エージェントは変更理由が不明な場合、ユーザーに質問してから ADR を作成する
- 軽微な変更（typo 修正、バージョン更新など）は ADR 不要
