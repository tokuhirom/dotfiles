-- Claude Code の Remote Control セッションがある間はスリープさせない (ADR-0043)
--
-- ~/.claude/sessions/<pid>.json に bridgeSessionId があり、その pid の claude が
-- 生きていれば Remote Control が有効なセッションとみなす。
-- その間は hs.caffeinate の "system" を有効にする。これは `caffeinate -s` と同じで
-- AC 接続時にしか効かないため、バッテリー駆動時は普段どおりスリープする。

local M = {}

local SESSIONS_DIR = os.getenv("HOME") .. "/.claude/sessions"
local INTERVAL = 30  -- 秒

local timer
local active = false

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

local function check()
    local want = hasRemoteSession()
    if want ~= active then
        hs.caffeinate.set("system", want)
        active = want
        print("claude_keepawake: " .. (want and "スリープ抑止を開始" or "スリープ抑止を解除"))
    end
end

function M.start()
    check()
    timer = hs.timer.doEvery(INTERVAL, check)
    -- デバッグ用 (hs CLI から package.loaded.claude_keepawake で参照できる)
    M.isActive = function() return active end
    M.check = check
end

return M
