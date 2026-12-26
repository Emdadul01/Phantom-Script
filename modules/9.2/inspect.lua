--PHANTOM_MODULE inspect 9.2
PhSkin.Inspect = (function()
    local I = { chips = {}, targets = {}, kinds = {}, rowTarget = {}, onChange = {} }
    local Players = game:GetService("Players")

    -- rows that get a target chip (button/toggle title -> which target they use)
    for _, n in ipairs({
        "👗 Copy Outfit (Visual)", "🦜 Chat Mimic", "🌀 Teleport to Player", "🧲 Bring Player (Client)", "👀 Spectate Player",
        "🏃 Follow Player", "🌐 View Profile (Copy URL)", "📋 Get Player Info", "🌀 Orbit Player",
    }) do I.kinds[n] = "player" end
    for _, n in ipairs({
        "🌪️ Fling Selected Player", "🌀 Fling V2 — Selected Player", "🔁 Loop Kill V2", "🔁 Loop Kill", "🎯 Aimlock", "🔙 Teleport Behind Player",
    }) do I.kinds[n] = "combat" end

    local CHIP_W = 84
    local ui = {}                    -- the open window (empty when closed)
    local mode, pickKind, pickKey = "inspect", "player", nil
    local locked = {}                -- main-window scroll frames paused while the popup is open
    local wired = false
    local joined, seen = {}, {}      -- userId -> time we saw them arrive
    local startTime = os.time()
    local cache = {}                 -- userId -> { t = os.clock(), d = details }
    local current = nil              -- { id, name, display, player }
    local filterText, lastLookup = "", -1e9
    local liveToken, refreshQueued = 0, false

    -- ------------------------------------------------------ small helpers
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        if parent then o.Parent = parent end
        return o
    end
    local function corner(o, r) mk("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) end
    local function label(parent, text, size, color, font, xa)
        return mk("TextLabel", {
            BackgroundTransparency = 1, Text = text, TextSize = size or 11, TextColor3 = color or Theme.TextPrimary,
            Font = font or Enum.Font.Gotham, TextXAlignment = xa or Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 16),
        }, parent)
    end
    local function commas(n)
        local s = tostring(math.floor(tonumber(n) or 0))
        local k
        repeat s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
        return s
    end
    local function dur(sec)
        sec = math.max(0, math.floor(sec))
        local h, m = math.floor(sec / 3600), math.floor(sec % 3600 / 60)
        if h > 0 then return h .. "h " .. m .. "m" end
        return m .. "m"
    end
    local function fmtMin(m)
        m = math.max(0, math.floor(tonumber(m) or 0))
        local h = math.floor(m / 60)
        if h >= 24 then return math.floor(h / 24) .. "d " .. (h % 24) .. "h" end
        if h > 0 then return h .. "h " .. (m % 60) .. "m" end
        return m .. "m"
    end
    local function dateInfo(iso)
        local y, mo, d = string.match(tostring(iso or ""), "^(%d+)-(%d+)-(%d+)")
        if not y then return nil end
        local ok, t = pcall(os.time, { year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = 12 })
        if not ok or not t then return nil end
        local days = math.max(0, math.floor((os.time() - t) / 86400))
        local yrs = math.floor(days / 365.25)
        local mon = math.floor((days - yrs * 365.25) / 30.44)
        local okd, ds = pcall(os.date, "%d %b %Y", t)
        return (okd and ds or (y .. "-" .. mo .. "-" .. d)) .. "  (" .. (yrs > 0 and (yrs .. "y ") or "") .. mon .. "m)"
    end
    local function notify(text, color) pcall(SendNotification, text, color or Theme.Accent) end
    local function copy(text, okMsg)
        if type(setclipboard) == "function" and pcall(setclipboard, text) then notify(okMsg or "Copied ✓", Theme.Accent)
        else notify(text, Theme.Accent) end
    end
    local function pageAlive()
        return ui.overlay ~= nil and ui.overlay.Parent ~= nil
    end
    local function nameOf(p) return (p.DisplayName ~= "" and p.DisplayName) or p.Name end

    -- ------------------------------------------------------ targets: every row (Teleport, Spectate, ...) keeps its OWN player
    function I.bind(kind, getter, setter)        -- "last chosen" mirror, used by the command bar
        I.targets[kind] = { get = getter, set = setter }
    end
    function I.get(key)
        local p = I.rowTarget[key]
        if p and p.Parent == Players then return p end
        return nil
    end
    function I.refreshChips()
        local alive = {}
        for _, c in ipairs(I.chips) do
            if c.btn and c.btn.Parent then
                alive[#alive + 1] = c
                local p = I.get(c.key)
                c.btn.Text = p and ("👤 " .. nameOf(p)) or "👤 Select"
                c.btn.TextColor3 = p and Theme.Accent or Theme.TextSecondary
                c.stroke.Color = p and Theme.Accent or Theme.Outline
            end
        end
        I.chips = alive
    end
    function I.set(key, p)
        I.rowTarget[key] = p
        local kind = I.kinds[key]
        local t = kind and I.targets[kind]
        if p and t and t.set then pcall(t.set, p) end
        local cb = I.onChange[key]
        if cb then pcall(cb, p) end
        I.refreshChips()
    end
    function I.setAll(kind, p)                   -- same player for every row of that kind
        for key, k in pairs(I.kinds) do
            if k == kind then I.rowTarget[key] = p; local cb = I.onChange[key]; if cb then pcall(cb, p) end end
        end
        local t = I.targets[kind]
        if p and t and t.set then pcall(t.set, p) end
        I.refreshChips()
    end
    function I.isOpen() return pageAlive() end

    -- "pick a player first" for every row that needs one
    local lastWarn = 0
    local function needPlayer(text)
        if os.clock() - lastWarn < 0.8 then return end
        lastWarn = os.clock()
        notify("Select a player first — tap the 👤 Select chip on this row", Theme.Red)
    end
    function I.guardButton(text, cb)
        return function(...)
            if not I.get(text) then needPlayer(text) return end
            return cb(...)
        end
    end
    function I.guardToggle(text, cb, getHandle)
        return function(state, ...)
            if state and not I.get(text) then
                needPlayer(text)
                task.defer(function()
                    local h = getHandle()
                    if h and h.SetState then pcall(h.SetState, h, false) end
                end)
                return
            end
            return cb(state, ...)
        end
    end

    -- the page behind the popup must not scroll with it
    local function lockMain()
        local mf = _PhMainFrame
        if not (mf and mf.Parent) then return end
        for _, d in ipairs(mf:GetDescendants()) do
            if d:IsA("ScrollingFrame") and d.ScrollingEnabled then
                d.ScrollingEnabled = false
                locked[#locked + 1] = d
            end
        end
    end
    local function unlockMain()
        for _, d in ipairs(locked) do
            if d.Parent then d.ScrollingEnabled = true end
        end
        locked = {}
    end

    -- ------------------------------------------------------ web (public Roblox endpoints, never needs your login)
    local function web(url, method, body)
        local req = getHttpRequest()
        if not req then return nil, nil end
        local ok, res = pcall(function()
            return req({
                Url = url, Method = method or "GET", Headers = { ["Content-Type"] = "application/json" },
                Body = body and HttpService:JSONEncode(body) or nil,
            })
        end)
        if not ok or type(res) ~= "table" then return nil, nil end
        local okj, data = pcall(HttpService.JSONDecode, HttpService, res.Body or "")
        return res.StatusCode, okj and data or nil
    end

    -- ------------------------------------------------------ details card
    local CELLS = {
        { "id", "🆔 UserId" }, { "created", "📅 Account created" },
        { "friends", "👥 Friends" }, { "followers", "👣 Followers" },
        { "following", "➡️ Following" }, { "status", "🔰 Status" },
        { "team", "🏳️ Team" }, { "premium", "💎 Premium" },
        { "dist", "📍 Distance" }, { "hp", "❤️ Health" },
        { "insrv", "🕒 In this server" }, { "friend", "🤝 Friend with you" },
        { "phantom", "⚡ Phantom" }, { "groups", "🏘️ Groups" },
    }

    local function setCell(key, text)
        local c = ui.cells and ui.cells[key]
        if c then c.Text = text end
    end

    local function renderDetail()
        if not ui.detailScroll or not current then return end
        local id = current.id
        local entry = cache[id]
        local d = entry and entry.d or {}
        local p = current.player
        if p and p.Parent ~= Players then p = nil end
        local inServer = p ~= nil

        ui.avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(id) .. "&w=150&h=150"
        local display = d.display or current.display or current.name or "…"
        local uname = d.name or current.name
        ui.name.Text = display .. (d.verified and "  ✔" or "")
        ui.user.Text = (uname and ("@" .. uname) or "@…") .. (inServer and "  ·  in this server" or "  ·  not in this server")

        setCell("id", tostring(id))
        if d.created then setCell("created", dateInfo(d.created) or tostring(d.created))
        elseif inServer then setCell("created", tostring(p.AccountAge) .. " days old")
        elseif d.missing then setCell("created", "not found")
        else setCell("created", "…") end
        setCell("friends", d.friends and commas(d.friends) or (d.missing and "—" or "…"))
        setCell("followers", d.followers and commas(d.followers) or (d.missing and "—" or "…"))
        setCell("following", d.following and commas(d.following) or (d.missing and "—" or "…"))
        if d.limited then setCell("status", "busy, try later")
        elseif d.banned then setCell("status", "🚫 Banned")
        elseif d.created then setCell("status", d.verified and "Verified" or "Normal")
        else setCell("status", "…") end

        if inServer then
            setCell("team", p.Team and p.Team.Name or "None")
            local okp, prem = pcall(function() return p.MembershipType == Enum.MembershipType.Premium end)
            setCell("premium", okp and (prem and "Yes" or "No") or "—")
            local t0 = seen[id] and joined[id]
            setCell("insrv", t0 and dur(os.time() - t0) or ("≥ " .. dur(os.time() - startTime)))
        else
            setCell("team", "—"); setCell("premium", "—"); setCell("insrv", "—")
            setCell("dist", "—"); setCell("hp", "—")
        end
        setCell("friend", d.isFriend == nil and "…" or (d.isFriend and "Yes" or "No"))
        if d.phantom == nil then setCell("phantom", "…")
        elseif d.phantom == false then setCell("phantom", "Not on leaderboard")
        else
            local lv, title = 1, ""
            pcall(function() lv, title = PhSkin.Level.levelInfo(d.phantom.xp) end)
            setCell("phantom", "Lv " .. tostring(lv) .. "  " .. tostring(title))
        end
        setCell("groups", d.groups and tostring(#d.groups) or (d.missing and "—" or "…"))

        -- long lines
        local bio = d.bio and d.bio ~= "" and d.bio or nil
        if bio and #bio > 160 then bio = string.sub(bio, 1, 157) .. "..." end
        ui.bio.Text = "📝  " .. (bio or (d.created and "No bio" or "…"))
        if d.oldNames and #d.oldNames > 0 then ui.names.Text = "🏷️  Previous names: " .. table.concat(d.oldNames, ", ")
        else ui.names.Text = "🏷️  Previous names: " .. (d.oldNames and "none" or "…") end
        if d.groups and #d.groups > 0 then
            local g = {}
            for i = 1, math.min(4, #d.groups) do g[i] = d.groups[i] end
            ui.grp.Text = "🏘️  " .. table.concat(g, ", ") .. (#d.groups > 4 and ("  +" .. (#d.groups - 4) .. " more") or "")
        else ui.grp.Text = "🏘️  " .. (d.groups and "No groups" or "…") end
        if type(d.phantom) == "table" then
            local ph = d.phantom
            ui.ph.Text = "⚡  Phantom: " .. commas(ph.xp) .. " XP  ·  " .. fmtMin(ph.mins) .. " played  ·  " ..
                commas(ph.gcount) .. " games  ·  " .. commas(ph.cmds) .. " commands  ·  " .. (tonumber(ph.streak) or 0) .. " day streak"
            ui.ph.Visible = true
        else ui.ph.Visible = false end
        ui.setTarget.Visible = inServer and p ~= Player
    end

    local function updateLive()
        local p = current and current.player
        if not p or p.Parent ~= Players then return end
        local myC, tC = Player.Character, p.Character
        local a, b = myC and myC:FindFirstChild("HumanoidRootPart"), tC and tC:FindFirstChild("HumanoidRootPart")
        if a and b then setCell("dist", string.format("%.0f studs", (a.Position - b.Position).Magnitude)) else setCell("dist", "—") end
        local hum = tC and tC:FindFirstChildOfClass("Humanoid")
        if hum then setCell("hp", string.format("%.0f / %.0f", hum.Health, hum.MaxHealth)) else setCell("hp", "—") end
    end

    local function startLive()
        liveToken = liveToken + 1
        local my = liveToken
        task.spawn(function()
            while my == liveToken and pageAlive() and ui.detailScroll and ui.detailScroll.Visible do
                pcall(updateLive)
                task.wait(1)
            end
        end)
    end

    local function loadDetails(id)
        local entry = cache[id]
        if entry and os.clock() - entry.t < 600 and entry.d.created then return end
        if not entry then entry = { t = os.clock(), d = {} }; cache[id] = entry end
        local d = entry.d
        local function upd() if current and current.id == id and pageAlive() then pcall(renderDetail) end end
        task.spawn(function()
            local code, u = web("https://users.roblox.com/v1/users/" .. id)
            if code == 200 and type(u) == "table" then
                d.name, d.display, d.created, d.bio = u.name, u.displayName, u.created, u.description
                d.banned, d.verified = u.isBanned == true, u.hasVerifiedBadge == true
                d.limited, d.missing = nil, nil
            elseif code == 404 or code == 400 then d.missing = true
            elseif code == 429 then d.limited = true
            end
            if not d.created then
                entry.t = os.clock() - 590   -- allow another try soon
                upd()
                return
            end
            upd()
            for _, spec in ipairs({
                { "friends", "https://friends.roblox.com/v1/users/" .. id .. "/friends/count" },
                { "followers", "https://friends.roblox.com/v1/users/" .. id .. "/followers/count" },
                { "following", "https://friends.roblox.com/v1/users/" .. id .. "/followings/count" },
            }) do
                local c, r = web(spec[2])
                if c == 200 and type(r) == "table" then d[spec[1]] = tonumber(r.count) end
                upd()
            end
            local c4, h = web("https://users.roblox.com/v1/users/" .. id .. "/username-history?limit=10&sortOrder=Desc")
            if c4 == 200 and type(h) == "table" and type(h.data) == "table" then
                d.oldNames = {}
                for i, row in ipairs(h.data) do if i <= 6 and row.name then d.oldNames[#d.oldNames + 1] = row.name end end
            end
            upd()
            local c5, g = web("https://groups.roblox.com/v2/users/" .. id .. "/groups/roles")
            if c5 == 200 and type(g) == "table" and type(g.data) == "table" then
                d.groups = {}
                for _, row in ipairs(g.data) do
                    if type(row.group) == "table" and row.group.name then d.groups[#d.groups + 1] = row.group.name end
                end
            end
            upd()
        end)
        task.spawn(function()
            local okf, isF = pcall(function() return Player:IsFriendsWith(id) end)
            d.isFriend = okf and isF == true or false
            upd()
        end)
        pcall(function()
            PhSkin.Level.fetchProfile(id, function(p)
                d.phantom = p or false
                upd()
            end)
        end)
    end

    -- ------------------------------------------------------ window pieces
    local function closeWindow()
        liveToken = liveToken + 1
        local ov = ui.overlay
        ui = {}
        current = nil
        if ov then pcall(function() ov:Destroy() end) end
        pcall(unlockMain)
    end

    local function showDetail(on)
        if not ui.detailScroll then return end
        ui.detailScroll.Visible = on
        for _, o in ipairs({ ui.searchRow, ui.status, ui.count, ui.listScroll }) do o.Visible = not on end
        if not on then liveToken = liveToken + 1; current = nil end
    end

    local function openEntry(e)
        if mode ~= "inspect" or not ui.detailScroll then return end
        current = e
        showDetail(true)
        ui.detailScroll.CanvasPosition = Vector2.new(0, 0)
        renderDetail()
        loadDetails(e.id)
        startLive()
    end

    local function openById(id, name, display)
        local p = Players:GetPlayerByUserId(id)
        openEntry({ id = id, name = (p and p.Name) or name, display = (p and p.DisplayName) or display, player = p })
    end

    local function pickPlayer(p)
        I.set(pickKey, p)
        notify("Target: " .. nameOf(p), Theme.Accent)
        closeWindow()
    end

    -- ------------------------------------------------------ in this server list + search
    local function matches(p, q)
        if q == "" then return true end
        return string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true)
            or string.find(tostring(p.UserId), q, 1, true)
    end

    local function row(parent, order, avatarId, line1, line2, onClick, accent)
        local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order, BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0 }, parent)
        corner(r, 8)
        if accent then AddStroke(r, Theme.Accent, 1) end
        local textX = 10
        if avatarId then
            local av = mk("ImageLabel", {
                Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(0, 6, 0.5, -15), BackgroundColor3 = Theme.SidebarBg, BorderSizePixel = 0,
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(avatarId) .. "&w=150&h=150",
            }, r)
            corner(av, 15)
            textX = 42
        end
        local l1 = label(r, line1, 12, Theme.TextPrimary, Enum.Font.GothamBold)
        l1.Size, l1.Position, l1.TextTruncate = UDim2.new(1, -textX - 8, 0, 16), UDim2.new(0, textX, 0, 5), Enum.TextTruncate.AtEnd
        local l2 = label(r, line2, 10, Theme.TextSecondary)
        l2.Size, l2.Position, l2.TextTruncate = UDim2.new(1, -textX - 8, 0, 13), UDim2.new(0, textX, 0, 22), Enum.TextTruncate.AtEnd
        local hit = mk("TextButton", { Name = "PhHit", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, r)
        if PhSkin.Press then pcall(PhSkin.Press.watch, hit) end
        PhSkin.Tap(hit, onClick)
        return r
    end

    local function refreshList()
        if not ui.list or not pageAlive() then return end
        for _, ch in ipairs(ui.list:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local all = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if mode == "inspect" or p ~= Player then all[#all + 1] = p end
        end
        table.sort(all, function(a, b) return string.lower(a.DisplayName) < string.lower(b.DisplayName) end)
        local q = filterText
        local shown = {}
        for _, p in ipairs(all) do if matches(p, q) then shown[#shown + 1] = p end end
        ui.count.Text = q == "" and ("👥  In this server (" .. #all .. ")") or ("👥  Matches in this server (" .. #shown .. " of " .. #all .. ")")
        local sel = mode == "pick" and I.get(pickKey) or nil
        for i, p in ipairs(shown) do
            row(ui.list, i, p.UserId, nameOf(p) .. (p == Player and "  (you)" or ""), "@" .. p.Name .. "  ·  ID " .. p.UserId, function()
                if mode == "pick" then pickPlayer(p) else openById(p.UserId, p.Name, p.DisplayName) end
            end, sel == p)
        end
        if #shown == 0 then
            local e = label(ui.list, q == "" and "Nobody else is in this server" or "No player here matches that", 11, Theme.TextSecondary, Enum.Font.Gotham, Enum.TextXAlignment.Center)
            e.Size, e.LayoutOrder = UDim2.new(1, 0, 0, 26), 1
        end
        if mode == "pick" and sel then
            local b = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 900, BackgroundColor3 = Theme.SidebarBg, BorderSizePixel = 0, AutoButtonColor = false,
                Text = "X  Clear selection", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Red,
            }, ui.list)
            corner(b, 8)
            PhSkin.Tap(b, function()
                I.set(pickKey, nil)
                notify("Target cleared", Theme.Accent)
                closeWindow()
            end)
        end
        if mode == "inspect" and q ~= "" and #q >= 3 then
            local isId = string.match(q, "^%d+$") ~= nil
            row(ui.list, 600, nil, "🌐  Look up \"" .. string.sub(ui.box.Text, 1, 24) .. "\" on Roblox",
                isId and "Search by UserId (works for players who are not here)" or "Search any Roblox username (not only this server)",
                function() I.search(ui.box.Text, true) end, true)
        end
    end

    local function queueRefresh()
        if refreshQueued then return end
        refreshQueued = true
        task.delay(0.3, function()
            refreshQueued = false
            pcall(refreshList)
            pcall(I.refreshChips)
            if current and current.player and current.player.Parent ~= Players then
                current.player = nil
                pcall(renderDetail)
            end
        end)
    end

    local function clearExtra()
        if not ui.extra then return end
        for _, ch in ipairs(ui.extra:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
    end

    -- search anywhere on Roblox (exact username first, then similar names)
    local function globalLookup(text)
        if os.clock() - lastLookup < 2 then ui.status.Text = "Please wait a moment before searching again"; return end
        lastLookup = os.clock()
        ui.status.Text = "Searching Roblox..."
        task.spawn(function()
            local id, name, display
            local code, r = web("https://users.roblox.com/v1/usernames/users", "POST", { usernames = { text }, excludeBannedUsers = false })
            if code == 200 and type(r) == "table" and type(r.data) == "table" and r.data[1] then
                local u = r.data[1]
                id, name, display = tonumber(u.id), u.name, u.displayName
            end
            if not pageAlive() then return end
            if id then
                ui.status.Text = ""
                clearExtra()
                openById(id, name, display)
                return
            end
            -- similar names
            local c2, s = web("https://users.roblox.com/v1/users/search?keyword=" .. HttpService:UrlEncode(text) .. "&limit=10")
            if not pageAlive() then return end
            if c2 == 200 and type(s) == "table" and type(s.data) == "table" and #s.data > 0 then
                ui.status.Text = "No exact username - similar users:"
                clearExtra()
                for i, u in ipairs(s.data) do
                    if i > 5 then break end
                    row(ui.extra, i, u.id, tostring(u.displayName or u.name), "@" .. tostring(u.name) .. "  ·  ID " .. tostring(u.id), function()
                        clearExtra(); ui.status.Text = ""
                        openById(tonumber(u.id), u.name, u.displayName)
                    end, false)
                end
            elseif code == 429 or c2 == 429 then
                ui.status.Text = "Roblox is busy right now, try again in a minute"
            elseif code == nil then
                ui.status.Text = "Could not reach Roblox (your executor needs HTTP request support)"
            else
                ui.status.Text = "No user found for \"" .. string.sub(text, 1, 24) .. "\""
            end
        end)
    end

    function I.search(text, forceGlobal)
        if not pageAlive() then return end
        text = string.gsub(tostring(text or ""), "^%s+", "")
        text = string.gsub(text, "%s+$", "")
        if text == "" then ui.status.Text = ""; clearExtra(); return end
        clearExtra()
        ui.status.Text = ""
        local low = string.lower(text)
        if mode == "pick" then
            local only, count = nil, 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= Player and matches(p, low) then only, count = p, count + 1 end
            end
            if count == 1 then pickPlayer(only)
            elseif count == 0 then ui.status.Text = "No player in this server matches \"" .. string.sub(text, 1, 24) .. "\""
            else ui.status.Text = count .. " players match - tap one below" end
            return
        end
        if string.match(text, "^%d+$") and #text >= 3 then
            local id = tonumber(text)
            if id and id > 0 then
                openById(id, nil, nil)
                return
            end
        end
        if not forceGlobal then
            -- exact match in this server first, then a single partial match
            local partial, count = nil, 0
            for _, p in ipairs(Players:GetPlayers()) do
                if string.lower(p.Name) == low or string.lower(p.DisplayName) == low then
                    openById(p.UserId, p.Name, p.DisplayName)
                    return
                end
                if matches(p, low) then partial, count = p, count + 1 end
            end
            if count == 1 then openById(partial.UserId, partial.Name, partial.DisplayName); return end
            if count > 1 then ui.status.Text = count .. " players match - tap one below, or use the Roblox lookup row"; return end
        end
        globalLookup(text)
    end

    local function wire()
        if wired then return end
        wired = true
        for _, p in ipairs(Players:GetPlayers()) do joined[p.UserId] = startTime end
        AddConnection(Players.PlayerAdded:Connect(function(p)
            joined[p.UserId], seen[p.UserId] = os.time(), true
            queueRefresh()
        end))
        AddConnection(Players.PlayerRemoving:Connect(function() queueRefresh() end))
    end

    -- ------------------------------------------------------ the window
    local function build()
        if not ScreenGui or not ScreenGui.Parent then return end
        closeWindow()
        local old = ScreenGui:FindFirstChild("PhantomPlayerHub")
        if old then old:Destroy() end
        wire()
        filterText = ""

        local sz = ScreenGui.AbsoluteSize
        local W = math.clamp(sz.X - 24, 270, 400)
        local H = math.clamp(sz.Y - 24, 250, 480)
        ui = { cells = {} }

        local overlay = mk("TextButton", {
            Name = "PhantomPlayerHub", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5,
            Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 5000,
        }, ScreenGui)
        ui.overlay = overlay
        PhSkin.Tap(overlay, closeWindow)

        local popup = mk("Frame", {
            Size = UDim2.new(0, W, 0, H), Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2), BackgroundColor3 = Theme.SidebarBg,
            BorderSizePixel = 0, Active = true, ZIndex = 5001, ClipsDescendants = true,
        }, overlay)
        corner(popup, 14)
        AddStroke(popup, Theme.Accent, 1.5)
        -- every child must sit above the popup itself (works whatever ZIndexBehavior the ScreenGui uses)
        popup.DescendantAdded:Connect(function(o)
            if not o:IsA("GuiObject") then return end
            local d, a = 1, o.Parent
            while a and a ~= popup do d = d + 1; a = a.Parent end
            o.ZIndex = 5001 + d + (o.Name == "PhHit" and 4 or 0)
        end)

        -- title bar
        local tb = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0 }, popup)
        local title = label(tb, mode == "inspect" and "🔍  Inspect Player" or ("👤  Player for:  " .. tostring(pickKey or "")), 13, Theme.TextPrimary, Enum.Font.GothamBold)
        title.Size, title.Position, title.TextTruncate = UDim2.new(1, -60, 1, 0), UDim2.new(0, 14, 0, 0), Enum.TextTruncate.AtEnd
        local x = mk("TextButton", {
            Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -38, 0.5, -14), BackgroundColor3 = Color3.fromRGB(50, 30, 30),
            Text = "X", TextColor3 = Theme.Red, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false, BorderSizePixel = 0,
        }, tb)
        corner(x, 14)
        PhSkin.Tap(x, closeWindow)

        -- search row
        local sr = mk("Frame", { Position = UDim2.new(0, 10, 0, 50), Size = UDim2.new(1, -20, 0, 34), BackgroundTransparency = 1 }, popup)
        ui.searchRow = sr
        ui.box = mk("TextBox", {
            Size = UDim2.new(1, -46, 1, 0), BackgroundColor3 = Theme.ContentBg, Text = "",
            PlaceholderText = mode == "inspect" and "Username, display name or UserId" or "Search name or UserId",
            PlaceholderColor3 = Theme.TextSecondary, TextColor3 = Theme.TextPrimary, Font = Enum.Font.Gotham, TextSize = 12,
            ClearTextOnFocus = false, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, sr)
        corner(ui.box, 8)
        AddStroke(ui.box, Theme.Outline, 1)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 6) }, ui.box)
        local sb = mk("TextButton", {
            Size = UDim2.new(0, 40, 1, 0), Position = UDim2.new(1, -40, 0, 0), BackgroundColor3 = Theme.Accent, Text = "🔍",
            TextSize = 14, AutoButtonColor = false, BorderSizePixel = 0, TextColor3 = Theme.TextPrimary, Font = Enum.Font.GothamBold,
        }, sr)
        corner(sb, 8)
        PhSkin.Tap(sb, function() I.search(ui.box.Text, false) end)
        ui.box.FocusLost:Connect(function(enter) if enter then I.search(ui.box.Text, false) end end)
        local typing = 0
        ui.box:GetPropertyChangedSignal("Text"):Connect(function()
            typing = typing + 1
            local my = typing
            task.delay(0.25, function()
                if my ~= typing or not pageAlive() then return end
                filterText = string.lower((string.gsub(string.gsub(ui.box.Text, "^%s+", ""), "%s+$", "")))
                refreshList()
            end)
        end)

        ui.status = label(popup, "", 10, Theme.TextSecondary)
        ui.status.Position, ui.status.Size, ui.status.TextTruncate = UDim2.new(0, 12, 0, 88), UDim2.new(1, -24, 0, 14), Enum.TextTruncate.AtEnd
        ui.count = label(popup, "", 10, Theme.TextSecondary, Enum.Font.GothamBold)
        ui.count.Position, ui.count.Size = UDim2.new(0, 12, 0, 104), UDim2.new(1, -24, 0, 14)

        local ls = mk("ScrollingFrame", {
            Position = UDim2.new(0, 10, 0, 124), Size = UDim2.new(1, -20, 1, -134), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }, popup)
        ui.listScroll = ls
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, ls)
        ui.list = mk("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, ls)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, ui.list)
        ui.extra = mk("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, ls)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, ui.extra)

        if mode == "inspect" then
            -- details page (replaces the list while a player is open)
            local ds = mk("ScrollingFrame", {
                Position = UDim2.new(0, 10, 0, 50), Size = UDim2.new(1, -20, 1, -60), BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
            }, popup)
            ui.detailScroll = ds
            local det = mk("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, ds)
            mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, det)

            local back = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Theme.ContentBg, Text = "‹   Back to list", TextColor3 = Theme.Accent,
                Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = 0,
            }, det)
            corner(back, 8)
            PhSkin.Tap(back, function() showDetail(false); refreshList() end)

            local head = mk("Frame", { Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, LayoutOrder = 1 }, det)
            ui.avatar = mk("ImageLabel", { Size = UDim2.new(0, 56, 0, 56), BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0, Image = "" }, head)
            corner(ui.avatar, 28)
            ui.name = label(head, "", 15, Theme.TextPrimary, Enum.Font.GothamBold)
            ui.name.Size, ui.name.Position, ui.name.TextTruncate = UDim2.new(1, -68, 0, 20), UDim2.new(0, 66, 0, 8), Enum.TextTruncate.AtEnd
            ui.user = label(head, "", 10, Theme.TextSecondary)
            ui.user.Size, ui.user.Position, ui.user.TextTruncate = UDim2.new(1, -68, 0, 14), UDim2.new(0, 66, 0, 30), Enum.TextTruncate.AtEnd

            local grid = mk("Frame", { Size = UDim2.new(1, 0, 0, #CELLS / 2 * 36), BackgroundTransparency = 1, LayoutOrder = 2 }, det)
            for i, c in ipairs(CELLS) do
                local col, rr = (i - 1) % 2, math.floor((i - 1) / 2)
                local cell = mk("Frame", {
                    Size = UDim2.new(0.5, -3, 0, 32), Position = UDim2.new(0.5 * col, col == 0 and 0 or 3, 0, rr * 36),
                    BackgroundColor3 = Theme.ContentBg, BorderSizePixel = 0,
                }, grid)
                corner(cell, 6)
                local cap = label(cell, c[2], 9, Theme.TextSecondary)
                cap.Size, cap.Position = UDim2.new(1, -8, 0, 12), UDim2.new(0, 6, 0, 2)
                local val = label(cell, "…", 11, Theme.TextPrimary, Enum.Font.GothamBold)
                val.Size, val.Position, val.TextTruncate = UDim2.new(1, -8, 0, 14), UDim2.new(0, 6, 0, 15), Enum.TextTruncate.AtEnd
                ui.cells[c[1]] = val
            end

            local function wrapLine(order)
                local l = label(det, "", 10, Theme.TextSecondary)
                l.LayoutOrder = order
                l.Size, l.AutomaticSize, l.TextWrapped = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, true
                return l
            end
            ui.ph = wrapLine(3)
            ui.bio = wrapLine(4)
            ui.names = wrapLine(5)
            ui.grp = wrapLine(6)

            local btns = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 7 }, det)
            mk("UIGridLayout", {
                CellSize = UDim2.new(0.5, -3, 0, 30), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
                FillDirection = Enum.FillDirection.Horizontal,
            }, btns)
            local function pbtn(text, order, fn)
                local b = mk("TextButton", {
                    BackgroundColor3 = Theme.ContentBg, Text = text, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold,
                    TextSize = 11, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = order,
                }, btns)
                corner(b, 8)
                AddStroke(b, Theme.Accent, 1)
                PhSkin.Tap(b, fn)
                return b
            end
            pbtn("📋 Copy UserId", 1, function() if current then copy(tostring(current.id), "UserId copied ✓") end end)
            pbtn("🔗 Copy profile link", 2, function() if current then copy("https://www.roblox.com/users/" .. current.id .. "/profile", "Profile link copied ✓") end end)
            ui.setTarget = pbtn("🎯 Set as target", 3, function()
                local p = current and current.player
                if p and p.Parent == Players then
                    I.setAll("player", p)
                    notify("Target set for all player features: " .. nameOf(p), Theme.Accent)
                    closeWindow()
                end
            end)
        end

        pcall(lockMain)
        refreshList()
        task.defer(function() if ui.box and ui.box.Parent and mode == "inspect" then pcall(function() ui.box:CaptureFocus() end) end end)
    end

    function I.open(m, kind, key)
        mode, pickKind, pickKey = m or "inspect", kind or "player", key
        local ok, err = pcall(build)
        if not ok then notify("Player window error: " .. tostring(err), Theme.Red) end
    end

    -- ------------------------------------------------------ the chip that sits on a row
    -- called right after a row was created in `parent`; finds that row and docks a small target chip on its right side
    function I.attach(parent, kind, key)
        local row
        for _, c in ipairs(parent:GetChildren()) do
            if c:IsA("GuiObject") then row = c end
        end
        if not row then return end
        local box = row
        if row:IsA("Frame") then
            for _, c in ipairs(row:GetChildren()) do
                if c:IsA("GuiButton") then box = c; break end
            end
        end
        if box:FindFirstChild("PhPickChip") then return end

        -- leftmost thing already docked on the right (arrow / switch / bind button)
        local left, found = -10, false
        for _, c in ipairs(box:GetChildren()) do
            if c:IsA("GuiObject") and c.Visible and c.Position.X.Scale >= 0.99 and c.Size.X.Scale == 0 then
                local l = c.Position.X.Offset - c.AnchorPoint.X * c.Size.X.Offset
                if not found or l < left then left, found = l, true end
            end
        end
        local right = left - (found and 8 or 4)

        -- make the title / description stop before the chip
        local limit = right - CHIP_W - 8
        for _, c in ipairs(box:GetChildren()) do
            if c:IsA("TextLabel") and c.Position.X.Scale == 0 and c.Position.X.Offset > 0 and (c.Size.X.Scale > 0.3 or c.Size.X.Offset < 0) then
                local s = c.Size
                c.Size = UDim2.new(1, limit - c.Position.X.Offset, s.Y.Scale, s.Y.Offset)
            end
        end

        local chip = mk("TextButton", {
            Name = "PhPickChip", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, right, 0.5, 0), Size = UDim2.new(0, CHIP_W, 0, 26),
            BackgroundColor3 = Theme.SidebarBg, BorderSizePixel = 0, AutoButtonColor = false, Text = "👤 Select", TextSize = 10,
            Font = Enum.Font.GothamBold, TextColor3 = Theme.TextSecondary, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = box.ZIndex + 6,
        }, box)
        corner(chip, 7)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, chip)
        local stroke = AddStroke(chip, Theme.Outline, 1)
        if PhSkin.Press then pcall(PhSkin.Press.watch, chip) end
        PhSkin.Tap(chip, function() I.open("pick", kind, key) end)
        I.chips[#I.chips + 1] = { btn = chip, kind = kind, key = key, stroke = stroke }
        I.refreshChips()
    end

    return I
end)()
