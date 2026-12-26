if [ -d /Users ]; then
    # Homebrew の prefix は Apple Silicon なら /opt/homebrew、Intel なら /usr/local
    if [ -x /opt/homebrew/bin/brew ]; then
        _brew_prefix=/opt/homebrew
    else
        _brew_prefix=/usr/local
    fi
    export PATH="$_brew_prefix/bin:$PATH"

    # use brew's coreutils
    export PATH="$_brew_prefix/opt/coreutils/libexec/gnubin:$PATH"
    export MANPATH="$_brew_prefix/opt/coreutils/libexec/gnuman:$MANPATH"

    # use brew's ruby
    export PATH="$_brew_prefix/opt/ruby/bin:$PATH"
    export LDFLAGS="-L$_brew_prefix/opt/ruby/lib"
    export CPPFLAGS="-I$_brew_prefix/opt/ruby/include"
    export PKG_CONFIG_PATH="$_brew_prefix/opt/ruby/lib/pkgconfig"

    unset _brew_prefix

    # `code` command
    export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
fi
