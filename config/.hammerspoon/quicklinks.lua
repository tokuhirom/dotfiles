-- ランチャー (launcher.lua) の QuickLink 定義 (ADR-0042)
--
-- name    : 表示名 (検索対象)
-- url     : 開く URL。{query} を含むと検索語を埋め込むリンクになる
-- keyword : 省略可。"keyword 検索語" と入力すると {query} に検索語を入れて開く
--           ({query} が無いリンクは keyword だけで絞り込める)
--
-- 変更したら Ctrl+Alt+R で Hammerspoon をリロードする。

return {
    -- 検索
    { name = "Google 検索",         url = "https://www.google.com/search?q={query}",            keyword = "g" },
    { name = "GitHub 検索",         url = "https://github.com/search?q={query}&type=repositories", keyword = "gh" },
    { name = "MetaCPAN 検索",       url = "https://metacpan.org/search?q={query}",              keyword = "cpan" },
    { name = "pkg.go.dev 検索",     url = "https://pkg.go.dev/search?q={query}",                keyword = "go" },
    { name = "英辞郎 on the WEB",   url = "https://eow.alc.co.jp/search?q={query}",             keyword = "eow" },
    { name = "Google 翻訳",         url = "https://translate.google.com/?sl=auto&tl=ja&text={query}", keyword = "tr" },

    -- よく開くページ
    { name = "GitHub",              url = "https://github.com/" },
    { name = "GitHub Notifications", url = "https://github.com/notifications" },
    { name = "GitHub Pull Requests", url = "https://github.com/pulls" },
    { name = "dotfiles (GitHub)",   url = "https://github.com/tokuhirom/dotfiles" },
    { name = "Google Calendar",     url = "https://calendar.google.com/" },
    { name = "Gmail",               url = "https://mail.google.com/" },
}
