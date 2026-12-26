-- スリープ抑止とメニューバーのインジケーター (ADR-0043)
--
-- 自動: Claude Code の Remote Control セッションがある間はスリープさせない。
--   ~/.claude/sessions/<pid>.json に bridgeSessionId があり、その pid の claude が
--   生きていれば Remote Control が有効なセッションとみなす。
--   hs.caffeinate の "system" (= `caffeinate -s`) を使うので AC 接続時にしか効かず、
--   バッテリー駆動時は普段どおりスリープする。
-- 手動: メニューバーから「1 時間スリープさせない」を選べる (Caffeine の代わり)。
--   ディスプレイも消さない。時間が来たら自動で解除する (切り忘れ防止)。
--
-- メニューバー: ☕ = どちらかで抑止中 / 💤 = 抑止なし (普段どおりスリープする)

local M = {}

local SESSIONS_DIR = os.getenv("HOME") .. "/.claude/sessions"
local INTERVAL = 180         -- Remote Control セッションの確認間隔 (秒)
local MANUAL_DURATION = 3600 -- 手動抑止の長さ (秒)

local timer
local menubar
local remoteActive = false
local manualUntil -- 手動抑止の終了時刻 (os.time)。nil なら手動抑止なし
local manualTimer

local function isClaudeProcess(pid)
    local out = hs.execute("/bin/ps -o comm= -p " .. tonumber(pid))
    return out ~= nil and out:match("claude") ~= nil
end

local function hasRemoteSession()
    local ok, iter, dir = pcall(hs.fs.dir, SESSIONS_DIR)
    if not ok or not iter then return false end
    for file in iter, dir do
        if file:match("^%d+%.json$") then
            local f = io.open(SESSIONS_DIR .. "/" .. file)
            if f then
                local content = f:read("*a")
                f:close()
                local data = hs.json.decode(content)
                if data and data.bridgeSessionId and data.pid and isClaudeProcess(data.pid) then
                    return true
                end
            end
        end
    end
    return false
end

local function onAC()
    return hs.battery.powerSource() == "AC Power"
end

local function updateMenubar()
    if not menubar then return end
    local remoteEffective = remoteActive and onAC()
    menubar:setTitle((remoteEffective or manualUntil) and "☕" or "💤")

    local tips = {}
    if remoteEffective then tips[#tips + 1] = "Remote Control 中のためスリープしない" end
    if manualUntil then tips[#tips + 1] = os.date("%H:%M までスリープしない (手動)", manualUntil) end
    if #tips == 0 then tips[1] = "スリープ抑止なし" end
    menubar:setTooltip(table.concat(tips, "\n"))
end

local function stopManual()
    if manualTimer then manualTimer:stop() end
    manualTimer = nil
    manualUntil = nil
    hs.caffeinate.set("displayIdle", false)
    updateMenubar()
end

local function startManual()
    if manualTimer then manualTimer:stop() end
    manualUntil = os.time() + MANUAL_DURATION
    hs.caffeinate.set("displayIdle", true)
    manualTimer = hs.timer.doAfter(MANUAL_DURATION, stopManual)
    updateMenubar()
end

local function menuItems()
    local items = {}
    if remoteActive then
        items[#items + 1] = {
            title = onAC() and "Remote Control 中: スリープしない"
                or "Remote Control 中 (バッテリー駆動のため抑止なし)",
            disabled = true,
        }
    else
        items[#items + 1] = { title = "Remote Control のセッションなし", disabled = true }
    end
    items[#items + 1] = { title = "-" }
    if manualUntil then
        items[#items + 1] = { title = os.date("手動: %H:%M までスリープしない", manualUntil), disabled = true }
        items[#items + 1] = { title = "手動の抑止を解除", fn = stopManual }
        items[#items + 1] = { title = "1 時間延長", fn = startManual }
    else
        items[#items + 1] = { title = "1 時間スリープさせない", fn = startManual }
    end
    return items
end

local function check()
    local want = hasRemoteSession()
    if want ~= remoteActive then
        hs.caffeinate.set("system", want)
        remoteActive = want
        print("claude_keepawake: " .. (want and "Remote Control の抑止を開始" or "Remote Control の抑止を解除"))
    end
    updateMenubar()
end

function M.start()
    menubar = hs.menubar.new()
    menubar:setMenu(menuItems)
    check()
    timer = hs.timer.doEvery(INTERVAL, check)
    -- AC / バッテリーの切り替えですぐ表示を更新する
    M.batteryWatcher = hs.battery.watcher.new(updateMenubar):start()
    -- デバッグ用 (hs CLI から package.loaded.claude_keepawake で参照できる)
    M.isActive = function() return remoteActive end
    M.manualUntil = function() return manualUntil end
    M.check = check
    M.startManual = startManual
    M.stopManual = stopManual
end

return M
