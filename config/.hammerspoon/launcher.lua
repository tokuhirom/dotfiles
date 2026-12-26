-- ランチャー (ADR-0042)
--
-- Alt+Space で検索ウィンドウ (hs.chooser) を開き、アプリの起動と QuickLink を開く。
-- - アプリ: /Applications などをスキャンし、名前で絞り込む
--   (前方一致 > 頭文字 > 部分一致 > あいまい一致)。よく使うものほど上に出る
-- - QuickLink: quicklinks.lua に定義。{query} を含むリンクは "keyword 検索語" で開く
-- - 開いている間は IME をオフ (英数) にし、閉じたら元の入力ソースに戻す

local M = {}

local quicklinks = require("quicklinks")

local HOTKEY_MODS = {"alt"}
local HOTKEY_KEY = "space"
local MAX_RESULTS = 50

local APP_DIRS = {
    "/Applications",
    "/Applications/Utilities",
    "/System/Applications",
    "/System/Applications/Utilities",
    "/System/Library/CoreServices/Applications",
    os.getenv("HOME") .. "/Applications",
}

-- 起動回数 (よく使うものを上に出すため)
local USAGE_KEY = "launcher.usage"
local usage = hs.settings.get(USAGE_KEY) or {}

-- 検索中は IME をオフ (英数) にする。最初に見つかった入力ソースを使う
local ASCII_SOURCES = {
    "com.apple.keylayout.ABC",
    "com.apple.keylayout.US",
    "com.google.inputmethod.Japanese.Roman",  -- Google 日本語入力の英数
}

local iconCache = {}
local chooser
local items = {}

--------------------------------------------------------------------------------
-- 候補の収集
--------------------------------------------------------------------------------

local function scanApps()
    local apps, seen = {}, {}
    for _, dir in ipairs(APP_DIRS) do
        local ok, iter, dirObj = pcall(hs.fs.dir, dir)
        if ok and iter then
            for file in iter, dirObj do
                -- 先頭が "." の隠しアプリ (Karabiner のヘルパーなど) は除外
                if file:sub(-4) == ".app" and file:sub(1, 1) ~= "." then
                    local name = file:sub(1, -5)
                    if not seen[name] then
                        seen[name] = true
                        local path = dir .. "/" .. file
                        if not iconCache[path] then
                            iconCache[path] = hs.image.iconForFile(path)
                        end
                        table.insert(apps, {
                            kind = "app",
                            id = "app:" .. path,
                            name = name,
                            path = path,
                            subText = path,
                            image = iconCache[path],
                        })
                    end
                end
            end
        end
    end
    return apps
end

local function buildItems()
    items = scanApps()
    for _, link in ipairs(quicklinks) do
        local isTemplate = link.url:find("{query}", 1, true) ~= nil
        local subText = link.url
        if isTemplate and link.keyword then
            subText = string.format("「%s 検索語」で検索", link.keyword)
        end
        table.insert(items, {
            kind = "link",
            id = "link:" .. link.name,
            name = link.name,
            url = link.url,
            keyword = link.keyword,
            isTemplate = isTemplate,
            subText = subText,
        })
    end
end

--------------------------------------------------------------------------------
-- マッチング
--------------------------------------------------------------------------------

-- 単語の頭文字 ("Visual Studio Code" -> "vsc")
local function initials(s)
    local r = ""
    for word in s:gmatch("[^%s%-%._]+") do
        r = r .. word:sub(1, 1)
    end
    return r
end

-- 名前とクエリの一致度。0 は不一致
local function score(name, q)
    if q == "" then return 1 end
    local n = name:lower()
    if n:sub(1, #q) == q then return 100 end
    if initials(n):sub(1, #q) == q then return 90 end
    if n:find(q, 1, true) then return 60 end
    -- あいまい一致: クエリの文字が順番に含まれている
    local pos = 1
    for c in q:gmatch(".") do
        pos = n:find(c, pos, true)
        if not pos then return 0 end
        pos = pos + 1
    end
    return 30
end

local function toChoice(item, sc, extra)
    local c = {
        text = item.name,
        subText = item.subText,
        image = item.image,
        kind = item.kind,
        id = item.id,
        path = item.path,
        url = item.url,
        keyword = item.keyword,
        isTemplate = item.isTemplate,
        score = sc,
    }
    for k, v in pairs(extra or {}) do c[k] = v end
    return c
end

-- URL エンコード (RFC 3986 の非予約文字以外を %XX にする。UTF-8 はバイト単位で変換)
-- hs.http.encodeForQuery はこの環境で stack overflow を起こすため自前で実装
local function urlEncode(s)
    return (s:gsub("[^%w%-%._~]", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

local function fillTemplate(url, query)
    return (url:gsub("{query}", function() return urlEncode(query) end))
end

local function updateChoices(query)
    local q = (query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local results = {}

    -- "keyword 検索語" で検索系 QuickLink を最上位に出す
    local kw, rest = (query or ""):match("^%s*(%S+)%s+(.-)%s*$")
    if kw and rest ~= "" then
        for _, item in ipairs(items) do
            if item.kind == "link" and item.isTemplate and item.keyword == kw:lower() then
                local url = fillTemplate(item.url, rest)
                table.insert(results, toChoice(item, 1000, {
                    text = item.name .. ": " .. rest,
                    subText = url,
                    url = url,
                    isTemplate = false,
                }))
            end
        end
    end

    for _, item in ipairs(items) do
        local sc = score(item.name, q)
        if item.keyword and item.keyword == q then
            sc = math.max(sc, 95)
        end
        if sc > 0 then
            table.insert(results, toChoice(item, sc))
        end
    end

    table.sort(results, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        local ua, ub = usage[a.id] or 0, usage[b.id] or 0
        if ua ~= ub then return ua > ub end
        return a.text:lower() < b.text:lower()
    end)

    while #results > MAX_RESULTS do table.remove(results) end
    M.lastResults = results  -- デバッグ用
    chooser:choices(results)
end

--------------------------------------------------------------------------------
-- 実行
--------------------------------------------------------------------------------

local function recordUsage(id)
    usage[id] = (usage[id] or 0) + 1
    hs.settings.set(USAGE_KEY, usage)
end

--------------------------------------------------------------------------------
-- IME の切り替え
--------------------------------------------------------------------------------

local prevSource  -- ランチャーを開く前の入力ソース (閉じたら戻す)

local function asciiSource()
    local available = {}
    for _, id in ipairs(hs.keycodes.layouts(true)) do available[id] = true end
    for _, id in ipairs(hs.keycodes.methods(true)) do available[id] = true end
    for _, id in ipairs(ASCII_SOURCES) do
        if available[id] then return id end
    end
end

local function switchToAscii()
    local ascii = asciiSource()
    if not ascii then return end
    local current = hs.keycodes.currentSourceID()
    if current ~= ascii then
        prevSource = current
        hs.keycodes.currentSourceID(ascii)
    end
end

local function restoreSource()
    if prevSource then
        hs.keycodes.currentSourceID(prevSource)
        prevSource = nil
    end
end

local function onChoice(choice)
    if not choice then return end

    if choice.kind == "app" then
        recordUsage(choice.id)
        hs.application.launchOrFocus(choice.path)
    elseif choice.kind == "link" then
        if choice.isTemplate then
            -- 検索語なしで選んだ場合は "keyword " を入れて開き直す
            hs.timer.doAfter(0.05, function()
                switchToAscii()
                chooser:show()
                chooser:query((choice.keyword or "") .. " ")
            end)
            return
        end
        recordUsage(choice.id)
        hs.urlevent.openURL(choice.url)
    end
end

local function show()
    switchToAscii()
    buildItems()  -- アプリの追加・削除を反映するため毎回スキャンする
    chooser:query("")
    updateChoices("")
    chooser:show()
end

function M.start()
    chooser = hs.chooser.new(onChoice)
    chooser:placeholderText("アプリ / QuickLink を検索 (例: g 検索語)")
    chooser:searchSubText(false)
    chooser:rows(10)
    chooser:queryChangedCallback(updateChoices)
    chooser:hideCallback(restoreSource)

    -- デバッグ用 (hs CLI から package.loaded.launcher で参照できる)
    M.chooser = chooser
    M.show = show
    M.update = updateChoices

    hs.hotkey.bind(HOTKEY_MODS, HOTKEY_KEY, function()
        if chooser:isVisible() then
            chooser:hide()
        else
            show()
        end
    end)
end

return M
