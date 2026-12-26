--PHANTOM_MODULE search 9.2
PhSkin.Search = (function()
local PhSearch = {}
do
    local lower, gsub, find, sub, byte, gmatch = string.lower, string.gsub, string.find, string.sub, string.byte, string.gmatch
    local floor, abs = math.floor, math.abs
    local sort, concat = table.sort, table.concat

    local function norm(s)
        s = lower(tostring(s or ""))
        s = gsub(s, "[^%w]+", " ")
        s = gsub(s, "^%s+", "")
        s = gsub(s, "%s+$", "")
        return s
    end
    PhSearch.normalize = norm

    local function stem(w)
        local n = #w
        if n > 5 and sub(w, -3) == "ing" then return sub(w, 1, n - 3) end
        if n > 4 and sub(w, -2) == "es" then return sub(w, 1, n - 2) end
        if n > 3 and sub(w, -1) == "s" and sub(w, -2) ~= "ss" then return sub(w, 1, n - 1) end
        return w
    end

    local stemCache = {}
    local function stemC(w)
        local r = stemCache[w]
        if r == nil then r = stem(w); stemCache[w] = r end
        return r
    end

    local function osa(a, b, maxd)
        local la, lb = #a, #b
        if abs(la - lb) > maxd then return maxd + 1 end
        local prev2, prev = {}, {}
        for j = 0, lb do prev[j] = j end
        for i = 1, la do
            local cur = { [0] = i }
            local rowMin = i
            local ai = byte(a, i)
            for j = 1, lb do
                local bj = byte(b, j)
                local v = prev[j] + 1
                local x = cur[j - 1] + 1
                if x < v then v = x end
                x = prev[j - 1] + ((ai == bj) and 0 or 1)
                if x < v then v = x end
                if i > 1 and j > 1 and ai == byte(b, j - 1) and byte(a, i - 1) == bj then
                    x = prev2[j - 2] + 1
                    if x < v then v = x end
                end
                cur[j] = v
                if v < rowMin then rowMin = v end
            end
            if rowMin > maxd then return maxd + 1 end
            prev2, prev = prev, cur
        end
        return prev[lb]
    end

    PhSearch.Tabs = {}
    local frameTab, aliasTab = {}, {}

    function PhSearch.setTabs(list)
        PhSearch.Tabs, frameTab, aliasTab = {}, {}, {}
        for order, t in ipairs(list or {}) do
            local rec = { key = t.key, label = t.label or string.upper(t.key), order = order, words = {} }
            local seen = {}
            for w in gmatch(norm(rec.label .. " " .. rec.key .. " " .. tostring(t.kw or "")), "%S+") do
                if not seen[w] then seen[w] = true; rec.words[#rec.words + 1] = w end
            end
            PhSearch.Tabs[#PhSearch.Tabs + 1] = rec
            for _, f in ipairs(t.frames or {}) do frameTab[f] = rec end
            aliasTab[norm(rec.key)] = rec
            aliasTab[norm(rec.label)] = rec
            for _, a in ipairs(t.aliases or {}) do aliasTab[norm(a)] = rec end
        end
    end

    function PhSearch.tabOf(entry) return entry and frameTab[entry.f] or nil end

    local function resolveTab(a)
        if a == "" then return nil end
        if aliasTab[a] then return { aliasTab[a] } end
        local found, seen = {}, {}
        for alias, tab in pairs(aliasTab) do
            if sub(alias, 1, #a) == a and not seen[tab] then seen[tab] = true; found[#found + 1] = tab end
        end
        if #found == 0 and #a >= 3 then
            local bestD = 2
            for alias, tab in pairs(aliasTab) do
                local d = osa(a, alias, 1)
                if d <= 1 then
                    if d < bestD then bestD = d; found = { tab }; seen = { [tab] = true }
                    elseif d == bestD and not seen[tab] then seen[tab] = true; found[#found + 1] = tab end
                end
            end
        end
        if #found == 0 then return nil end
        sort(found, function(x, y) return x.order < y.order end)
        return found
    end

    PhSearch.Keywords = {
        ["enable fly"] = "flight flying hover levitate air glide",
        ["enable vehicle fly"] = "vfly car plane flight fly",
        ["flight speed"] = "fly speed",
        ["vfly speed"] = "vehicle flight speed",
        ["noclip ghost mode"] = "clip through walls phase collide collision",
        ["infinite jump"] = "inf jump multi jump air jump double jump",
        ["speed boost"] = "walkspeed ws run sprint faster fast walk speed",
        ["speed value"] = "walkspeed ws walk speed run sprint",
        ["jump boost"] = "jump power high jump jumppower",
        ["bunny hop"] = "bhop",
        ["custom gravity"] = "float low gravity",
        ["moon gravity"] = "low gravity float",
        ["teleport to coordinates"] = "tp xyz position goto",
        ["tp tool"] = "click teleport click tp teleport tool",
        ["teleport to spawn"] = "tp spawn respawn point reset",
        ["fast ladder"] = "climb climbing ladder speed truss",
        ["ladder speed"] = "climb climbing fast ladder",
        ["vehicle speed modifier"] = "car boost drive driving train bike",
        ["vehicle speed multiplier"] = "car boost drive driving train bike",
        ["walk on air skywalk"] = "platform float sky walk air walk",
        ["auto sprint"] = "run shift always run",
        ["record movement"] = "recorder macro path record",
        ["replay recorded path"] = "macro playback play recording",

        ["enable master esp"] = "esp all toggle wallhack wh master switch",
        ["show boxes"] = "box esp boxes bounding",
        ["see through walls"] = "wallhack wh xray x ray chams",
        ["show skeleton"] = "bones skeleton esp",
        ["show health bar"] = "hp bar health esp",
        ["show names"] = "name esp username nametag",
        ["show distance"] = "range studs how far",
        ["show health text"] = "hp number health esp",
        ["show equipped tool"] = "weapon held item tool esp",
        ["team check"] = "teammates friendly team esp ignore team",
        ["enable highlights"] = "glow outline highlight chams",
        ["item tool esp"] = "loot items tools esp",
        ["esp color r"] = "red colour rgb",
        ["esp color g"] = "green colour rgb",
        ["esp color b"] = "blue colour rgb",

        ["x ray vision"] = "xray see through walls transparent wallhack",
        ["fullbright light"] = "bright light brightness fullbright night vision dark",
        ["no fog"] = "fog clear mist clouds",
        ["invisible mode fe"] = "invis invisible vanish hide character",
        ["field of view fov"] = "fov camera zoom wide",
        ["enable custom zoom"] = "zoom camera distance max zoom",
        ["unlimited zoom"] = "zoom camera far infinite",
        ["camera noclip"] = "camera clip through walls cam",
        ["headless local"] = "head no head headless",
        ["time of day"] = "clock night day sun lighting",
        ["fps watermark"] = "fps counter frame rate display",
        ["show ping overlay"] = "ping latency ms",
        ["custom crosshair"] = "aim dot reticle crosshair",
        ["minimap radar"] = "radar map minimap players nearby",
        ["player list overlay"] = "players list leaderboard overlay",
        ["name spoof local"] = "fake name display name nick",
        ["first person lock"] = "first person fp 1st person",
        ["player trail"] = "trail rainbow trail",
        ["character glow"] = "light glow neon",
        ["visual shader presets"] = "shader hdr bloom graphics filter reshade",
        ["day night loop"] = "cycle time loop",
        ["show invisible walls"] = "invisible walls reveal barriers hitbox parts",
        ["damage indicator"] = "damage numbers dmg",

        ["auto heal"] = "regen regenerate health hp heal",
        ["god mode health lock"] = "godmode invincible immortal infinite health hp",
        ["kill all npcs"] = "npc kill bots mobs",
        ["aimlock"] = "aimbot aim lock camlock target lock",
        ["enable hitbox expander"] = "hitbox hbe big head bigger hitbox",
        ["visualize hitboxes"] = "hitbox show box selection",
        ["reach extender"] = "reach sword range melee tool range",
        ["auto clicker"] = "autoclick click spam macro tool",
        ["desync anti aim"] = "desync antiaim",
        ["teleport behind player"] = "tp behind backstab target",
        ["kill aura range"] = "aura distance radius",
        ["select player"] = "target pick choose player",

        ["teleport to player"] = "tp goto player go to",
        ["bring player client"] = "bring pull player",
        ["spectate player"] = "spectate watch view cam follow camera",
        ["follow player"] = "follow chase stalk",
        ["orbit player"] = "orbit circle around",
        ["chat mimic"] = "copy chat repeat say mimic",
        ["chat spam"] = "spam message repeat",
        ["chat logger"] = "log chat history messages",
        ["copy outfit visual"] = "avatar clothes copy skin outfit",
        ["reset outfit"] = "avatar clothes restore revert",
        ["get player info"] = "info id userid username",
        ["view profile copy url"] = "profile link url roblox",

        ["save current position"] = "save waypoint checkpoint location",
        ["teleport to position"] = "tp waypoint saved goto",
        ["tween to position"] = "tween smooth fly waypoint",
        ["walk to position"] = "walk waypoint saved",

        ["afk screen mode"] = "black screen idle afk",
        ["auto reconnect"] = "reconnect rejoin disconnect",
        ["anti kick 20m"] = "afk idle kick 20 minutes",
        ["anti afk virtual input"] = "afk idle kick mouse",
        ["auto rejoin on death"] = "rejoin die respawn",

        ["copy job id"] = "jobid server id copy",
        ["join by job id"] = "jobid join server id",
        ["rejoin server"] = "rejoin reconnect reload game",
        ["server hop low pop"] = "serverhop switch server small empty",
        ["server hop low ping"] = "serverhop switch server best ping latency",
        ["server hop high pop"] = "serverhop switch server full busy",
        ["server hop random"] = "serverhop switch server",
        ["server hop oldest"] = "serverhop switch server old",
        ["browse servers"] = "server list find servers",

        ["lock gui drag"] = "lock buttons hud move drag",
        ["reload script"] = "restart refresh reload",
        ["unload script"] = "close remove uninstall exit destroy",
        ["theme selector"] = "colour color skin appearance dark light",
        ["ui style"] = "classic folio ember interface skin layout design",
        ["ui animations"] = "animation smooth tween effects",
        ["change keybind"] = "key bind hotkey shortcut menu key",
        ["reset config"] = "reset settings default wipe",
        ["send feedback"] = "suggest suggestion idea report bug",
        ["custom notification"] = "notify toast message",
        ["rainbow ui accent"] = "rgb rainbow color accent",

        ["fps cap"] = "framerate limit max fps unlock",
        ["potato mode no textures"] = "low graphics textures fps boost",
        ["potato water terrain"] = "low graphics water terrain fps boost",
        ["force graphics level 1"] = "lowest graphics quality low",
        ["disable 3d render afk mode"] = "render off 3d rendering afk save cpu gpu",
        ["disable shadows"] = "shadow light fps",
        ["disable vfx no particles"] = "particles effects fps",
        ["mute all sounds"] = "sound audio volume silent mute",
        ["sound volume control"] = "audio volume sound",
        ["blockmesh world ultra fps"] = "block mesh low poly lag fps",
        ["delete far away parts"] = "lag remove far parts fps",
        ["lod mode simplify far parts"] = "lag distance fps lod",
        ["clear ground items"] = "drop dropped items lag",

        ["anti fling"] = "protection protect antifling safe",
        ["anti cframe teleport"] = "anti tp rubberband teleport protection",
        ["anti void"] = "void fall protection",
        ["anti stun anti slow"] = "stun slow freeze protection",
        ["anti ragdoll"] = "ragdoll protection fall",
        ["auto leave low hp"] = "leave kick low health hp save",
        ["instant interact"] = "prompt proximity hold e instant",
        ["get btools local"] = "btools building tools f3x clone delete move",
        ["click delete tool"] = "delete click remove part tool",
        ["no sit"] = "seat sit prevent",
        ["item magnet"] = "magnet loot pull collect items",
        ["auto collect parts"] = "collect touch pickup coins farm",

        ["phantom ai chat"] = "bot gemini assistant ask help chatgpt",
        ["global name tag"] = "tag nametag premium title",
        ["enable my premium tag"] = "tag nametag premium",
        ["show others tags"] = "tags users phantom",
        ["enable global chat"] = "chat global cross game",
        ["copy discord link"] = "discord invite community support",
    }

    local Groups = {
        { "tp", "teleport", "warp", "goto" }, { "fly", "flying", "flight", "hover", "levitate" },
        { "noclip", "phase", "walkthrough" }, { "esp", "wallhack", "wh", "chams" },
        { "hp", "health", "life" }, { "fps", "framerate" },
        { "afk", "idle", "away" }, { "rejoin", "reconnect", "relog" },
        { "server", "lobby" }, { "invisible", "invis", "vanish" },
        { "fast", "faster", "rapid", "speedy" },
        { "jump", "leap", "bhop" }, { "gravity", "grav" }, { "aimlock", "aimbot", "camlock" },
        { "hitbox", "hbe" }, { "tool", "gear", "item" }, { "chat", "message", "msg" },
        { "copy", "clipboard" }, { "color", "colour", "rgb" }, { "camera", "cam", "pov" },
        { "delete", "remove", "erase", "destroy" }, { "position", "pos", "coords", "coordinates", "waypoint" },
        { "reload", "restart", "refresh" }, { "unload", "uninstall" },
        { "theme", "skin", "appearance" }, { "ping", "latency" }, { "spin", "rotate" },
        { "anti", "protection", "protect" }, { "sit", "seat" }, { "ladder", "climb", "stairs" },
        { "vehicle", "car", "drive", "driving" }, { "god", "godmode", "invincible", "immortal" },
        { "ui", "gui", "menu", "interface" }, { "kill", "slay" }, { "heal", "regen", "regenerate" },
    }
    local groupOf = {}
    for gi, g in ipairs(Groups) do
        for _, w in ipairs(g) do
            groupOf[w] = groupOf[w] or {}
            groupOf[w][#groupOf[w] + 1] = gi
            local s = stem(w)
            if s ~= w then groupOf[s] = groupOf[s] or {}; groupOf[s][#groupOf[s] + 1] = gi end
        end
    end

    local docCache = setmetatable({}, { __mode = "k" })

    local function wordList(text, seen, list)
        for w in gmatch(norm(text), "%S+") do
            if not seen[w] then seen[w] = true; list[#list + 1] = w end
        end
    end

    local function getDoc(e)
        local d = docCache[e]
        if d then return d end
        local nameN = norm(e.n)
        local nameW, descW, kwW, synW = {}, {}, {}, {}
        local seenN, seenD, seenK = {}, {}, {}
        wordList(nameN, seenN, nameW)
        wordList(e.d, seenD, descW)
        wordList(e.k, seenK, kwW)
        wordList(PhSearch.Keywords[nameN], seenK, kwW)

        for i = 1, #nameW - 1 do
            local c = nameW[i] .. nameW[i + 1]
            if not seenK[c] then seenK[c] = true; kwW[#kwW + 1] = c end
        end

        local extra = {}
        local function expand(list)
            for _, w in ipairs(list) do
                local gl = groupOf[w] or groupOf[stem(w)]
                if gl then
                    for _, gi in ipairs(gl) do
                        for _, sw in ipairs(Groups[gi]) do
                            if not seenK[sw] and not seenN[sw] then seenK[sw] = true; extra[#extra + 1] = sw end
                        end
                    end
                end
            end
        end
        expand(nameW); expand(kwW); expand(descW)
        d = { nameN = nameN, nameW = nameW, kwW = kwW, synW = extra, descW = descW }
        docCache[e] = d
        return d
    end

    local function rawWordScore(tok, tl, w)
        if w == tok then return 100 end
        if tl >= 3 and stemC(w) == stemC(tok) then return 95 end
        if sub(w, 1, tl) == tok then return 80 + floor(10 * tl / #w) end
        if tl >= 3 and find(w, tok, 1, true) then return 45 end
        if tl == 3 and #w == 3 and byte(w, 1) == byte(tok, 1) and osa(tok, w, 1) <= 1 then

            local a1, a2, a3 = byte(tok, 1, 3)
            local b1, b2, b3 = byte(w, 1, 3)
            if (a2 == b3 and a3 == b2) or (a1 == b2 and a2 == b1) then return 45 end
        end
        if tl >= 3 and #w > tl and tl * 2 >= #w and byte(w, 1) == byte(tok, 1) then

            local pos, ok = 1, true
            for i = 1, tl do
                local a = find(w, sub(tok, i, i), pos, true)
                if not a then ok = false; break end
                pos = a + 1
            end
            if ok then return 38 end
        end
        if tl >= 4 then
            local maxd = (tl >= 8) and 2 or 1
            local d = osa(tok, w, maxd)
            if d <= maxd then return 62 - d * 12 end
            if #w > tl then
                d = osa(tok, sub(w, 1, tl), maxd)
                if d <= maxd then return 54 - d * 12 end
            end
        end
        return 0
    end

    local memo, memoTokens = {}, 0
    local function wordScore(tok, tl, w)
        local m = memo[tok]
        if not m then
            if memoTokens > 300 then memo, memoTokens = {}, 0 end
            m = {}
            memo[tok] = m
            memoTokens = memoTokens + 1
        end
        local v = m[w]
        if v == nil then v = rawWordScore(tok, tl, w); m[w] = v end
        return v
    end

    local function fieldScore(tok, tl, list)
        local best = 0
        for i = 1, #list do
            local s = wordScore(tok, tl, list[i])
            if s > best then best = s; if s == 100 then break end end
        end
        return best
    end

    local W_KEY, W_SYN, W_TAB, W_DESC = 0.85, 0.6, 0.7, 0.55

    local function scoreDoc(doc, tab, terms)
        local total, matched, allInName = 0, 0, true
        for i = 1, #terms do
            local t = terms[i]
            local tl = #t
            local sName = fieldScore(t, tl, doc.nameW)
            local best = sName
            local s = fieldScore(t, tl, doc.kwW) * W_KEY
            if s > best then best = s end
            s = fieldScore(t, tl, doc.synW) * W_SYN
            if s > best then best = s end
            if tab then
                s = fieldScore(t, tl, tab.words) * W_TAB
                if s > best then best = s end
            end
            s = fieldScore(t, tl, doc.descW) * W_DESC
            if s > best then best = s end
            if best > 0 then matched = matched + 1; total = total + best end
            if sName == 0 then allInName = false end
        end
        return total, matched, allInName
    end

    function PhSearch.parse(raw)
        local q = { terms = {}, filters = {}, bad = {}, listTabs = false }
        local seen = {}
        for part in gmatch(tostring(raw or ""), "%S+") do
            local p = lower(part)
            local isF = sub(p, 1, 1) == "/" or sub(p, 1, 4) == "tab:"
            if isF then
                local name = norm(sub(p, 1, 1) == "/" and sub(p, 2) or sub(p, 5))
                if name == "" then
                    q.listTabs = true
                else
                    local tabs = resolveTab(name)
                    if tabs then
                        for _, t in ipairs(tabs) do
                            if not seen[t] then seen[t] = true; q.filters[#q.filters + 1] = t end
                        end
                    else
                        q.bad[#q.bad + 1] = name
                    end
                end
            else
                for w in gmatch(norm(p), "%S+") do q.terms[#q.terms + 1] = w end
            end
        end
        return q
    end

    local function suggest(registry, terms)
        local vocab, seen = {}, {}
        for _, e in ipairs(registry) do
            local d = getDoc(e)
            for _, list in ipairs({ d.nameW, d.kwW }) do
                for _, w in ipairs(list) do
                    if not seen[w] then seen[w] = true; vocab[#vocab + 1] = w end
                end
            end
        end
        local out, changed = {}, false
        for i, t in ipairs(terms) do
            out[i] = t
            if #t >= 4 and not seen[t] then
                local bestW, bestD = nil, 3
                for _, w in ipairs(vocab) do
                    local d = osa(t, w, 2)
                    if d < bestD or (d == bestD and bestW and #w < #bestW) then bestD = d; bestW = w end
                end
                if bestW and bestD <= 2 then out[i] = bestW; changed = true end
            end
        end
        return changed and concat(out, " ") or nil
    end

    function PhSearch.run(registry, raw, opts)
        opts = opts or {}
        local limit = opts.limit or 80
        local q = PhSearch.parse(raw)
        local out = {
            results = {}, terms = q.terms, filters = q.filters, bad = q.bad, listTabs = q.listTabs,
            partial = false, total = 0, query = concat(q.terms, " "),
        }
        local hasF = #q.filters > 0
        if #q.terms == 0 and not hasF then out.empty = true; return out end
        registry = registry or {}

        local allow
        if hasF then allow = {}; for _, t in ipairs(q.filters) do allow[t] = true end end
        local phrase = out.query
        local nT = #q.terms

        local lastIdx = {}
        for idx, e in ipairs(registry) do lastIdx[norm(e.n) .. "|" .. tostring(e.f)] = idx end

        local strict, loose = {}, {}
        for idx, e in ipairs(registry) do
            local tab = frameTab[e.f]
            if ((not allow) or (tab and allow[tab])) and lastIdx[norm(e.n) .. "|" .. tostring(e.f)] == idx then
                do
                    if nT == 0 then
                        strict[#strict + 1] = { e = e, tab = tab, score = 0, idx = idx, len = 0 }
                    else
                        local doc = getDoc(e)
                        local total, matched, allInName = scoreDoc(doc, tab, q.terms)
                        if matched > 0 then
                            local score = total / nT
                            if matched == nT then
                                if find(doc.nameN, phrase, 1, true) then score = score + 30 end
                                if sub(doc.nameN, 1, #phrase) == phrase then score = score + 15 end
                                if allInName then score = score + 12 end
                                strict[#strict + 1] = { e = e, tab = tab, score = score, idx = idx, len = #doc.nameN }
                            else
                                loose[#loose + 1] = { e = e, tab = tab, score = score, idx = idx, len = #doc.nameN, partial = true }
                            end
                        end
                    end
                end
            end
        end

        local list = strict
        if #strict == 0 and #loose > 0 then list = loose; out.partial = true end
        sort(list, function(a, b)
            if a.score ~= b.score then return a.score > b.score end
            if a.len ~= b.len then return a.len < b.len end
            return a.idx < b.idx
        end)

        out.total = #list
        for i = 1, math.min(#list, limit) do
            local r = list[i]
            out.results[i] = { n = r.e.n, d = r.e.d, f = r.e.f, k = r.e.k, tab = r.tab, score = r.score, partial = r.partial, entry = r.e }
        end
        if #list == 0 and nT > 0 then out.suggestion = suggest(registry, q.terms) end

        for i, r in ipairs(out.results) do out[i] = r end
        out.list, out.items = out.results, out.results
        return out
    end

    function PhSearch.safeRun(registry, raw, opts)
        local ok, res = pcall(PhSearch.run, registry, raw, opts)
        if ok and type(res) == "table" then return res end
        pcall(warn, "[Phantom] Smart Search error, using basic search: " .. tostring(res))
        local terms = {}
        for w in gmatch(lower(tostring(raw or "")), "[^%s/]+") do terms[#terms + 1] = w end
        local out = { results = {}, terms = terms, filters = {}, bad = {}, partial = false, total = 0, query = concat(terms, " "), empty = (#terms == 0) }
        if #terms > 0 then
            for _, e in ipairs(registry or {}) do
                if type(e) == "table" then
                    local hay = lower(tostring(e.n) .. " " .. tostring(e.d) .. " " .. tostring(e.k or ""))
                    local all = true
                    for _, t in ipairs(terms) do
                        if not find(hay, t, 1, true) then all = false; break end
                    end
                    if all then out.results[#out.results + 1] = { n = e.n, d = e.d, f = e.f, k = e.k, entry = e } end
                end
            end
        end
        out.total = #out.results
        for i, r in ipairs(out.results) do out[i] = r end
        out.list, out.items = out.results, out.results
        return out
    end

    local boundGetter
    function PhSearch.bind(getter) boundGetter = getter end
    function PhSearch.query(raw, opts)
        return PhSearch.safeRun(boundGetter and boundGetter() or {}, raw, opts)
    end
    setmetatable(PhSearch, { __call = function(_, a, b, c)
        if type(a) == "table" then return PhSearch.safeRun(a, b, c) end
        return PhSearch.query(a, b)
    end })

    function PhSearch.highlight(text, terms, openTag, closeTag)
        text = tostring(text or "")
        openTag = openTag or '<font color="#FFD166"><b>'
        closeTag = closeTag or "</b></font>"
        local low, mark = lower(text), {}
        for _, t in ipairs(terms or {}) do
            if #t > 0 then
                local s = 1
                while true do
                    local a, b = find(low, t, s, true)
                    if not a then break end
                    for i = a, b do mark[i] = true end
                    s = b + 1
                end
            end
        end
        local function esc(s)
            s = gsub(s, "&", "&amp;"); s = gsub(s, "<", "&lt;"); s = gsub(s, ">", "&gt;")
            return s
        end
        local parts, i, n = {}, 1, #text
        while i <= n do
            local j = i
            local m = mark[i] == true
            while j + 1 <= n and (mark[j + 1] == true) == m do j = j + 1 end
            local seg = esc(sub(text, i, j))
            parts[#parts + 1] = m and (openTag .. seg .. closeTag) or seg
            i = j + 1
        end
        return concat(parts)
    end
end
return PhSearch
end)()
