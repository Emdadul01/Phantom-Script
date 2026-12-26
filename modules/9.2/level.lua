--PHANTOM_MODULE level 9.2
PhSkin.Level = (function()
    local L = {}
    local LEVEL_FILE  = FOLDER_NAME .. "/Level.json"
    -- put the address of your Cloudflare Worker here (see phantom_levels_setup.md)
    local API_BASE    = "https://phantom-levels.emdadul-byte.workers.dev"
    local function apiReady() return not string.find(API_BASE, "YOUR-SUBDOMAIN", 1, true) end
    local MAX_LEVEL   = 100
    -- Cloudflare usage is kept small on purpose (free plan): one tiny upload every 10 minutes and one
    -- last upload when you leave. What is not uploaded yet lives only in memory (never in the file),
    -- so editing Level.json can never add anything to the leaderboard.
    local SYNC_EVERY  = 600      -- seconds between uploads
    local MIN_GAP     = 480      -- automatic uploads never closer than this (the server refuses < 30 s)
    local MIN_PENDING = 5        -- an automatic upload waits until at least this many minutes are unsent
    local BOARD_SIZE  = 50
    local BOARD_FRESH = 300      -- seconds a downloaded board is reused
    local REFRESH_CD  = 60       -- Refresh button cooldown
    local QUEST_BONUS = 50

    local D = {
        xp = 0, min = 0, cmds = 0, ai = 0, gcount = 0, games = {},
        days = 0, lastDay = 0, streak = 0, best = 0, badges = 0,
        lastSync = 0, nextTry = 0, pm = 0, pc = 0, pa = 0, pg = {}, ps = {},
        cmdHour = 0, cmdN = 0, aiDay = 0, aiN = 0,
        wk = 0, wxp = 0,
        qDay = 0, qDone = {}, qPlay = 0, qCmd = 0, qAI = 0, qSet = {}, qSetN = 0, qBonus = false,
        rankAll = 0, rankWeek = 0,
    }
    local alive, started = false, false
    local lastInput = 0
    local syncing = false
    local boards = { all = nil, week = nil }          -- { list, time, err, rank }
    local boardBusy = false
    local profCache, profPending = {}, {}
    local rankDelta = {}
    local mode, section = "all", "ov"
    local ui = {}
    local refreshUI
    local lastRefreshClick = -1e9
    local qList, qListDay = {}, -1

    -- ---------------------------------------------------------- storage
    local function load()
        pcall(function()
            if type(isfile) == "function" and type(readfile) == "function" and isfile(LEVEL_FILE) then
                local t = HttpService:JSONDecode(readfile(LEVEL_FILE))
                if type(t) == "table" then
                    for k, v in pairs(t) do
                        if D[k] ~= nil and type(v) == type(D[k]) then D[k] = v end
                    end
                end
            end
        end)
        if type(D.games) ~= "table" then D.games = {} end
        if type(D.qDone) ~= "table" then D.qDone = {} end
        if type(D.qSet) ~= "table" then D.qSet = {} end
        if type(D.pg) ~= "table" then D.pg = {} end
        if type(D.ps) ~= "table" then D.ps = {} end
        D.xp = math.clamp(tonumber(D.xp) or 0, 0, 10000000)
        -- unsent progress is never read from the file (it could have been edited)
        D.pm, D.pc, D.pa, D.pg, D.ps = 0, 0, 0, {}, {}
    end

    local function save()
        pcall(function()
            if type(writefile) ~= "function" then return end
            if type(isfolder) == "function" and not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end
            local copy = {}
            for k, v in pairs(D) do copy[k] = v end
            copy.pm, copy.pc, copy.pa, copy.pg, copy.ps = nil, nil, nil, nil, nil   -- unsent progress stays in memory only
            writefile(LEVEL_FILE, HttpService:JSONEncode(copy))
        end)
    end

    -- ---------------------------------------------------------- time helpers
    local function dayId() return math.floor(os.time() / 86400) end
    local function weekId() return math.floor((os.time() - 345600) / 604800) end      -- weeks start Monday 00:00 UTC
    local function weekLeft() return (weekId() + 1) * 604800 + 345600 - os.time() end
    local function dayLeft() return (dayId() + 1) * 86400 - os.time() end
    local function dur(s)
        s = math.max(0, math.floor(s))
        local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
        if d > 0 then return d .. "d " .. h .. "h" end
        if h > 0 then return h .. "h " .. m .. "m" end
        return m .. "m"
    end

    -- ---------------------------------------------------------- level maths
    -- XP needed to climb from level l to l+1 is 100 + 50*l ; level 1 starts at 0 XP
    local function need(l) return 100 + 50 * l end
    local function base(l) return 25 * l * l + 75 * l - 100 end
    local function levelOf(xp)
        local l = math.floor((-75 + math.sqrt(15625 + 100 * xp)) / 50)
        l = math.clamp(l, 1, MAX_LEVEL)
        while l < MAX_LEVEL and base(l + 1) <= xp do l = l + 1 end
        while l > 1 and base(l) > xp do l = l - 1 end
        return l
    end

    local TIERS = {
        { 1,   "Initiate", Color3.fromRGB(160, 170, 185) },
        { 5,   "Ghost",    Color3.fromRGB(90, 200, 250) },
        { 10,  "Specter",  Color3.fromRGB(80, 220, 140) },
        { 20,  "Shade",    Color3.fromRGB(170, 120, 255) },
        { 30,  "Wraith",   Color3.fromRGB(255, 170, 60) },
        { 50,  "Phantom",  Color3.fromRGB(255, 90, 120) },
        { 75,  "Revenant", Color3.fromRGB(255, 70, 70) },
        { 100, "Legend",   Color3.fromRGB(255, 215, 80) },
    }
    local function tierOf(level)
        local t = TIERS[1]
        for _, x in ipairs(TIERS) do if level >= x[1] then t = x end end
        return t[2], t[3]
    end

    local function commas(n)
        local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
        local r = string.reverse(s)
        r = string.gsub(r, "(%d%d%d)", "%1,")
        r = string.reverse(r)
        return (string.gsub(r, "^,", ""))
    end
    local function hm(m)
        m = math.floor(m)
        if m < 60 then return m .. "m" end
        return math.floor(m / 60) .. "h " .. (m % 60) .. "m"
    end

    -- ---------------------------------------------------------- badges
    local function lvl() return levelOf(D.xp) end
    -- { icon, name, how to earn, current(), goal, unit }
    local BADGES = {
        { "🌱", "Newcomer",     "Launch Phantom for the first time",   function() return 1 end,        1,    "" },
        { "⏱️", "Regular",      "Be active for 1 hour",                function() return D.min end,    60,   "minutes" },
        { "🔥", "Dedicated",    "Be active for 10 hours",              function() return D.min end,    600,  "minutes" },
        { "🕰️", "Veteran",      "Be active for 100 hours",             function() return D.min end,    6000, "minutes" },
        { "⌨️", "Commander",    "Run 100 commands",                    function() return D.cmds end,   100,  "commands" },
        { "⚡", "Power User",   "Run 1,000 commands",                  function() return D.cmds end,   1000, "commands" },
        { "🌍", "Explorer",     "Use Phantom in 10 different games",   function() return D.gcount end, 10,   "games" },
        { "🗺️", "Globetrotter", "Use Phantom in 50 different games",   function() return D.gcount end, 50,   "games" },
        { "📅", "Loyal",        "Launch Phantom on 7 different days",  function() return D.days end,   7,    "days" },
        { "🏆", "Devoted",      "Launch Phantom on 30 different days", function() return D.days end,   30,   "days" },
        { "🔗", "On Fire",      "Reach a 7-day launch streak",         function() return D.best end,   7,    "days" },
        { "🤖", "AI Friend",    "Send 25 messages to Phantom AI",      function() return D.ai end,     25,   "messages" },
        { "⭐", "Rising",       "Reach level 10",                      lvl,                            10,   "level" },
        { "💎", "Elite",        "Reach level 25",                      lvl,                            25,   "level" },
        { "👑", "Master",       "Reach level 50",                      lvl,                            50,   "level" },
        { "🌌", "Legend",       "Reach level 100",                     lvl,                            100,  "level" },
    }
    local function hasBadge(i) return math.floor(D.badges / 2 ^ (i - 1)) % 2 == 1 end
    local function badgeCount()
        local n = 0
        for i = 1, #BADGES do if hasBadge(i) then n = n + 1 end end
        return n
    end
    local function popcount(n)
        local c = 0
        for i = 1, #BADGES do if math.floor(n / 2 ^ (i - 1)) % 2 == 1 then c = c + 1 end end
        return c
    end
    local function bprog(i)
        local ok, cur = pcall(BADGES[i][4])
        cur = ok and tonumber(cur) or 0
        return math.min(cur, BADGES[i][5]), BADGES[i][5]
    end

    local function checkBadges(silent)
        for i, b in ipairs(BADGES) do
            if not hasBadge(i) then
                local cur, goal = bprog(i)
                if cur >= goal then
                    D.badges = D.badges + 2 ^ (i - 1)
                    if not silent then
                        pcall(SendNotification, "🏅 Badge unlocked: " .. b[1] .. " " .. b[2], Theme.Accent)
                    end
                end
            end
        end
    end

    -- ---------------------------------------------------------- xp
    local function addXP(n)
        local before = levelOf(D.xp)
        D.xp = math.min(10000000, D.xp + n)
        local wk = weekId()
        if D.wk ~= wk then D.wk, D.wxp = wk, 0 end
        D.wxp = D.wxp + n
        local after = levelOf(D.xp)
        if after > before then
            local title, col = tierOf(after)
            pcall(SendNotification, "🎉 Level up!  Level " .. after .. " · " .. title, col)
        end
    end

    -- ---------------------------------------------------------- daily quests
    local QPOOL = {
        { "play", "⏱️", "Stay active for %d minutes", 15, 25 },
        { "play", "⏱️", "Stay active for %d minutes", 40, 50 },
        { "cmd",  "⌨️", "Run %d commands",            10, 25 },
        { "cmd",  "⌨️", "Run %d commands",            30, 45 },
        { "set",  "🧩", "Use %d different commands",   5, 30 },
        { "set",  "🧩", "Use %d different commands",  10, 50 },
        { "ai",   "🤖", "Ask Phantom AI %d questions", 3, 20 },
    }
    local function ensureQuestDay()
        local d = dayId()
        if D.qDay ~= d then
            D.qDay, D.qDone, D.qPlay, D.qCmd, D.qAI, D.qSet, D.qSetN, D.qBonus = d, { false, false, false }, 0, 0, 0, {}, 0, false
        end
        if qListDay ~= d then
            qListDay = d
            qList = {}
            -- same tiny generator as the server, so both pick the same quests
            local seed = (d * 2654435761 + 12345) % 2147483647
            if seed == 0 then seed = 1 end
            local idx = {}
            for i = 1, #QPOOL do idx[i] = i end
            for i = #idx, 2, -1 do
                seed = (seed * 48271) % 2147483647
                local j = seed % i + 1
                idx[i], idx[j] = idx[j], idx[i]
            end
            local usedKind = {}
            for _, i in ipairs(idx) do
                local q = QPOOL[i]
                if not usedKind[q[1]] and #qList < 3 then
                    usedKind[q[1]] = true
                    qList[#qList + 1] = q
                end
            end
        end
        for i = 1, 3 do if D.qDone[i] == nil then D.qDone[i] = false end end
    end
    local function qCur(q)
        local k = q[1]
        if k == "play" then return D.qPlay elseif k == "cmd" then return D.qCmd
        elseif k == "set" then return D.qSetN else return D.qAI end
    end
    local function questsDone()
        local n = 0
        for i = 1, #qList do if D.qDone[i] then n = n + 1 end end
        return n
    end
    local function checkQuests()
        ensureQuestDay()
        for i, q in ipairs(qList) do
            if not D.qDone[i] and qCur(q) >= q[4] then
                D.qDone[i] = true
                addXP(q[5])
                pcall(SendNotification, "🎯 Quest complete: " .. string.format(q[3], q[4]) .. "  +" .. q[5] .. " XP", Theme.Green)
            end
        end
        if not D.qBonus and #qList > 0 and questsDone() >= #qList then
            D.qBonus = true
            addXP(QUEST_BONUS)
            pcall(SendNotification, "🎁 All daily quests done!  +" .. QUEST_BONUS .. " XP", Theme.Green)
        end
    end

    function L.award(kind, raw)
        if not started then return end
        ensureQuestDay()
        local now = os.time()
        if kind == "cmd" then
            D.cmds = D.cmds + 1
            D.qCmd = D.qCmd + 1
            D.pc = math.min(D.pc + 1, 150)
            local t = type(raw) == "string" and string.match(string.lower(raw), "^[/;%s]*([%w_]+)") or nil
            if t and not D.qSet[t] and D.qSetN < 60 then
                D.qSet[t] = 1; D.qSetN = D.qSetN + 1
                if #D.ps < 10 then D.ps[#D.ps + 1] = t end
            end
            local h = math.floor(now / 3600)
            if D.cmdHour ~= h then D.cmdHour, D.cmdN = h, 0 end
            if D.cmdN < 40 then D.cmdN = D.cmdN + 1; addXP(1) end
        elseif kind == "ai" then
            D.ai = D.ai + 1
            D.qAI = D.qAI + 1
            D.pa = math.min(D.pa + 1, 40)
            local d = math.floor(now / 86400)
            if D.aiDay ~= d then D.aiDay, D.aiN = d, 0 end
            if D.aiN < 10 then D.aiN = D.aiN + 1; addXP(2) end
        end
        checkQuests()
    end

    -- ---------------------------------------------------------- server (Cloudflare Worker + D1)
    -- The SERVER decides every score. This script only reports what happened (minutes active, commands
    -- run...) and shows what the server answers, so editing Phantom/Level.json cannot change the leaderboard.
    local authBad, sessionSynced = false, false

    local function api(method, path, body)
        local req = getHttpRequest()
        if not req then return nil, nil end
        local ok, res = pcall(function()
            return req({
                Url = API_BASE .. path, Method = method,
                Headers = { ["Content-Type"] = "application/json" },
                Body = body and HttpService:JSONEncode(body) or nil,
            })
        end)
        if not ok or not res then return nil, nil end
        local okj, data = pcall(HttpService.JSONDecode, HttpService, res.Body or "")
        return res.StatusCode, okj and data or nil
    end

    local function bitOf(mask, i) return math.floor(mask / 2 ^ (i - 1)) % 2 == 1 end

    -- replace the local numbers with the server's (the server is the truth)
    local function applyServer(s)
        local function n(v, dflt) return tonumber(v) or dflt end
        D.xp = math.clamp(n(s.xp, D.xp), 0, 10000000)
        D.wk, D.wxp = n(s.wk, D.wk), n(s.wxp, D.wxp)
        D.min, D.cmds, D.ai = n(s.mins, D.min), n(s.cmds, D.cmds), n(s.ai, D.ai)
        D.gcount, D.days = n(s.gcount, D.gcount), n(s.days, D.days)
        D.streak, D.best, D.lastDay = n(s.streak, D.streak), n(s.best, D.best), n(s.last_day, D.lastDay)
        if n(s.q_day, D.qDay) == D.qDay then
            D.qPlay, D.qCmd, D.qAI, D.qSetN = n(s.q_play, D.qPlay), n(s.q_cmd, D.qCmd), n(s.q_ai, D.qAI), n(s.q_set_n, D.qSetN)
            local qd = n(s.q_done, 0)
            D.qDone = { qd % 2 >= 1, math.floor(qd / 2) % 2 == 1, math.floor(qd / 4) % 2 == 1 }
            D.qBonus = (n(s.q_bonus, 0) == 1)
        end
        -- minutes the server has not credited yet are still ours: keep showing them
        if D.pm > 0 then
            D.min, D.qPlay = D.min + D.pm, D.qPlay + D.pm
            D.xp, D.wxp = D.xp + 2 * D.pm, D.wxp + 2 * D.pm
        end
        local old = D.badges
        D.badges = 0
        checkBadges(true)
        for i = 1, #BADGES do
            if hasBadge(i) and not bitOf(old, i) then
                pcall(SendNotification, "🏅 Badge unlocked: " .. BADGES[i][1] .. " " .. BADGES[i][2], Theme.Accent)
            end
        end
    end

    local function syncNow(force)
        if syncing or not apiReady() then return end
        local now = os.time()
        if not force and ((sessionSynced and now - D.lastSync < MIN_GAP) or now < D.nextTry) then return end
        if sessionSynced and D.pm <= 0 and D.pc <= 0 and D.pa <= 0 and #D.pg == 0 and #D.ps == 0 then return end
        -- automatic uploads wait until there is something worth sending (unsent data is kept for later)
        if sessionSynced and not force and D.pm < MIN_PENDING and D.pc < 20 and D.pa < 3 and #D.pg == 0 then return end
        syncing = true
        local snap = { m = D.pm, c = D.pc, a = D.pa, g = D.pg, s = D.ps }
        D.pc, D.pa, D.pg, D.ps = 0, 0, {}, {}
        local function giveBack()
            D.pc, D.pa = math.min(150, D.pc + snap.c), math.min(40, D.pa + snap.a)
            for _, v in ipairs(snap.g) do if #D.pg < 20 then D.pg[#D.pg + 1] = v end end
            for _, v in ipairs(snap.s) do if #D.ps < 20 then D.ps[#D.ps + 1] = v end end
        end
        task.spawn(function()
            local code, data = api("POST", "/sync", {
                uid = Player.UserId, name = Player.Name, display = Player.DisplayName,
                d = { m = snap.m, c = snap.c, a = snap.a, g = snap.g, s = snap.s },
            })
            syncing = false
            if code == 200 and type(data) == "table" and type(data.s) == "table" then
                authBad, sessionSynced = false, true
                D.lastSync, D.nextTry = os.time(), 0
                if data.throttled then
                    giveBack()
                else
                    D.pm = math.max(0, D.pm - snap.m)
                end
                pcall(applyServer, data.s)
                save()
                if ui.root then pcall(refreshUI) end
            else
                giveBack()
                if code == 403 then
                    authBad = true
                    D.nextTry = os.time() + 3600
                elseif code == 429 then
                    D.nextTry = os.time() + 1800
                else
                    D.nextTry = os.time() + 300
                end
            end
        end)
    end

    local function fetchBoard(m, done)
        if boardBusy then return end
        local b = boards[m] or {}
        boards[m] = b
        if not apiReady() then
            b.err = "The leaderboard server is not set up yet"
            if done then done() end
            return
        end
        boardBusy, b.err = true, nil
        task.spawn(function()
            local code, data = api("GET", "/board?mode=" .. m .. "&uid=" .. tostring(Player.UserId))
            boardBusy = false
            if code == 200 and type(data) == "table" and type(data.list) == "table" then
                local list = {}
                for _, v in ipairs(data.list) do
                    if type(v) == "table" then
                        list[#list + 1] = {
                            uid = tonumber(v.uid) or 0, n = tostring(v.n or "?"), d = tostring(v.d or v.n or "?"),
                            x = tonumber(v.x) or 0, xp = tonumber(v.xp) or tonumber(v.x) or 0, b = tonumber(v.b) or 0,
                        }
                    end
                end
                b.list, b.time = list, os.clock()
                b.me = type(data.me) == "table" and data.me or nil
                b.rival = type(data.rival) == "table" and data.rival or nil
                b.rank = b.me and tonumber(b.me.rank) or nil
                -- rank change since the last time the board was opened (kept for this session)
                local key = (m == "week") and "rankWeek" or "rankAll"
                if b.rank and rankDelta[m] == nil then
                    rankDelta[m] = (D[key] > 0) and (D[key] - b.rank) or 0
                end
                if b.rank then D[key] = b.rank end
            else
                b.err = code and ("Leaderboard error (" .. tostring(code) .. ")") or "Leaderboard unavailable right now"
            end
            if done then done() end
        end)
    end

    -- ---------------------------------------------------------- ui helpers
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function corner(o, r) Instance.new("UICorner", o).CornerRadius = UDim.new(0, r or 8) end
    local function label(parent, text, size, color, font, xalign, order)
        return mk("TextLabel", {
            BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color,
            Font = font or Enum.Font.Gotham, TextXAlignment = xalign or Enum.TextXAlignment.Left,
            LayoutOrder = order or 0, Size = UDim2.new(1, 0, 0, size + 6),
        }, parent)
    end
    local function bar(parent, pos, size, col)
        local bg = mk("Frame", { Position = pos, Size = size, BackgroundColor3 = Theme.SidebarBg, BorderSizePixel = 0 }, parent)
        corner(bg, 4)
        local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = col or Theme.Accent, BorderSizePixel = 0 }, bg)
        corner(fill, 4)
        return fill
    end
    local function card(parent, h, order, stroke)
        local c = mk("Frame", {
            Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0, LayoutOrder = order or 0,
        }, parent)
        corner(c, 10)
        AddStroke(c, stroke or Theme.Outline, 1)
        return c
    end
    local function newSection(parent)
        local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Visible = false }, parent)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, f)
        return f
    end
    local function header(parent, text, order)
        local h = label(parent, text, 11, Theme.Accent, Enum.Font.GothamBold, Enum.TextXAlignment.Left, order)
        h.Size = UDim2.new(1, 0, 0, 18)
        return h
    end

    -- ---------------------------------------------------------- leaderboard rendering
    local function myValue() return (mode == "week") and D.wxp or D.xp end

    local function renderPos()
        local b = boards[mode]
        local rank, list = b and b.rank, b and b.list
        local me = myValue()
        local p1, p2, p3, c1 = "", "", "", Theme.TextPrimary
        if not list then
            p1, p2 = "Rank —", (b and b.err) or "Open or refresh the board to see where you stand"
        elseif rank then
            p1 = "You are #" .. rank
            local dl = rankDelta[mode]
            if dl and dl > 0 then p1 = p1 .. "   ▲ " .. dl; c1 = Theme.Green
            elseif dl and dl < 0 then p1 = p1 .. "   ▼ " .. (-dl); c1 = Theme.Red end
            if rank == 1 then
                local nx = list[2]
                p2 = nx and ("👑 You lead! " .. commas(math.max(0, me - nx.x)) .. " XP ahead of " .. nx.d) or "👑 You lead the board!"
            else
                local rv = b.rival or list[rank - 1]
                if rv then
                    local gap = rv.x - me + 1
                    p2 = gap <= 0 and ("🔥 You are about to pass " .. rv.d .. " (#" .. (rank - 1) .. ")!")
                        or ("🎯 " .. commas(gap) .. " XP to pass " .. rv.d .. " (#" .. (rank - 1) .. ")")
                end
            end
        else
            p1 = "Not on the board yet"
            p2 = "Your score is uploaded in the background - keep playing!"
        end
        if mode == "week" then
            p3 = "⏳ New weekly race starts in " .. dur(weekLeft()) .. "  ·  this week: " .. commas(D.wxp) .. " XP"
        else
            p3 = "🏅 " .. badgeCount() .. "/" .. #BADGES .. " badges  ·  total " .. commas(D.xp) .. " XP"
        end
        ui.pos1.Text, ui.pos1.TextColor3 = p1, c1
        ui.pos2.Text, ui.pos3.Text = p2, p3
    end

    -- ---------------------------------------------------------- player profile card (opens from the ranks list)
    local function fmtMin(m)
        m = math.max(0, math.floor(tonumber(m) or 0))
        local h = math.floor(m / 60)
        if h >= 24 then return math.floor(h / 24) .. "d " .. (h % 24) .. "h" end
        if h > 0 then return h .. "h " .. (m % 60) .. "m" end
        return m .. "m"
    end

    local function fillProfile(p, e, rankNum)
        local P = ui.prof
        if not P then return end
        local xp = (p and tonumber(p.xp)) or e.xp or e.x or 0
        local lv = levelOf(xp)
        local title, tcol = tierOf(lv)
        P.avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(e.uid) .. "&w=150&h=150"
        P.name.Text = e.d
        P.user.Text = "@" .. e.n
        P.lvl.Text = (rankNum and ("#" .. rankNum .. "  ·  ") or "") .. "Lv " .. lv .. "  " .. title
        P.lvl.TextColor3 = tcol
        P.xp.Text = commas(xp) .. " XP"
        local v = {}
        if p then
            v[1] = fmtMin(p.mins)
            v[2] = commas(tonumber(p.gcount) or 0)
            v[3] = commas(tonumber(p.cmds) or 0)
            v[4] = commas(tonumber(p.ai) or 0)
            v[5] = (tonumber(p.streak) or 0) .. "d  (best " .. (tonumber(p.best) or 0) .. ")"
            v[6] = tostring(tonumber(p.days) or 0)
            local n, bm = 0, tonumber(p.badges) or 0
            for i = 1, #BADGES do if math.floor(bm / 2 ^ (i - 1)) % 2 == 1 then n = n + 1 end end
            v[7] = n .. "/" .. #BADGES
            local ok, s = pcall(function() return os.date("%d %b %Y", tonumber(p.created) or 0) end)
            v[8] = (p.created and ok) and s or "—"
        end
        for i = 1, 8 do P.cells[i].Text = v[i] or "…" end
    end

    local function showProfile(e, rankNum)
        local P = ui.prof
        if not P then return end
        P.frame.Visible = true
        P.uid = e.uid
        pcall(function()
            local sf = ui.root and ui.root.Parent
            if sf and sf:IsA("ScrollingFrame") then sf.CanvasPosition = Vector2.new(0, 0) end
        end)
        local cached = profCache[e.uid]
        if cached and os.clock() - cached.t < 300 then
            fillProfile(cached.p, e, rankNum)
            return
        end
        local isMe = e.uid == Player.UserId
        fillProfile(isMe and {
            xp = D.xp, mins = D.min, gcount = D.gcount, cmds = D.cmds, ai = D.ai, streak = D.streak, best = D.best,
            days = D.days, badges = D.badges,
        } or nil, e, rankNum)
        if profPending[e.uid] or not apiReady() then return end
        profPending[e.uid] = true
        task.spawn(function()
            local code, data = api("GET", "/profile?uid=" .. tostring(e.uid))
            profPending[e.uid] = nil
            if code == 200 and type(data) == "table" and tonumber(data.uid) == e.uid then
                local n = 0
                for _ in pairs(profCache) do n = n + 1 end
                if n > 60 then profCache = {} end
                profCache[e.uid] = { t = os.clock(), p = data }
                if ui.prof and ui.prof.frame.Visible and ui.prof.uid == e.uid then pcall(fillProfile, data, e, rankNum) end
            elseif ui.prof and ui.prof.uid == e.uid and ui.prof.cells then
                ui.prof.cells[8].Text = "unavailable"
            end
        end)
    end

    local function renderBoard()
        if not ui.list then return end
        for _, ch in ipairs(ui.list:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local b = boards[mode]
        renderPos()
        if not b or not b.list then
            ui.status.Text = (b and b.err) or (boardBusy and "Loading..." or "Tap Refresh to load the leaderboard")
            return
        end
        local age = math.floor(os.clock() - b.time)
        ui.status.Text = b.err and b.err or ("Updated " .. age .. "s ago · top " .. BOARD_SIZE .. (mode == "week" and " this week" or " of all time"))
        if #b.list == 0 then
            ui.status.Text = ui.status.Text .. "  ·  nobody yet - be the first!"
        end
        local medal = { Color3.fromRGB(255, 215, 80), Color3.fromRGB(205, 210, 220), Color3.fromRGB(215, 135, 70) }
        local function addRow(order, rankText, e, me, rankColor, medalBg, rankNum)
            local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 36), LayoutOrder = order, BorderSizePixel = 0,
                BackgroundColor3 = me and Theme.Accent or (medalBg or Theme.ContentBg),
                BackgroundTransparency = me and 0.75 or (medalBg and 0.86 or 0),
            }, ui.list)
            corner(row, 6)
            local lv = levelOf(e.xp or e.x)
            local _, tcol = tierOf(lv)
            local rk = label(row, rankText, 12, rankColor or Theme.TextSecondary, Enum.Font.GothamBold)
            rk.Size, rk.Position = UDim2.new(0, 38, 1, 0), UDim2.new(0, 8, 0, 0)
            local rightW = (mode == "all") and (40 + 46 + 72 + 12) or (46 + 72 + 8)
            local av = mk("ImageLabel", {
                Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 46, 0.5, -13), BackgroundColor3 = Theme.SidebarBg,
                BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(e.uid) .. "&w=150&h=150",
            }, row)
            corner(av, 13)
            if medalBg then AddStroke(av, medalBg, 1.5) end
            local nm = label(row, e.d .. (e.d ~= e.n and ("  @" .. e.n) or ""), 11, me and Theme.Accent or Theme.TextPrimary)
            nm.Size, nm.Position, nm.TextTruncate = UDim2.new(1, -(78 + rightW), 1, 0), UDim2.new(0, 78, 0, 0), Enum.TextTruncate.AtEnd
            -- tap the picture or the name to open this player's profile
            local hit = mk("TextButton", {
                Size = UDim2.new(1, -(46 + rightW), 1, 0), Position = UDim2.new(0, 46, 0, 0), BackgroundTransparency = 1,
                Text = "", AutoButtonColor = false, ZIndex = 5, BorderSizePixel = 0,
            }, row)
            PhSkin.Tap(hit, function() showProfile(e, rankNum) end)
            if mode == "all" then
                local bd = label(row, "🏅" .. popcount(e.b or 0), 10, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Right)
                bd.Size, bd.Position = UDim2.new(0, 40, 1, 0), UDim2.new(1, -(46 + 72 + 4 + 40), 0, 0)
            end
            local lb = label(row, "Lv " .. lv, 11, tcol, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
            lb.Size, lb.Position = UDim2.new(0, 46, 1, 0), UDim2.new(1, -(72 + 4 + 46), 0, 0)
            local xp = label(row, commas(e.x), 11, Theme.TextPrimary, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
            xp.Size, xp.Position = UDim2.new(0, 68, 1, 0), UDim2.new(1, -72, 0, 0)
        end
        for i, e in ipairs(b.list) do
            local me = e.uid == Player.UserId
            addRow(i, i <= 3 and ({ "🥇", "🥈", "🥉" })[i] or ("#" .. i), e, me, medal[i], medal[i], i)
        end
        -- you are below the top list: pin your own row at the bottom
        if b.rank and b.rank > #b.list then
            local gap = label(ui.list, "•  •  •", 10, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Center, 1000)
            gap.Size = UDim2.new(1, 0, 0, 14)
            addRow(1001, "#" .. b.rank, {
                uid = Player.UserId, n = Player.Name, d = Player.DisplayName, x = myValue(), xp = D.xp, b = D.badges,
            }, true, Theme.Accent, nil, b.rank)
        end
    end

    local function openBoard(force)
        if boardBusy then return end
        local b = boards[mode]
        local age = b and b.time and (os.clock() - b.time) or 1e9
        if force then
            if os.clock() - lastRefreshClick < REFRESH_CD then
                ui.status.Text = "Please wait " .. math.ceil(REFRESH_CD - (os.clock() - lastRefreshClick)) .. "s before refreshing again"
                return
            end
            lastRefreshClick = os.clock()
        elseif age < BOARD_FRESH then
            renderBoard()
            return
        end
        ui.status.Text = "Loading..."
        local m = mode
        fetchBoard(m, function() if ui.root then pcall(function() renderBoard() end) end end)
    end

    -- ---------------------------------------------------------- refresh everything visible
    local function styleTab(btn, on)
        btn.BackgroundColor3 = on and Theme.Accent or Theme.ContentBg
        btn.BackgroundTransparency = on and 0.8 or 0
        btn.TextColor3 = on and Theme.Accent or Theme.TextSecondary
        btn.UIStroke.Color = on and Theme.Accent or Theme.Outline
    end

    refreshUI = function()
        if not ui.root then return end
        ensureQuestDay()
        local lv = levelOf(D.xp)
        local title, col = tierOf(lv)
        local b = boards.all
        -- overview
        ui.lvl.Text, ui.lvl.TextColor3 = "Level " .. lv .. "  ·  " .. title, col
        local frac, txt
        if lv >= MAX_LEVEL then
            frac, txt = 1, "MAX LEVEL"
        else
            local cur, span = D.xp - base(lv), need(lv)
            frac = math.clamp(cur / span, 0, 1)
            txt = commas(cur) .. " / " .. commas(span) .. " XP to level " .. (lv + 1)
        end
        ui.fill.Size, ui.fill.BackgroundColor3 = UDim2.new(frac, 0, 1, 0), col
        ui.xpTxt.Text = txt
        local rankTxt = (b and b.rank) and ("Rank #" .. b.rank) or "Open Ranks to see your rank"
        ui.total.Text = "Total " .. commas(D.xp) .. " XP  ·  " .. rankTxt
        ui.stats[1].Text, ui.stats[2].Text = hm(D.min), commas(D.cmds)
        ui.stats[3].Text, ui.stats[4].Text = tostring(D.gcount), tostring(D.streak)
        -- next badge
        local best, bestRatio = nil, -1
        for i = 1, #BADGES do
            if not hasBadge(i) then
                local c, g = bprog(i)
                if c / g > bestRatio then best, bestRatio = i, c / g end
            end
        end
        if best then
            local c, g = bprog(best)
            ui.nbTitle.Text = "NEXT BADGE  ·  " .. BADGES[best][1] .. " " .. BADGES[best][2]
            ui.nbFill.Size = UDim2.new(math.clamp(c / g, 0, 1), 0, 1, 0)
            ui.nbTxt.Text = BADGES[best][3] .. "   (" .. commas(c) .. "/" .. commas(g) .. " " .. BADGES[best][6] .. ")"
        else
            ui.nbTitle.Text, ui.nbTxt.Text = "NEXT BADGE", "You unlocked every badge. Legend!"
            ui.nbFill.Size = UDim2.new(1, 0, 1, 0)
        end
        local bonusTomorrow = 50 + math.min(D.streak, 10) * 10
        ui.today1.Text = "🎯 Daily quests: " .. questsDone() .. "/" .. #qList .. " done  ·  reset in " .. dur(dayLeft())
        ui.today2.Text = "🔥 Streak: " .. D.streak .. " day" .. (D.streak == 1 and "" or "s") .. "  ·  tomorrow's login bonus: +" .. bonusTomorrow .. " XP"
        ui.today3.Text = "📅 This week: " .. commas(D.wxp) .. " XP  ·  new race in " .. dur(weekLeft())
        -- quests
        ui.qReset.Text = "resets in " .. dur(dayLeft())
        for i = 1, 3 do
            local q, c = qList[i], ui.quests[i]
            if q then
                local cur = math.min(qCur(q), q[4])
                local done = D.qDone[i]
                c.frame.Visible = true
                c.text.Text = q[2] .. "  " .. string.format(q[3], q[4])
                c.reward.Text = done and "✅ +" .. q[5] .. " XP" or "+" .. q[5] .. " XP"
                c.reward.TextColor3 = done and Theme.Green or Theme.Accent
                c.fill.Size = UDim2.new(cur / q[4], 0, 1, 0)
                c.fill.BackgroundColor3 = done and Theme.Green or Theme.Accent
                c.count.Text = cur .. " / " .. q[4]
            else
                c.frame.Visible = false
            end
        end
        ui.qBonus.Text = D.qBonus and ("🎁 Bonus claimed: +" .. QUEST_BONUS .. " XP  ✅") or ("🎁 Finish all quests today for a +" .. QUEST_BONUS .. " XP bonus")
        ui.qBonus.TextColor3 = D.qBonus and Theme.Green or Theme.TextSecondary
        -- badges
        ui.badgeHdr.Text = "🏅  BADGES  (" .. badgeCount() .. "/" .. #BADGES .. ")"
        for i, c in ipairs(ui.cells) do
            local on = hasBadge(i)
            c.TextTransparency = on and 0 or 0.75
            c.BackgroundTransparency = on and 0 or 0.4
            c.UIStroke.Color = on and Theme.Accent or Theme.Outline
        end
        -- tabs
        for k, btn in pairs(ui.tabs) do styleTab(btn, k == section) end
        styleTab(ui.modeAll, mode == "all")
        styleTab(ui.modeWeek, mode == "week")
        if section == "rk" then renderBoard() end
    end

    local function show(name)
        section = name
        for k, f in pairs(ui.sections) do f.Visible = (k == name) end
        pcall(refreshUI)
        if name == "rk" then openBoard(false) end
    end

    -- ---------------------------------------------------------- build ui
    function L.build(page)
        ui = {}
        ensureQuestDay()
        local root = mk("Frame", {
            Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        }, page)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, root)
        ui.root = root

        -- sub tabs
        local tabBar = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 1 }, root)
        ui.tabs, ui.sections = {}, {}
        local defs = { { "ov", "📊 Overview" }, { "qu", "🎯 Quests" }, { "bd", "🏅 Badges" }, { "rk", "🏆 Ranks" } }
        for i, d in ipairs(defs) do
            local t = mk("TextButton", {
                Size = UDim2.new(0.25, -4, 1, 0), Position = UDim2.new(0.25 * (i - 1), 2, 0, 0),
                Text = d[2], Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
                BackgroundColor3 = Theme.ContentBg, TextColor3 = Theme.TextSecondary, BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, tabBar)
            corner(t, 8)
            AddStroke(t, Theme.Outline, 1)
            PhSkin.Tap(t, function() show(d[1]) end)
            ui.tabs[d[1]] = t
        end

        -- ===== overview =====
        local ov = newSection(root)
        ui.sections.ov = ov
        local pc = card(ov, 98, 1, Theme.Accent)
        local av = mk("ImageLabel", {
            Size = UDim2.new(0, 62, 0, 62), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Theme.SidebarBg,
            BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(Player.UserId) .. "&w=150&h=150",
        }, pc)
        corner(av, 31)
        local nm = label(pc, Player.DisplayName, 15, Theme.TextPrimary, Enum.Font.GothamBold)
        nm.Size, nm.Position, nm.TextTruncate = UDim2.new(1, -92, 0, 20), UDim2.new(0, 82, 0, 10), Enum.TextTruncate.AtEnd
        ui.lvl = label(pc, "", 13, Theme.Accent, Enum.Font.GothamBold)
        ui.lvl.Size, ui.lvl.Position = UDim2.new(1, -92, 0, 18), UDim2.new(0, 82, 0, 32)
        ui.fill = bar(pc, UDim2.new(0, 82, 0, 56), UDim2.new(1, -92, 0, 8))
        ui.xpTxt = label(pc, "", 10, Theme.TextSecondary)
        ui.xpTxt.Size, ui.xpTxt.Position = UDim2.new(1, -92, 0, 14), UDim2.new(0, 82, 0, 68)
        ui.total = label(pc, "", 10, Theme.TextSecondary)
        ui.total.Size, ui.total.Position = UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 1, -20)

        local grid = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = 2 }, ov)
        ui.stats = {}
        for i, s in ipairs({ { "⏱️", "Playtime" }, { "⌨️", "Commands" }, { "🌍", "Games" }, { "🔥", "Streak" } }) do
            local c = mk("Frame", {
                Size = UDim2.new(0.25, -5, 1, 0), Position = UDim2.new(0.25 * (i - 1), 2, 0, 0),
                BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0,
            }, grid)
            corner(c, 8)
            AddStroke(c, Theme.Outline, 1)
            local v = label(c, "0", 13, Theme.TextPrimary, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
            v.Size, v.Position = UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 0, 4)
            local cap = label(c, s[1] .. " " .. s[2], 9, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Center)
            cap.Size, cap.Position = UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 27)
            ui.stats[i] = v
        end

        local nb = card(ov, 62, 3)
        ui.nbTitle = label(nb, "", 11, Theme.Accent, Enum.Font.GothamBold)
        ui.nbTitle.Size, ui.nbTitle.Position = UDim2.new(1, -20, 0, 16), UDim2.new(0, 10, 0, 6)
        ui.nbFill = bar(nb, UDim2.new(0, 10, 0, 28), UDim2.new(1, -20, 0, 7))
        ui.nbTxt = label(nb, "", 10, Theme.TextSecondary)
        ui.nbTxt.Size, ui.nbTxt.Position = UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 0, 40)
        ui.nbTxt.TextTruncate = Enum.TextTruncate.AtEnd

        local td = card(ov, 76, 4)
        ui.today1 = label(td, "", 11, Theme.TextPrimary)
        ui.today1.Size, ui.today1.Position = UDim2.new(1, -20, 0, 18), UDim2.new(0, 10, 0, 6)
        ui.today2 = label(td, "", 11, Theme.TextPrimary)
        ui.today2.Size, ui.today2.Position = UDim2.new(1, -20, 0, 18), UDim2.new(0, 10, 0, 28)
        ui.today3 = label(td, "", 11, Theme.TextPrimary)
        ui.today3.Size, ui.today3.Position = UDim2.new(1, -20, 0, 18), UDim2.new(0, 10, 0, 50)
        for _, l in ipairs({ ui.today1, ui.today2, ui.today3 }) do l.TextTruncate = Enum.TextTruncate.AtEnd end

        local note = label(ov, "XP: 2 per active minute · +1 per command (40/h) · +2 per AI message (10/day) · quests · daily login bonus + streak · +25 per new game", 9, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Left, 5)
        note.Size, note.AutomaticSize, note.TextWrapped = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, true

        -- ===== quests =====
        local qu = newSection(root)
        ui.sections.qu = qu
        local qh = mk("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1 }, qu)
        local qt = label(qh, "🎯  DAILY QUESTS", 11, Theme.Accent, Enum.Font.GothamBold)
        qt.Size = UDim2.new(0.6, 0, 1, 0)
        ui.qReset = label(qh, "", 10, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Right)
        ui.qReset.Size, ui.qReset.Position = UDim2.new(0.4, 0, 1, 0), UDim2.new(0.6, 0, 0, 0)
        ui.quests = {}
        for i = 1, 3 do
            local f = card(qu, 62, 1 + i)
            local t = label(f, "", 12, Theme.TextPrimary, Enum.Font.GothamBold)
            t.Size, t.Position, t.TextTruncate = UDim2.new(1, -110, 0, 18), UDim2.new(0, 10, 0, 8), Enum.TextTruncate.AtEnd
            local r = label(f, "", 11, Theme.Accent, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
            r.Size, r.Position = UDim2.new(0, 100, 0, 18), UDim2.new(1, -110, 0, 8)
            local fl = bar(f, UDim2.new(0, 10, 0, 34), UDim2.new(1, -20, 0, 7))
            local cnt = label(f, "", 10, Theme.TextSecondary)
            cnt.Size, cnt.Position = UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 0, 44)
            ui.quests[i] = { frame = f, text = t, reward = r, fill = fl, count = cnt }
        end
        local bc = card(qu, 34, 5)
        ui.qBonus = label(bc, "", 11, Theme.TextSecondary, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
        ui.qBonus.Size, ui.qBonus.Position = UDim2.new(1, -20, 1, 0), UDim2.new(0, 10, 0, 0)
        local qn = label(qu, "New quests every day. Quests finish automatically - just use Phantom normally.", 9, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Left, 6)
        qn.Size, qn.AutomaticSize, qn.TextWrapped = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, true

        -- ===== badges =====
        local bd = newSection(root)
        ui.sections.bd = bd
        ui.badgeHdr = header(bd, "", 1)
        local bg = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, bd)
        mk("UIGridLayout", { CellSize = UDim2.new(0, 42, 0, 42), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bg)
        local detail = label(bd, "Tap a badge to see how to earn it", 10, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Left, 3)
        detail.Size, detail.AutomaticSize, detail.TextWrapped = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, true
        ui.cells = {}
        for i, b in ipairs(BADGES) do
            local cell = mk("TextButton", {
                Text = b[1], TextSize = 22, Font = Enum.Font.Gotham, TextColor3 = Theme.TextPrimary,
                BackgroundColor3 = Theme.ContentBg, AutoButtonColor = false, LayoutOrder = i, BorderSizePixel = 0,
            }, bg)
            corner(cell, 8)
            AddStroke(cell, Theme.Outline, 1)
            PhSkin.Tap(cell, function()
                local c, g = bprog(i)
                detail.Text = b[1] .. " " .. b[2] .. "  -  " .. b[3]
                    .. (hasBadge(i) and "   ✅ Unlocked" or ("   🔒 " .. commas(c) .. "/" .. commas(g) .. (b[6] ~= "" and (" " .. b[6]) or "")))
                detail.TextColor3 = hasBadge(i) and Theme.Green or Theme.TextSecondary
            end)
            ui.cells[i] = cell
        end

        -- ===== ranks =====
        local rk = newSection(root)
        ui.sections.rk = rk
        local mb = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 1 }, rk)
        local function modeBtn(text, x, w, m)
            local t = mk("TextButton", {
                Size = UDim2.new(0, w, 1, 0), Position = UDim2.new(0, x, 0, 0), Text = text, Font = Enum.Font.GothamBold,
                TextSize = 10, AutoButtonColor = false, BackgroundColor3 = Theme.ContentBg, TextColor3 = Theme.TextSecondary, BorderSizePixel = 0,
            }, mb)
            corner(t, 6)
            AddStroke(t, Theme.Outline, 1)
            PhSkin.Tap(t, function()
                mode = m
                pcall(refreshUI)
                openBoard(false)
            end)
            return t
        end
        ui.modeAll = modeBtn("🌍 All-time", 0, 92, "all")
        ui.modeWeek = modeBtn("📅 This week", 98, 100, "week")
        local rf = mk("TextButton", {
            Size = UDim2.new(0, 84, 1, 0), Position = UDim2.new(1, -84, 0, 0), BackgroundColor3 = Theme.SidebarBg,
            Text = "🔄 Refresh", TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, BorderSizePixel = 0,
        }, mb)
        corner(rf, 6)
        AddStroke(rf, Theme.Accent, 1)
        PhSkin.Tap(rf, function() openBoard(true) end)

        local pcard = card(rk, 76, 2, Theme.Accent)
        ui.pos1 = label(pcard, "", 15, Theme.TextPrimary, Enum.Font.GothamBold)
        ui.pos1.Size, ui.pos1.Position = UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 6)
        ui.pos2 = label(pcard, "", 11, Theme.TextPrimary)
        ui.pos2.Size, ui.pos2.Position = UDim2.new(1, -20, 0, 16), UDim2.new(0, 10, 0, 30)
        ui.pos3 = label(pcard, "", 10, Theme.TextSecondary)
        ui.pos3.Size, ui.pos3.Position = UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 0, 52)
        for _, l in ipairs({ ui.pos1, ui.pos2, ui.pos3 }) do l.TextTruncate = Enum.TextTruncate.AtEnd end

        local upd = label(rk, "🔄 The leaderboard updates about every 20 minutes - your progress is uploaded in the background. Tap a picture or name to open a profile.", 9, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Left, 3)
        upd.Size, upd.AutomaticSize, upd.TextWrapped = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, true

        -- profile card (hidden until a player is tapped)
        local pf = mk("Frame", { Size = UDim2.new(1, 0, 0, 262), BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0, LayoutOrder = 0, Visible = false }, rk)
        corner(pf, 8)
        AddStroke(pf, Theme.Accent, 1)
        local PF = { frame = pf, cells = {} }
        ui.prof = PF
        PF.avatar = mk("ImageLabel", { Size = UDim2.new(0, 60, 0, 60), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Theme.SidebarBg, BorderSizePixel = 0, Image = "" }, pf)
        corner(PF.avatar, 30)
        PF.name = label(pf, "", 14, Theme.TextPrimary, Enum.Font.GothamBold)
        PF.name.Size, PF.name.Position, PF.name.TextTruncate = UDim2.new(1, -90, 0, 18), UDim2.new(0, 78, 0, 10), Enum.TextTruncate.AtEnd
        PF.user = label(pf, "", 10, Theme.TextSecondary)
        PF.user.Size, PF.user.Position, PF.user.TextTruncate = UDim2.new(1, -90, 0, 14), UDim2.new(0, 78, 0, 29), Enum.TextTruncate.AtEnd
        PF.lvl = label(pf, "", 11, Theme.Accent, Enum.Font.GothamBold)
        PF.lvl.Size, PF.lvl.Position, PF.lvl.TextTruncate = UDim2.new(1, -90, 0, 16), UDim2.new(0, 78, 0, 44), Enum.TextTruncate.AtEnd
        PF.xp = label(pf, "", 10, Theme.TextSecondary)
        PF.xp.Size, PF.xp.Position = UDim2.new(1, -90, 0, 14), UDim2.new(0, 78, 0, 60)
        local cdefs = { "⏱️ Playtime", "🌍 Games played", "⌨️ Commands", "🤖 AI chats", "🔥 Streak", "📅 Days active", "🏅 Badges", "🗓️ Joined" }
        for i, cd in ipairs(cdefs) do
            local cc, rr = (i - 1) % 2, math.floor((i - 1) / 2)
            local cell = mk("Frame", {
                Size = UDim2.new(0.5, -14, 0, 30), Position = UDim2.new(0.5 * cc, cc == 0 and 10 or 4, 0, 84 + rr * 34),
                BackgroundColor3 = Theme.SidebarBg, BorderSizePixel = 0,
            }, pf)
            corner(cell, 6)
            local cap = label(cell, cd, 9, Theme.TextSecondary)
            cap.Size, cap.Position = UDim2.new(1, -8, 0, 12), UDim2.new(0, 6, 0, 2)
            local val = label(cell, "…", 11, Theme.TextPrimary, Enum.Font.GothamBold)
            val.Size, val.Position, val.TextTruncate = UDim2.new(1, -8, 0, 14), UDim2.new(0, 6, 0, 14), Enum.TextTruncate.AtEnd
            PF.cells[i] = val
        end
        local function pbtn(text, xs, xo, fn)
            local b = mk("TextButton", {
                Size = UDim2.new(0.5, -14, 0, 28), Position = UDim2.new(xs, xo, 0, 226), BackgroundColor3 = Theme.SidebarBg, Text = text,
                TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, BorderSizePixel = 0,
            }, pf)
            corner(b, 6)
            AddStroke(b, Theme.Accent, 1)
            PhSkin.Tap(b, fn)
        end
        pbtn("🔗 Copy profile link", 0, 10, function()
            local link = "https://www.roblox.com/users/" .. tostring(PF.uid or 0) .. "/profile"
            if type(setclipboard) == "function" and pcall(setclipboard, link) then
                pcall(SendNotification, "Profile link copied ✓", Theme.Accent)
            else
                pcall(SendNotification, link, Theme.Accent)
            end
        end)
        pbtn("X  Close", 0.5, 4, function() pf.Visible = false end)

        ui.status = label(rk, "", 10, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Left, 4)
        ui.status.Size = UDim2.new(1, 0, 0, 14)
        ui.list = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 5 }, rk)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, ui.list)

        -- refresh when the tab is opened
        page:GetPropertyChangedSignal("Visible"):Connect(function()
            if page.Visible then
                pcall(refreshUI)
                if section == "rk" then openBoard(false) end
            end
        end)
        show(section)
    end

    -- ---------------------------------------------------------- start
    -- last-chance upload (leave / kick / disconnect / teleport / app to background); at most once per 45 s
    local lastFlush = -1e9
    local function flush()
        if not started or not alive then return end
        local c = os.clock()
        if c - lastFlush < 45 then return end
        if D.pm <= 0 and D.pc <= 0 and D.pa <= 0 and #D.pg == 0 then return end
        lastFlush = c
        pcall(syncNow, true)
    end

    function L.start(opts)
        local function hookCmd()
            pcall(function() PhSkin.Cmd.onExec = function(raw) L.award("cmd", raw) end end)
        end
        if started and alive then
            -- UI was rebuilt (theme / skin reload): only attach the new page, keep the running loops
            if opts.frame then pcall(L.build, opts.frame) end
            hookCmd()
            return
        end
        started, alive = true, true
        load()
        ensureQuestDay()
        local addConn = opts.addConn or function(c) return c end

        if opts.frame then
            local ok, err = pcall(L.build, opts.frame)
            if not ok then pcall(warn, "[Phantom] level ui: " .. tostring(err)) end
        end

        lastInput = os.clock()
        addConn(UserInputService.InputBegan:Connect(function() lastInput = os.clock() end))
        hookCmd()

        -- unsent progress is sent right away when the game is left, you get kicked / disconnected,
        -- a teleport starts or the app goes to the background (the server then checks it like any other upload)
        pcall(function()
            addConn(game:GetService("Players").PlayerRemoving:Connect(function(p) if p == Player then flush() end end))
        end)
        pcall(function()
            addConn(GuiService.ErrorMessageChanged:Connect(function(msg) if msg and msg ~= "" then flush() end end))
        end)
        pcall(function() addConn(Player.OnTeleport:Connect(function() flush() end)) end)
        pcall(function() addConn(UserInputService.WindowFocusReleased:Connect(function() flush() end)) end)
        pcall(function() addConn(game:GetService("NetworkClient").ChildRemoved:Connect(function() flush() end)) end)

        -- daily bonus + new game bonus (a few seconds late so it does not collide with the boot animation)
        task.delay(10, function()
            if not alive then return end
            local today = dayId()
            if D.lastDay ~= today then
                if D.lastDay == today - 1 then D.streak = D.streak + 1 else D.streak = 1 end
                D.best = math.max(D.best, D.streak)
                D.days = D.days + 1
                D.lastDay = today
                local bonus = 50 + math.min(D.streak - 1, 10) * 10
                addXP(bonus)
                pcall(SendNotification, "📅 Daily bonus +" .. bonus .. " XP  (streak " .. D.streak .. ")", Theme.Green)
            end
            local pid = tostring(game.PlaceId)
            if not D.games[pid] and D.gcount < 500 then
                D.games[pid] = 1
                D.gcount = D.gcount + 1
                if #D.pg < 20 then D.pg[#D.pg + 1] = game.PlaceId end
                addXP(25)
            end
            checkQuests()
            checkBadges()
            save()
            pcall(refreshUI)
        end)

        task.spawn(function()
            local acc, sinceSave = 0, 0
            while alive do
                task.wait(5)
                if not alive then break end
                if os.clock() - lastInput < 120 then acc = acc + 5 end   -- only count time you are actually active
                sinceSave = sinceSave + 5
                if acc >= 60 then
                    acc = acc - 60
                    ensureQuestDay()
                    D.min, D.qPlay = D.min + 1, D.qPlay + 1
                    D.pm = math.min(D.pm + 1, 600)
                    addXP(2)
                    checkQuests()
                end
                if sinceSave >= 60 then
                    sinceSave = 0
                    checkBadges()
                    save()
                    if os.time() - D.lastSync >= SYNC_EVERY or not sessionSynced then syncNow() end
                    if ui.root and opts.frame and opts.frame.Visible then pcall(refreshUI) end
                end
            end
        end)

        addConn({ Connected = true, Disconnect = function()
            alive = false
            checkBadges()
            save()
            -- last upload when the script is closed (only if enough is waiting; the server ignores it if too early)
            if D.pm >= 5 or D.pc > 0 or D.pa > 0 or #D.pg > 0 then pcall(syncNow, true) end
        end })
    end

    function L.fetchProfile(uid, cb)
        if not apiReady() then cb(nil) return end
        task.spawn(function()
            local code, data = api("GET", "/profile?uid=" .. tostring(uid))
            cb(code == 200 and type(data) == "table" and data or nil)
        end)
    end

    function L.levelInfo(xp)
        local lv = levelOf(xp)
        local t, c = tierOf(lv)
        return lv, t, c
    end

    return L
end)()
