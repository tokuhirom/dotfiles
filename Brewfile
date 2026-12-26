# Homebrew パッケージ管理
# 適用: bin/brew-sync
# ADR-0015: macOS では Homebrew を優先

# 原則として、開発ツールなどは apple containers の中で動かすものとし、OS 側を保護するものとする。

# === Taps ===
# tap "nikitabobko/tap"       # aerospace
# tap "felixkratz/formulae"   # borders, sketchybar
# tap "sacloud/usacloud"      # usacloud
# tap "k1low/tap"             # runn, tbls
# tap "charmbracelet/tap"     # crush
# tap "tokuhirom/tap"         # sops-sakura-kms, dcv, taskeru
# tap "sqldef/sqldef"         # psqldef
# tap "ariga/tap"             # atlas
# tap "buildpacks/tap"        # pack
# tap "use-tusk/tap"


# === Shell ===
# ログインシェルは nix ではなく homebrew で管理
brew "zsh"
# brew "bash" # zsh を使っているので不要。スクリプトは macOS 標準の /bin/bash (3.2) で動く



# === Development Tools ===
# Build systems & compilers
# brew "cmake"
# brew "automake"
# brew "ant"
# brew "bison"
# brew "re2c"
# brew "rakudo" # mise で入れる
# brew "gitleaks" # 使っていない

# brew "mashiike/tap/actionspin"

# Version control
brew "git"
# brew "git-lfs"
# brew "mercurial"
# brew "lefthook" # lefthook は mise で入れる

# ai
# brew "lm-studio"
# brew "pchuri/tap/confluence-cli"

# https://github.com/Use-Tusk/fence
# brew "use-tusk/tap/fence"

# GitHub tools
# brew "gh" # mise で入れる
# brew "actionlint" # actionlint も mise で入れる

# === Container & Cloud Tools ===
# colima 使う場合でも docker/docker-compose は必要
#
# docker-compose は以下の設定必要｡brew-sync の中でついでにやってる｡
# https://github.com/abiosoft/colima/discussions/874#discussioncomment-7695803
# brew "docker"
# brew "docker-compose"
# brew "colima"
# brew "kind"
# brew "lazydocker"
# brew "crane"
# brew "skopeo"
# brew "buildpacks/tap/pack"

# Cloud CLIs
# brew "awscli"

# === Infrastructure as Code ===
# brew "ansible"         # 使うときは uv run のほうがバージョン固定されて良い
# brew "opentofu"        # 使ってない
# brew "ariga/tap/atlas" # 使ってない｡必要になったら mise.toml で管理すればいい

# === Databases & Data Tools ===
# brew "postgresql@14"   # docker run でいい
# brew "duckdb"

# === Programming Languages & Tools ===
# Python
# brew "ipython" # 使っていない
# brew "cython"         # cython 別にいらない
# brew "uv" # mise で入れる

# Lua
# brew "luarocks"       # 使ってない
# brew "luacheck"

# Perl
# brew "perl" # mise で入れる

# Rust (cargo 含む)
# brew "rust" # rust は cargo で入れないと、mise が RUSTUP_TOOLCHAIN を設定するため、わけわからんことになる。
brew "rustup" # ~/.cargo/bin/{rustup,rustc,cargo} の実体 (rustup-init)。mise の rust もこれを使う

# Swift
# brew "swiftlint" # 必要なリポジトリで mise で入れる

# === CLI Utilities ===
# File & text processing
# brew "fd" # mise で入れる
# brew "ripgrep" # mise で入れる (Intel Mac で Homebrew だと rust/go のソースビルドになるため)
brew "the_silver_searcher"
# brew "bat" # mise で入れる (Intel Mac で Homebrew だと rust/go のソースビルドになるため)
# brew "fzf" # mise で入れる (Intel Mac で Homebrew だと rust/go のソースビルドになるため)
# brew "jq" # macOS 15 から標準の /usr/bin/jq がある (bin/ のスクリプトはこれを使う)
# brew "yq" # 必要なリポジトリで mise で入れる
# brew "pandoc"
# brew "nkf" # 使っていない
brew "lv"
brew "bvi"

# System monitoring
# brew "bottom"
# brew "btop"
# brew "entr" # Run arbitrary commands when files change
# brew "multitail"

# File managers & viewers
# brew "ranger"
# brew "w3m"

# Networking tools
# brew "curl" # macOS 標準の /usr/bin/curl で十分
brew "wget"
# brew "nmap" # 必要なら mise で入れる
# brew "ngrep" # 必要なら mise で入れる
brew "whois"
brew "inetutils"

# === Task Runners & Build Tools ===
# brew "go-task"
# brew "just"

# === Certificates ===
# brew "mkcert"

# === Security & Secrets ===
# brew "sops"
# brew "sops-sakura-kms"

# === S3 & Cloud Storage ===
# brew "s3cmd"
# brew "s5cmd" # 使ってない:w

# === Documentation & Diagrams ===
# brew "doxygen"
# brew "sphinx-doc"
# brew "ditaa"
# brew "graphviz"
# brew "d2"               # diagrams

# === Text Editors ===
# brew "vim" # macOS 標準の /usr/bin/vim で十分
# brew "neovim"
# brew "emacs"

# === Build Tools ===
# brew "make" # macOS 標準の GNU Make 3.81 で十分

# === Programming Languages ===
# brew "python@3" # mise で入れる
# brew "ruby" # 使わない

# === CLI Utilities ===
brew "tree"
# brew "htop"
# brew "parallel"
# brew "xz"

# === Libraries ===
brew "coreutils"
# brew "imagemagick"

# === Terminal Multiplexers ===
# brew "zellij"
# brew "tmux"

# === Runtime Manager ===
# brew "mise"

# === macOS Specific ===
# brew "borders"            # ウィンドウの周りにボーダーつけるやつ｡
# brew "terminal-notifier"

# === SAKURA Cloud & Custom Tools ===

# brew "usacloud"
# brew "crush"
# brew "dcv"
# brew "opencode"
# brew "sqldef/sqldef/psqldef" # 使ってない｡使う場合でも mise で入れた方がいい

# AI
# brew "ollama"            # 今使ってない

# Mac 関連
brew "mas" # コマンドラインで mac app store アプリを操作

# === GUI Applications (Casks) ===

# Password & Security
cask "1password"
cask "1password-cli"

# Window Management
# cask "aerospace"       # 今使ってない
cask "alt-tab"
# cask "raycast"
cask "karabiner-elements"
cask "hammerspoon"

# Terminal Emulators
# cask "alacritty" # Gatekeeper 非対応 (fails_gatekeeper_check) で deprecated。2026-09-01 に disable 予定 https://formulae.brew.sh/cask/alacritty
cask "wezterm"

# AI & Coding Assistants
cask "claude-code" # native install のほうがよさそうだが、現状は cask で入っているので消さない
# cask "tokuhirom/tap/notebeam"
# cask "tokuhirom/tap/sakpilot"

# Web Browsers
cask "google-chrome"
# cask "google-chrome@canary"
cask "firefox"
# cask "vivaldi" # 使ってない

# Communication
cask "slack"
cask "discord"

# Development Tools
cask "visual-studio-code"
# cask "jetbrains-toolbox" # 使わなくなった
# cask "zed"

# Text Editors
cask "coteditor"

# Productivity & Note-taking
cask "obsidian"
# cask "logseq"

# Utilities
# cask "cleanshot"
# cask "caffeine" # Hammerspoon (claude_keepawake.lua) のメニューバーで代替
# cask "meetingbar"
# cask "jordanbaird-ice"
# cask "cyberduck"        # 使ってない
cask "ddpm"
# cask "wireshark-app"    # 使ってない
cask "uhk-agent"

# Cloud & Virtualization
# cask "multipass"        # ubuntu 専用 VM 管理くん

# Japanese Input (IME)
# cask "atok" # mac-akaza にするため不要となった
# cask "aqua-voice"

# GitHub Tools
# cask "jasper-app"

# AI
# cask "codex"
# cask "codex-app"
# cask "kiro"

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
# mas "Pixelmator Pro", id: 1289583905
mas "Xcode", id: 497799835
