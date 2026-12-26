#!/bin/bash
if [[ ! -e /usr/local/bin/brew ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
brew bundle

# 定期アップグレードは mise.macos.toml の LaunchAgent (bin/brew-autoupgrade) で行う (ADR-0041)
