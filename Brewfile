# Homebrew パッケージ管理
# 適用: bin/brew-sync
# ADR-0015: macOS では Homebrew を優先
#
# 原則として、開発ツールなどは apple containers の中で動かすものとし、OS 側を保護するものとする。
# CLI ツールの多くは mise で管理している (config/.config/mise/config.toml, ADR-0029)。
# 使わなくなったパッケージはコメントアウトで残さず、行ごと消す。

# === Shell ===
# ログインシェルは nix ではなく homebrew で管理
brew "zsh"

# === Development Tools ===
brew "git"
# brew の rust は入れないこと。mise が RUSTUP_TOOLCHAIN を設定するため、rustup 経由でないと混乱する。
brew "rustup" # ~/.cargo/bin/{rustup,rustc,cargo} の実体 (rustup-init)。mise の rust もこれを使う

# === CLI Utilities ===
brew "coreutils"
brew "the_silver_searcher"
brew "tree"
brew "lv"
brew "bvi"

# Networking tools
brew "wget"
brew "whois"
brew "inetutils"

# Mac 関連
brew "mas" # コマンドラインで mac app store アプリを操作

# === GUI Applications (Casks) ===

# Password & Security
cask "1password"
cask "1password-cli"

# Window Management & Input
cask "alt-tab"
cask "hammerspoon"
cask "karabiner-elements"

# Terminal Emulators
cask "wezterm"

# AI & Coding Assistants
cask "claude-code" # native install のほうがよさそうだが、現状は cask で入っているので消さない

# Web Browsers
cask "google-chrome"
cask "firefox"

# Communication
cask "slack"
cask "discord"

# Editors
cask "visual-studio-code"
cask "coteditor"

# Productivity & Note-taking
cask "obsidian"

# Utilities
cask "ddpm"
cask "uhk-agent"

# Fonts
cask "font-cica"
cask "font-fira-code-nerd-font"
cask "font-hack-nerd-font"
cask "font-hackgen-nerd"
cask "font-jetbrains-mono"
cask "font-jetbrains-mono-nerd-font"
cask "font-noto-sans-cjk-jp"
cask "font-noto-sans-mono"
cask "font-noto-serif-cjk-jp"

# === Mac App Store ===
mas "LINE", id: 539883307
mas "MindNode Classic", id: 1289197285
mas "Xcode", id: 497799835
