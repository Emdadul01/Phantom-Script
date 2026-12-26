--PHANTOM_MODULE commands 9.2
PhSkin.Cmd = (function()
    local M = {}
    local lower, upper, find, sub, gsub, gmatch, match = string.lower, string.upper, string.find, string.sub, string.gsub, string.gmatch, string.match
    local concat, sort = table.concat, table.sort
    local floor, max, min = math.floor, math.max, math.min
    local Search = PhSkin.Search
    local norm = Search.normalize

    local controls, boxes = {}, {}
    local cmds, byName, byTitle, entries = {}, {}, {}, {}
    local ctxRef = {}
    local panel, cmdBtn, inputBox, listFrame, statusBtn, moreBtn, chipFrame
    local rows, shown, chipKey, suggestText, refreshToken = {}, 12, nil, nil, 0
    local hudActive = false
    local guideFrame, guideBtn, guideOpen, guideData, guideBuilt, guideLoading = nil, nil, false, nil, false, false
    local execDepth = 0
    local WAITERS = { wait = true, delay = true, sleep = true, pause = true }
    local PAGE = 12

    local function notify(msg, good)
        pcall(function() SendNotification(msg, good == true and Theme.Green or (good == false and Theme.Red or Theme.Accent)) end)
    end

    local function trim(s) s = gsub(tostring(s or ""), "^%s+", ""); s = gsub(s, "%s+$", ""); return s end
    local function split(s)
        local t = {}
        for w in gmatch(tostring(s or ""), "%S+") do t[#t + 1] = w end
        return t
    end

    function M.Reset()
        controls, boxes, cmds, byName, byTitle, entries = {}, {}, {}, {}, {}, {}
        rows, shown, chipKey, suggestText = {}, 12, nil, nil
    end

    function M.track(kind, parent, text, desc, callback, a, b, c)
        local ok, ctl = pcall(function()
            local fn = type(callback) == "function" and callback or function() end
            local ctl = { kind = kind, parent = parent, text = tostring(text or ""), desc = tostring(desc or ""), raw = fn, fired = 0 }
            if kind == "T" then
                ctl.cb = function(s) ctl.state = s and true or false; ctl.fired = ctl.fired + 1; return fn(s) end
            elseif kind == "S" then
                ctl.min, ctl.max, ctl.def, ctl.value = a, b, c, c
                ctl.cb = function(v) ctl.value = v; ctl.fired = ctl.fired + 1; return fn(v) end
            else
                ctl.cb = callback
            end
            controls[#controls + 1] = ctl
            return ctl
        end)
        return ok and ctl or nil
    end

    function M.snapshot(parent)
        local set = {}
        pcall(function() for _, c in ipairs(parent:GetChildren()) do set[c] = true end end)
        return set
    end
    function M.attachRow(ctl, parent, before, handle)
        if not ctl then return end
        pcall(function()
            local rows = {}
            if typeof(handle) == "Instance" and handle:IsA("GuiObject") then rows[#rows + 1] = handle end
            if #rows == 0 then
                for _, c in ipairs(parent:GetChildren()) do
                    if not before[c] and c:IsA("GuiObject") then rows[#rows + 1] = c end
                end
            end
            ctl.rows = rows
        end)
    end

    function M.trackBox(parent, placeholder, desc, callback, obj)
        pcall(function() boxes[#boxes + 1] = { ph = norm(placeholder), parent = parent, cb = callback, obj = obj } end)
    end

    local SPEC = {

        ["enable fly"] = "fly|flight;comp=flight speed",
        ["flight speed"] = "flyspeed|fspeed",
        ["enable vehicle fly"] = "vfly|carfly;comp=vfly speed",
        ["vfly speed"] = "vflyspeed",
        ["speed boost"] = "speed|walkspeed|ws;comp=speed value",
        ["speed value"] = "speedvalue",
        ["swim speed"] = "swimspeed|swim",
        ["jump boost"] = "jump|jumppower|jp;comp=jump value",
        ["jump value"] = "jumpvalue",
        ["custom gravity"] = "gravity|grav;comp=gravity value",
        ["gravity value"] = "gravityvalue",
        ["fast ladder"] = "ladder|climb;comp=ladder speed",
        ["ladder speed"] = "ladderspeed",
        ["vehicle speed modifier"] = "vspeed|carspeed;comp=vehicle speed multiplier",
        ["vehicle speed multiplier"] = "vspeedmult|carspeedmult",
        ["noclip ghost mode"] = "noclip|nc|ghost",
        ["infinite jump"] = "infjump|ij|infinitejump",
        ["freeze position"] = "freeze|anchor",
        ["ragdoll mode"] = "ragdoll",
        ["walk on air skywalk"] = "skywalk|airwalk",
        ["auto sprint"] = "sprint|autosprint",
        ["record movement"] = "record|rec",
        ["replay recorded path"] = "replay",
        ["stop replay"] = "stopreplay",
        ["clear recording"] = "clearrec",
        ["dash power"] = "dashpower",
        ["dash forward press q"] = "dash",
        ["moon gravity"] = "moon|moongravity",
        ["reset gravity"] = "resetgravity|resetgrav",
        ["jump pad launch up"] = "jumppad|launch",
        ["teleport to spawn"] = "spawn|tpspawn",
        ["teleport to coordinates"] = "coords|tpc|tpxyz;box=x y z;fmt=coords;ex=100 10 200",
        ["copy current position"] = "copypos|mypos",
        ["show quick fly button"] = "flybutton",
        ["show quick vfly button"] = "vflybutton",
        ["show quick dash button"] = "dashbutton",
        ["show quick noclip"] = "noclipbutton",
        ["show quick sit button"] = "sitbutton",
        ["show quick freeze button"] = "freezebutton",

        ["auto heal"] = "heal|autoheal",
        ["god mode health lock"] = "god|godmode",
        ["kill all npcs"] = "killnpcs|npckill",
        ["fling"] = "fling;redir=fling selected player",
        ["silent fling"] = "silentfling|sfling",
        ["fling selected player"] = "flingplayer|flingp;target=combat",
        ["fling all players"] = "flingall",
        ["fling v2 selected player"] = "fling2|flingv2;target=combat",
        ["fling v2 all players"] = "flingall2|flingv2all",
        ["loop kill v2"] = "loopkill2|lk2;target=combat",
        ["loop kill"] = "loopkill|lk;target=combat",
        ["kill aura"] = "killaura|ka;comp=kill aura range",
        ["kill aura range"] = "karange|aurarange",
        ["auto clicker"] = "autoclick|clicker|ac",
        ["reach extender"] = "reach",
        ["enable hitbox expander"] = "hitbox|hbe;comp=hitbox size",
        ["hitbox size"] = "hitboxsize",
        ["transparency div 10"] = "hitboxtrans",
        ["visualize hitboxes"] = "showhitbox|vishitbox",
        ["desync anti aim"] = "desync|antiaim",
        ["aimlock"] = "aimlock|aimbot|lock;target=combat",
        ["teleport behind player"] = "behind|tpbehind;target=combat",
        ["freeze all players client"] = "freezeall",

        ["auto leave low hp"] = "autoleave;comp=auto leave hp",
        ["auto leave hp"] = "autoleavehp",
        ["anti fling"] = "antifling",
        ["anti cframe teleport"] = "antitp|anticframe",
        ["anti ragdoll"] = "antiragdoll",
        ["anti stun anti slow"] = "antistun|antislow",
        ["anti void"] = "antivoid",
        ["no sit"] = "nosit",
        ["instant interact"] = "instantinteract|ii|instantprompt",
        ["get btools local"] = "btools",
        ["click delete tool"] = "deletetool|clickdelete",
        ["tp tool"] = "tptool",
        ["item magnet"] = "magnet;comp=magnet range",
        ["magnet range"] = "magnetrange",
        ["auto collect parts"] = "autocollect",

        ["save current position"] = "savepos|save|mark|bookmark;box=position name;ex=home",
        ["teleport to position"] = "tppos|gotopos|gopos;pos=1;ex=home",
        ["tween to position"] = "tweenpos|tweengo;pos=1;ex=home",
        ["walk to position"] = "walkpos|walkgo;pos=1;ex=home",
        ["delete position"] = "delpos|deletepos|unmark;pos=1;ex=home",

        ["enable master esp"] = "esp",
        ["show boxes"] = "boxes|espboxes",
        ["see through walls"] = "wallhack|wh|walls",
        ["show skeleton"] = "skeleton|bones",
        ["show health bar"] = "healthbar|hpbar",
        ["show names"] = "espnames|names",
        ["show distance"] = "distance|espdistance",
        ["show health text"] = "healthtext|hptext",
        ["show equipped tool"] = "esptool|equipped",
        ["enable highlights"] = "highlights|chams",
        ["team check"] = "teamcheck",
        ["item tool esp"] = "itemesp|toolesp",
        ["esp color r"] = "espr", ["esp color g"] = "espg", ["esp color b"] = "espb",

        ["flashlight mode"] = "flashlight",
        ["disco mode"] = "disco",
        ["hide accessories"] = "hideacc|hideaccessories",
        ["x ray vision"] = "xray",
        ["day night loop"] = "daynight",
        ["no fog"] = "nofog",
        ["fullbright light"] = "fullbright|fb",
        ["invisible mode fe"] = "invisible|invis",
        ["field of view fov"] = "fov",
        ["enable custom zoom"] = "customzoom;comp=zoom distance value",
        ["zoom distance value"] = "zoom",
        ["unlimited zoom"] = "unlimitedzoom",
        ["camera noclip"] = "camnoclip",
        ["show invisible walls"] = "invwalls",
        ["rainbow character"] = "rainbow",
        ["headless local"] = "headless",
        ["time of day"] = "time|tod",
        ["ambient darkness"] = "darkness|ambient",
        ["apply shader"] = "applyshader",
        ["reset shader"] = "resetshader",
        ["damage indicator"] = "damageind",
        ["remove screen effects"] = "cleareffects|noeffects",
        ["show ping overlay"] = "ping|pingoverlay",
        ["fps watermark"] = "fpscounter|fpsmark",
        ["custom crosshair"] = "crosshair",
        ["player trail"] = "trail",
        ["character glow"] = "glow",
        ["body color r"] = "bodyr", ["body color g"] = "bodyg", ["body color b"] = "bodyb",
        ["apply body color"] = "applycolor|bodycolor",
        ["reset body color"] = "resetcolor",
        ["name spoof local"] = "namespoof|spoofname;box=display name;ex=Roblox",
        ["camera shake"] = "camshake",
        ["first person lock"] = "firstperson|fp",
        ["spin camera"] = "spincam",
        ["minimap radar"] = "radar|minimap",
        ["player list overlay"] = "playerlist",
        ["play animation local"] = "anim|playanim;box=animation id;ex=616010382",
        ["stop all animations"] = "stopanim|stopanims",

        ["copy outfit visual"] = "copyoutfit;target=player",
        ["reset outfit"] = "resetoutfit",
        ["chat mimic"] = "mimic;target=player",
        ["teleport to player"] = "tp|goto|to;target=player;coords=teleport to coordinates",
        ["bring player client"] = "bring;target=player",
        ["spectate player"] = "spectate|spec;target=player",
        ["follow player"] = "follow;target=player",
        ["orbit player"] = "orbit;target=player",
        ["view profile copy url"] = "profile;target=player",
        ["get player info"] = "playerinfo|pinfo;target=player",
        ["send fake system message"] = "fakesys|fakemsg;box=message to spoof;ex=Server restarting",
        ["chat spam"] = "spam|chatspam;box=message to spam;ex=hello",
        ["chat logger"] = "chatlog|chatlogger",

        ["enable my premium tag"] = "mytag|tag",
        ["show others tags"] = "showtags|othertags",
        ["enable global chat"] = "globalchat|gchat",

        ["afk screen mode"] = "afk",
        ["auto reconnect"] = "autoreconnect",
        ["anti kick 20m"] = "antikick",
        ["spin bot anti kick"] = "spinbot",
        ["auto jump"] = "autojump",
        ["bunny hop"] = "bhop|bunnyhop",
        ["auto walk afk"] = "autowalk",
        ["auto rejoin on death"] = "autorejoin",
        ["wander bot afk"] = "wander",
        ["anti afk virtual input"] = "antiafk",

        ["rejoin server"] = "rejoin|rj",
        ["server hop low pop"] = "hop|hoplow|serverhop",
        ["server hop low ping"] = "hopping|hopping2|hoplowping",
        ["server hop high pop"] = "hophigh",
        ["server hop random"] = "hoprandom",
        ["server hop oldest"] = "hopold|hopoldest",
        ["copy game link"] = "gamelink",
        ["copy job id"] = "jobid",
        ["join by job id"] = "join|joinjob;box=enter job id;ex=<job id>",

        ["report last crash to discord"] = "reportcrash",
        ["clear crash log"] = "clearcrash",
        ["send feedback"] = "feedback|suggest;box=write idea;ex=add more themes",
        ["custom notification"] = "notify|toast;box=notification text;ex=Hello",
        ["lock gui drag"] = "lockgui",
        ["reload script"] = "reload",
        ["unload script"] = "unload",
        ["reset config"] = "resetconfig",
        ["change keybind"] = "keybind|keybinds",
        ["rainbow ui accent"] = "rainbowui",
        ["copy discord link"] = "discord",

        ["sound volume control"] = "volume|vol",
        ["fps cap"] = "fps|fpscap",
        ["potato mode no textures"] = "potato",
        ["disable npc animations"] = "noanim|npcanim",
        ["disable shadows"] = "noshadows",
        ["disable vfx no particles"] = "novfx|noparticles",
        ["disable all castshadows"] = "nocastshadows",
        ["remove sky effects"] = "nosky",
        ["potato water terrain"] = "potatowater",
        ["disable 3d render afk mode"] = "norender|no3d",
        ["mute all sounds"] = "mute",
        ["blockmesh world ultra fps"] = "blockmesh",
        ["delete far away parts"] = "delfar|deletefar",
        ["lod mode simplify far parts"] = "lod",
        ["no gameplay pause"] = "nopause",
        ["force graphics level 1"] = "lowgfx|gfx1",
        ["clear ground items"] = "clearitems",
        ["remove npc accessories"] = "npcacc",
        ["simplify player models"] = "simplify",
        ["remove all decals"] = "nodecals",

        ["hud layout editor"] = "hud|hudedit|layout",
        ["open command bar"] = "cmds|commands|help",
        ["show command button"] = "showcmdbutton|cmdbutton",
        ["chat commands"] = "chatcmd|chatcmds",
        ["show tutorial"] = "tutorial|tour|intro",
    }
    M.SPEC = SPEC
    Search.Keywords["alias"] = "shortcut macro custom own command combo create"
    Search.Keywords["unalias"] = "delete remove alias shortcut"
    Search.Keywords["aliases"] = "list shortcuts custom commands"
    Search.Keywords["hudbtn"] = "button shortcut hud custom floating macro on screen add create"
    Search.Keywords["hudbtns"] = "list buttons hud custom"
    Search.Keywords["stopchain"] = "cancel stop abort wait delay chain timer"
    Search.Keywords["wait"] = "delay sleep pause chain timer seconds"
    Search.Keywords["alloff"] = "panic stop everything disable all reset kill switch turn off"
    Search.Keywords["undo"] = "restore bring back alloff panic revert re-enable undo turn on again"
    Search.Keywords["positions"] = "saved places bookmarks marks waypoints list tppos savepos"
    Search.Keywords["show tutorial"] = "tutorial tour intro guide help first run learn walkthrough"
    Search.Keywords["active"] = "status running list which enabled on"
    Search.Keywords["again"] = "repeat last redo previous"
    Search.Keywords["preset"] = "profile save load loadout config setup"
    Search.Keywords["open command bar"] = "commands command console cmd terminal help list"
    Search.Keywords["chat commands"] = "chat message type slash say text command roblox chat"
    Search.Keywords["hotkey"] = "key keyboard pc shortcut open bind semicolon f2"
    Search.Keywords["hud layout editor"] = "hud move buttons drag resize opacity fade layout edit position"
    Search.Keywords["show command button"] = "cmd round button hide show enable floating"

    local SKIP = { ["select player"] = true, ["select position"] = true, ["browse servers"] = true, ["refresh server list"] = true }
    local SKIP_PREFIX = { "shader", "tag anim", "tag style", "ui style", "theme" }

    local ON = { on = true, ["true"] = true, ["1"] = true, enable = true, yes = true, y = true }
    local OFF = { off = true, ["false"] = true, ["0"] = true, disable = true, no = true, n = true }

    local function parseSpec(s)
        local names, opt = {}, {}
        local head, rest = match(s, "^([^;]*);?(.*)$")
        for n in gmatch(head or "", "[^|]+") do
            n = gsub(n, "%s+", "")
            if n ~= "" then names[#names + 1] = n end
        end
        for kv in gmatch(rest or "", "[^;]+") do
            local k, v = match(kv, "^%s*([%w_]+)%s*=%s*(.-)%s*$")
            if k then opt[k] = v end
        end
        return names, opt
    end

    local function kbObject(ctl)
        local h = ctl.handle
        if type(h) == "table" and (h.GetState or h.SetState) then return h end
        local reg = _KeybindRegistry
        local o = reg and reg[ctl.text]
        if type(o) == "table" then return o end
        return nil
    end

    local function getState(ctl)
        local o = kbObject(ctl)
        if o and o.GetState then
            local ok, s = pcall(o.GetState, o)
            if ok and s ~= nil then return s and true or false end
        end
        return ctl.state == true
    end

    local function setState(ctl, want)
        local o = kbObject(ctl)
        local before = ctl.fired
        if o then
            if o.SetState then pcall(o.SetState, o, want)
            elseif o.Toggle and getState(ctl) ~= want then pcall(o.Toggle, o) end
        end
        if ctl.fired == before then
            local ok, err = pcall(ctl.raw, want)
            if not ok then pcall(warn, "[Phantom] command error: " .. tostring(err)) end
            ctl.state = want
        end
    end

    local function parseValue(tok, ctl)
        local t = lower(tostring(tok))
        local cur = tonumber(ctl.value) or ctl.def or ctl.min or 0
        local lo, hi = ctl.min or 0, ctl.max or 100
        if t == "max" then return hi end
        if t == "min" then return lo end
        if t == "default" or t == "def" or t == "reset" then return ctl.def or lo end
        if t == "half" or t == "mid" then return (lo + hi) / 2 end
        local pct = match(t, "^(%d+%.?%d*)%%$")
        if pct then return lo + (hi - lo) * tonumber(pct) / 100 end
        local mul = match(t, "^[x%*](%d+%.?%d*)$")
        if mul then return cur * tonumber(mul) end
        local add = match(t, "^%+(%d+%.?%d*)$")
        if add then return cur + tonumber(add) end
        local dec = match(t, "^%-(%d+%.?%d*)$")
        if dec and lo >= 0 then return cur - tonumber(dec) end
        return tonumber(t)
    end

    local function numberOf(text) return tonumber(match(tostring(text), "^%s*(%-?%d+%.?%d*)")) end
    local function fmtLike(v, shown)
        local dec = match(shown or "", "^%s*%-?%d+%.(%d+)")
        if dec then return string.format("%." .. #dec .. "f", v) end
        if v == floor(v) then return tostring(floor(v)) end
        return string.format("%.1f", v)
    end

    local function syncSliderUI(ctl, old, n)
        local lo, hi = ctl.min, ctl.max
        if not (ctl.rows and lo and hi) or hi == lo then return end
        local fOld = max(0, min(1, (old - lo) / (hi - lo)))
        local fNew = max(0, min(1, (n - lo) / (hi - lo)))
        local all = {}
        for _, r in ipairs(ctl.rows) do
            all[#all + 1] = r
            for _, d in ipairs(r:GetDescendants()) do all[#all + 1] = d end
        end

        local tol = max(0.051, (hi - lo) * 0.001)
        local hits = {}
        for _, d in ipairs(all) do
            if d:IsA("TextLabel") or d:IsA("TextBox") then
                local t = d.Text
                if #t <= 12 and match(t, "^%s*%-?%d+%.?%d*%s*[%a%%]*%s*$") then
                    local v = numberOf(t)
                    if v and math.abs(v - old) <= tol then hits[#hits + 1] = d end
                end
            end
        end
        if #hits > 1 then
            local named = {}
            for _, d in ipairs(hits) do if find(lower(d.Name), "val", 1, true) then named[#named + 1] = d end end
            if #named > 0 then hits = named end
        end
        if hits[1] then
            hits[1].Text = gsub(hits[1].Text, "^(%s*)(%-?%d+%.?%d*)", function(sp, num) return sp .. fmtLike(n, num) end)
        end

        local fills, knobs = {}, {}
        for _, d in ipairs(all) do
            if d:IsA("GuiObject") and not (d:IsA("TextLabel") or d:IsA("TextBox") or d:IsA("TextButton")) or (d:IsA("TextButton") and d.Text == "") then
                local nm = lower(d.Name)
                if find(nm, "fill", 1, true) or find(nm, "progress", 1, true) then fills[#fills + 1] = d
                elseif find(nm, "knob", 1, true) or find(nm, "handle", 1, true) or find(nm, "thumb", 1, true) or find(nm, "dot", 1, true) or find(nm, "circle", 1, true) then knobs[#knobs + 1] = d end
            end
        end
        if #fills == 0 and #knobs == 0 and fOld > 0.02 and fOld < 0.98 then
            for _, d in ipairs(all) do
                if d:IsA("GuiObject") and not d:IsA("TextLabel") and not d:IsA("TextBox") and d.Parent then
                    if math.abs(d.Size.X.Scale - fOld) < 0.015 and d.Size.X.Scale > 0 then fills[#fills + 1] = d
                    elseif d.AnchorPoint.X > 0 and math.abs(d.Position.X.Scale - fOld) < 0.015 then knobs[#knobs + 1] = d end
                end
            end
        end
        for _, d in ipairs(fills) do d.Size = UDim2.new(fNew, d.Size.X.Offset, d.Size.Y.Scale, d.Size.Y.Offset) end
        for _, d in ipairs(knobs) do d.Position = UDim2.new(fNew, d.Position.X.Offset, d.Position.Y.Scale, d.Position.Y.Offset) end
    end
    M.syncSliderUI = syncSliderUI

    local function setSlider(ctl, n)
        local lo, hi = ctl.min, ctl.max
        if lo and hi then n = max(lo, min(hi, n)) end
        if lo and hi and floor(lo) == lo and floor(hi) == hi and ctl.def and floor(ctl.def) == ctl.def then
            n = floor(n + 0.5)
        else
            n = floor(n * 100 + 0.5) / 100
        end
        local old = tonumber(ctl.value) or ctl.def or lo or n
        local before = ctl.fired
        local h = ctl.handle
        if type(h) == "table" then
            for _, m in ipairs({ "SetValue", "Set", "SetSlider", "UpdateValue" }) do
                if type(h[m]) == "function" then pcall(h[m], h, n); break end
            end
        end
        if ctl.fired == before then
            local ok, err = pcall(ctl.cb, n)
            if not ok then pcall(warn, "[Phantom] command error: " .. tostring(err)) end
        end
        pcall(syncSliderUI, ctl, old, n)
        ctl.value = n
        return n
    end

    local function findBox(cmd)
        local key = cmd.opt.box
        if not key then return nil end
        key = norm(key)
        for _, b in ipairs(boxes) do
            if find(b.ph, key, 1, true) and b.parent == cmd.ctl.parent then return b end
        end
        for _, b in ipairs(boxes) do
            if find(b.ph, key, 1, true) then return b end
        end
    end

    local function findPlayer(q)
        local Plrs = game:GetService("Players")
        local me = Player
        q = lower(q)
        local others = {}
        for _, p in ipairs(Plrs:GetPlayers()) do if p ~= me then others[#others + 1] = p end end
        if q == "me" or q == "self" then return me end
        if q == "random" then return #others > 0 and others[math.random(#others)] or nil end
        if q == "nearest" or q == "near" or q == "closest" then
            local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
            local best, bd
            for _, p in ipairs(others) do
                local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if root and r then
                    local d = (r.Position - root.Position).Magnitude
                    if not bd or d < bd then best, bd = p, d end
                end
            end
            return best
        end
        local pre, part
        for _, p in ipairs(others) do
            local n, d = lower(p.Name), lower(p.DisplayName)
            if n == q or d == q then return p end
            if not pre and (sub(n, 1, #q) == q or sub(d, 1, #q) == q) then pre = p end
            if not part and (find(n, q, 1, true) or find(d, q, 1, true)) then part = p end
        end
        return pre or part
    end

    local function lookup(tokens)
        for i = min(#tokens, 4), 1, -1 do
            local key = ""
            for j = 1, i do key = key .. gsub(norm(tokens[j]), " ", "") end
            local c = byName[key]
            if c then return c, i + 1, false end
            if sub(key, 1, 2) == "un" then
                local c2 = byName[sub(key, 3)]
                if c2 and c2.kind == "T" then return c2, i + 1, true end
            end
        end
    end
    M.lookup = lookup

    local function usage(cmd)
        if cmd.kind == "X" then return cmd.usageText or (";" .. cmd.name) end
        local o, s = cmd.opt, ";" .. cmd.name
        if cmd.kind == "T" then
            if o.target then s = s .. " <player>" end
            s = s .. " [on|off]"
            if o.comp and byTitle[o.comp] then
                local c = byTitle[o.comp].ctl
                s = s .. " [" .. tostring(c.min) .. "-" .. tostring(c.max) .. "]"
            end
            if o.box then s = s .. " [text]" end
        elseif cmd.kind == "S" then
            s = s .. " <" .. tostring(cmd.ctl.min) .. "-" .. tostring(cmd.ctl.max) .. ">"
        elseif cmd.kind == "B" then
            if o.target then s = s .. " <player>" end
            if o.box then s = s .. " <text>" end
            if o.pos then s = s .. " [name]" end
        end
        return s
    end
    M.usage = usage

    local function example(cmd)
        if cmd.kind == "X" then return cmd.ex or (";" .. cmd.name) end
        local o, n = cmd.opt, cmd.name
        if cmd.kind == "T" then
            if o.comp and byTitle[o.comp] then return ";" .. n .. " " .. tostring(floor((byTitle[o.comp].ctl.def or 0))) .. "   |   ;" .. n .. " +10" end
            if o.target then return ";" .. n .. " john" end
            if o.box then return ";" .. n .. " " .. (o.ex or "hello") end
            return ";" .. n .. "   |   ;un" .. n
        elseif cmd.kind == "S" then
            return ";" .. n .. " " .. tostring(floor(cmd.ctl.def or cmd.ctl.min or 0)) .. "   |   ;" .. n .. " x2   |   ;" .. n .. " max"
        elseif cmd.kind == "B" then
            if o.target then return ";" .. n .. " john" end
            if o.box then return ";" .. n .. " " .. (o.ex or "text") end
            if o.pos then return ";" .. n .. " " .. (o.ex or "home") end
        end
        return ";" .. n
    end
    M.example = example

    local function addCmd(c)
        local used
        for _, nm in ipairs(c.names) do
            if not byName[nm] then
                byName[nm] = c
                used = used or nm
            end
        end
        if not used then return false end
        c.name = used
        cmds[#cmds + 1] = c
        return true
    end

    local allSorted = {}
    local history = {}

    local KEEP = { ["lock gui drag"] = true, ["rainbow ui accent"] = true, ["enable my premium tag"] = true, ["show others tags"] = true, ["enable global chat"] = true, ["chat logger"] = true, ["show command button"] = true }
    local function isManaged(c)
        if c.kind ~= "T" or c.fn then return false end
        if c.tab == ctxRef.SettingsFrame or KEEP[c.key] or sub(c.key, 1, 10) == "show quick" then return false end
        return true
    end
    local function activeList()
        local t = {}
        for _, c in ipairs(cmds) do
            if isManaged(c) and getState(c.ctl) then t[#t + 1] = c end
        end
        return t
    end

    local function addSpecial(names, desc, usageText, ex, fn, noArgs, raw)
        local c = { kind = "X", names = names, title = names[1], desc = desc, opt = {}, tab = ctxRef.SettingsFrame, fn = fn, usageText = usageText, ex = ex, noArgs = noArgs, raw = raw, key = names[1] }
        if addCmd(c) then
            c.entry = { n = c.title, d = desc, f = c.tab, k = concat(names, " "), cmd = c }
            entries[#entries + 1] = c.entry
        end
    end

    local function aliasTable()
        if type(Settings.CmdAliases) ~= "table" then Settings.CmdAliases = {} end
        return Settings.CmdAliases
    end

    local function expandAlias(line, args)
        local used = false
        local out = gsub(line, "%$(%d)", function(d) used = true; return args[tonumber(d)] or "" end)
        out = gsub(out, "%$%*", function() used = true; return concat(args, " ") end)
        if not used and #args > 0 then out = out .. " " .. concat(args, " ") end
        return out
    end

    local function addAliasCmd(name, line)
        local c = { kind = "X", names = { name }, title = name, desc = "Alias → " .. line, opt = {}, tab = ctxRef.SettingsFrame, alias = true, key = name, noArgs = true, usageText = ";" .. name .. " [args]", ex = ";" .. name }
        c.fn = function(args)
            if execDepth >= 6 then return false, "Alias loop detected" end
            execDepth = execDepth + 1
            local ok, a, b = pcall(M.exec, expandAlias(line, args))
            execDepth = execDepth - 1
            if not ok then return false, "Error: " .. tostring(a) end
            return a, b
        end
        if addCmd(c) then
            c.entry = { n = c.title, d = c.desc, f = c.tab, k = "alias custom shortcut " .. name, cmd = c }
            entries[#entries + 1] = c.entry
        end
    end

    local function rebuildAll()
        M.build()
        if M.afterRebuild then pcall(M.afterRebuild) end
    end

    local function removeAlias(name)
        name = lower(tostring(name or ""))
        local t = aliasTable()
        if not t[name] then return false, "No alias named '" .. name .. "'" end
        t[name] = nil
        saveSettings()
        rebuildAll()
        notify("alias '" .. name .. "' removed", true)
        return true, "alias '" .. name .. "' removed"
    end

    local function listAliases()
        local names = {}
        for k in pairs(aliasTable()) do names[#names + 1] = k end
        sort(names)
        local msg = (#names == 0) and "No aliases yet.  Try:  alias gm = god + noclip" or ("Aliases:  " .. concat(names, ", "))
        notify(msg, nil)
        return true, msg
    end

    local function presetTable()
        if type(Settings.CmdPresets) ~= "table" then Settings.CmdPresets = {} end
        return Settings.CmdPresets
    end

    local function addSpecials()
        addSpecial({ "alloff", "panic", "stopall", "offall" }, "Turn OFF every active feature at once. Type  undo  to bring them all back", ";alloff", ";alloff", function()
            local snap = { t = os.time(), on = {}, vals = {} }
            local list = activeList()
            for _, c in ipairs(list) do
                snap.on[#snap.on + 1] = c.key
                local comp = c.opt and c.opt.comp and byTitle[c.opt.comp]
                if comp and comp.ctl.value ~= nil then snap.vals[c.key] = comp.ctl.value end
            end
            for _, c in ipairs(list) do setState(c.ctl, false) end
            local n = #snap.on
            if n > 0 then
                Settings.CmdLastAlloff = snap
                saveSettings()
            end
            local msg = n .. " feature" .. (n == 1 and "" or "s") .. " turned off" .. (n > 0 and "  (type  undo  to bring them back)" or "")
            notify(n > 0 and (n .. " feature" .. (n == 1 and "" or "s") .. " off  -  type undo to restore") or msg, n > 0 and true or nil)
            return true, msg
        end, true)

        addSpecial({ "undo", "unpanic", "restoreall", "undooff" }, "Bring back everything the last  alloff  turned off (with its slider values)", ";undo", ";undo", function()
            local snap = Settings.CmdLastAlloff
            if type(snap) ~= "table" or type(snap.on) ~= "table" or #snap.on == 0 then
                return false, "Nothing to undo  (use it after  alloff)"
            end
            local restored, already, missing, names = 0, 0, 0, {}
            for _, key in ipairs(snap.on) do
                local c = byTitle[key]
                if c and c.kind == "T" then
                    local v = snap.vals and snap.vals[key]
                    local comp = c.opt and c.opt.comp and byTitle[c.opt.comp]
                    if v ~= nil and comp then pcall(setSlider, comp.ctl, v) end
                    if getState(c.ctl) then
                        already = already + 1
                    else
                        setState(c.ctl, true)
                        restored = restored + 1
                        names[#names + 1] = c.name
                    end
                else
                    missing = missing + 1
                end
            end
            Settings.CmdLastAlloff = nil
            saveSettings()
            local msg = "Restored " .. restored .. " feature" .. (restored == 1 and "" or "s")
            if restored > 0 then msg = msg .. ":  " .. concat(names, ", ") end
            if already > 0 then msg = msg .. "   (" .. already .. " already ON)" end
            if missing > 0 then msg = msg .. "   (" .. missing .. " no longer available)" end
            notify("Restored " .. restored .. " feature" .. (restored == 1 and "" or "s"), restored > 0 and true or nil)
            return true, msg
        end, true)

        addSpecial({ "positions", "marks", "bookmarks" }, "List your saved positions in this game", ";positions", ";positions", function()
            local P = PhSkin.Positions
            local names = P and P.names("") or {}
            local msg = (#names == 0) and "No saved positions here.  Try:  savepos home"
                or ("Saved here (" .. #names .. "):  " .. concat(names, ", ") .. "   -   tppos <name> to go")
            notify(msg, nil)
            return true, msg
        end, true)

        addSpecial({ "active", "status", "ons", "running" }, "List every feature that is ON right now", ";active", ";active", function()
            local t, names = activeList(), {}
            for i, c in ipairs(t) do names[i] = c.name end
            local msg = (#t == 0) and "Nothing is ON" or ("ON (" .. #t .. "):  " .. concat(names, ", "))
            notify(msg, nil)
            return true, msg
        end, true)

        addSpecial({ "again", "redo" }, "Repeat your last command (you can also type !!)", ";again", ";!!", function()
            local last = history[#history]
            if not last then return false, "Nothing to repeat yet" end
            if execDepth >= 3 then return false, "Cannot repeat a repeat" end
            execDepth = execDepth + 1
            local ok, a, b = pcall(M.exec, last)
            execDepth = execDepth - 1
            if not ok then return false, "Error: " .. tostring(a) end
            return a, b
        end, true)

        addSpecial({ "preset", "presets", "profile" }, "Save / load your whole setup: every ON feature + changed slider values", ";preset <save|load|delete|list> [name]", ";preset save pvp", function(args)
            local act = lower(args[1] or "list")
            local name = args[2] and lower(args[2])
            local P = presetTable()
            if act == "save" and name then
                local p = { on = {}, vals = {} }
                for _, c in ipairs(activeList()) do p.on[#p.on + 1] = c.key end
                for _, c in ipairs(cmds) do
                    if c.kind == "S" and c.ctl.value ~= nil and c.ctl.def ~= nil and c.ctl.value ~= c.ctl.def then p.vals[c.key] = c.ctl.value end
                end
                P[name] = p
                saveSettings()
                local msg = "preset '" .. name .. "' saved (" .. #p.on .. " on)"
                notify(msg, true)
                return true, msg
            elseif act == "load" and name then
                local p = P[name]
                if not p then
                    notify("No preset named '" .. name .. "'", false)
                    return false, "No preset named '" .. name .. "'"
                end
                for _, c in ipairs(cmds) do
                    if c.kind == "S" and c.tab ~= ctxRef.SettingsFrame and not (p.vals or {})[c.key]
                        and c.ctl.def ~= nil and c.ctl.value ~= nil and c.ctl.value ~= c.ctl.def then
                        setSlider(c.ctl, c.ctl.def)
                    end
                end
                for key, v in pairs(p.vals or {}) do
                    local c = byTitle[key]
                    if c and c.kind == "S" then setSlider(c.ctl, v) end
                end
                local want, on = {}, 0
                for _, k in ipairs(p.on or {}) do want[k] = true end
                for _, c in ipairs(cmds) do
                    if isManaged(c) then
                        local should = want[c.key] == true
                        if should then on = on + 1 end
                        if getState(c.ctl) ~= should then setState(c.ctl, should) end
                    end
                end
                local msg = "preset '" .. name .. "' loaded (" .. on .. " on)"
                notify(msg, true)
                return true, msg
            elseif (act == "delete" or act == "del" or act == "remove") and name then
                if P[name] then P[name] = nil; saveSettings(); notify("preset '" .. name .. "' deleted", true); return true, "preset deleted" end
                return false, "No preset named '" .. name .. "'"
            end
            local names = {}
            for k in pairs(P) do names[#names + 1] = k end
            sort(names)
            local msg = (#names == 0) and "No presets yet.  Try:  preset save pvp" or ("Presets:  " .. concat(names, ", "))
            notify(msg, nil)
            return true, msg
        end)

        addSpecial({ "stopchain", "cancel", "stopwait" }, "Cancel every running delay chain (the ones with wait)", ";stopchain", ";stopchain", function()
            M.stopChains()
            notify("Chains cancelled", true)
            return true, "Chains cancelled"
        end, true)

        addSpecial({ "wait", "delay", "sleep" }, "Pause inside a chain, then continue:  fly 80 + wait 5 + fly off", ";wait <seconds>", ";fly 80 + wait 5 + fly off", function()
            return false, "Use wait inside a chain, e.g.  fly 80 + wait 5 + fly off"
        end)

        addSpecial({ "alias" }, "Make your own command:  alias gm = god + noclip   (use $1 for arguments)", ";alias <name> = <commands>", ";alias gm = god + noclip", function(args)
            local text = trim(concat(args, " "))
            local act = lower(args[1] or "")
            if (act == "remove" or act == "delete" or act == "del") and args[2] then return removeAlias(args[2]) end
            if text == "" or act == "list" then return listAliases() end
            local name, line = match(text, "^(%S-)%s*=%s*(.+)$")
            if not name or name == "" then return false, "Usage:  alias <name> = <commands>    e.g.  alias gm = god + noclip" end
            name = lower(name)
            if not match(name, "^[%a_][%w_]*$") or #name > 20 then return false, "Alias names: 1-20 letters or numbers" end
            if WAITERS[name] then return false, "'" .. name .. "' is reserved" end
            local existing = byName[name]
            if existing and not existing.alias then return false, "'" .. name .. "' is already a built-in command" end
            local t = aliasTable()
            local count = 0
            for _ in pairs(t) do count = count + 1 end
            if not t[name] and count >= 30 then return false, "Alias limit reached (30)" end
            line = trim(gsub(line, "^[/;]", ""))
            local ok, err = M.validate(line)
            if not ok then notify(err, false); return false, err end
            t[name] = line
            saveSettings()
            rebuildAll()
            local msg = "alias '" .. name .. "' = " .. line
            notify(msg, true)
            return true, msg
        end, false, true)

        addSpecial({ "unalias" }, "Delete one of your aliases", ";unalias <name>", ";unalias gm", function(args)
            if not args[1] then return false, "Usage:  unalias <name>" end
            return removeAlias(args[1])
        end)

        addSpecial({ "aliases" }, "List your aliases", ";aliases", ";aliases", function() return listAliases() end, true)

        addSpecial({ "hudbtn", "hudbutton", "addbutton" }, "Put a command (or a whole chain) on a round on-screen button", ";hudbtn [label =] <commands>", ";hudbtn Fly_20 = fly 20 + wait 120 + fly off", function(args)
            local text = trim(concat(args, " "))
            local act = lower(args[1] or "")
            if text == "" or act == "list" then return M.listHudButtons() end
            if act == "remove" or act == "delete" or act == "del" then return M.removeHudButton(args[2]) end
            if act == "clear" then return M.removeHudButton("all") end
            local label, line = match(text, "^(%S-)%s*=%s*(.+)$")
            if not label or label == "" then
                label, line = nil, text

                if #args >= 2 and not lookup(args) then
                    local rest = concat(args, " ", 2)
                    if M.validate(rest) then label, line = args[1], rest end
                end
            end
            return M.addHudButton(label, line)
        end, false, true)

        addSpecial({ "hudbtns", "hudbuttons" }, "List your custom HUD buttons", ";hudbtns", ";hudbtns", function() return M.listHudButtons() end, true)

        addSpecial({ "hotkey", "cmdkey" }, "PC: the key that opens the command bar (default ;).  hotkey off  turns it off", ";hotkey [key|off|reset]", ";hotkey F2", function(args)
            local a = args[1] and lower(args[1])
            if not a then
                local kc = M.hotkeyCode()
                local msg = "Command bar hotkey:  " .. (kc and kc.Name or "off") .. "   (change:  hotkey F2   |   hotkey off   |   hotkey reset)"
                notify(msg, nil)
                return true, msg
            end
            if a == "reset" or a == "default" then
                Settings.CmdHotkey = nil
                saveSettings()
                notify("Hotkey reset to ;", true)
                return true, "Hotkey reset to ;  (Semicolon)"
            end
            if a == "off" or a == "none" or a == "disable" then
                Settings.CmdHotkey = "off"
                saveSettings()
                notify("Hotkey turned off", true)
                return true, "Hotkey turned off  (hotkey reset brings it back)"
            end
            local kc = M.parseKey(a)
            if not kc then return false, "Unknown key '" .. args[1] .. "'.  Try:  hotkey ;   hotkey F2   hotkey backquote" end
            if M.BLOCKED_KEYS[kc.Name] then return false, kc.Name .. " can't be used (the game needs it)" end
            Settings.CmdHotkey = kc.Name
            saveSettings()
            notify("Hotkey set to " .. kc.Name, true)
            return true, "Hotkey set to " .. kc.Name .. "  (press it to open the command bar)"
        end, true)
    end

    function M.build()
        cmds, byName, byTitle, entries = {}, {}, {}, {}
        local seen = {}
        for _, ctl in ipairs(controls) do
            local key = norm(ctl.text)
            local skip = (key == "") or SKIP[key]
            for _, p in ipairs(SKIP_PREFIX) do if sub(key, 1, #p) == p then skip = true end end
            local dup = key .. "|" .. tostring(ctl.parent)
            if not skip and not seen[dup] then
                seen[dup] = true
                local names, opt = {}, {}
                if SPEC[key] then names, opt = parseSpec(SPEC[key]) end
                local slug = gsub(key, " ", "")
                if slug ~= "" then names[#names + 1] = slug end
                local cmd = { ctl = ctl, kind = ctl.kind, key = key, names = names, title = ctl.text, desc = ctl.desc, opt = opt, tab = ctl.parent }
                if addCmd(cmd) then byTitle[key] = cmd end
            end
        end

        for _, c in ipairs(cmds) do
            local e = { n = c.title, d = c.desc, f = c.tab, k = concat(c.names, " "), cmd = c }
            c.entry = e
            entries[#entries + 1] = e
        end
        addSpecials()
        local aliasNames = {}
        for k, v in pairs(aliasTable()) do
            if type(k) == "string" and type(v) == "string" then aliasNames[#aliasNames + 1] = k end
        end
        sort(aliasNames)
        for _, k in ipairs(aliasNames) do addAliasCmd(k, aliasTable()[k]) end

        allSorted = {}
        for _, c in ipairs(cmds) do allSorted[#allSorted + 1] = c end
        sort(allSorted, function(a, b)
            local ta, tb = Search.tabOf({ f = a.tab }), Search.tabOf({ f = b.tab })
            local oa, ob = ta and ta.order or 99, tb and tb.order or 99
            if oa ~= ob then return oa < ob end
            return a.name < b.name
        end)
    end

    function M.getCommands() return cmds end
    function M.getEntries() return entries end

    local function setTarget(kind, p, key)
        if ctxRef.setTarget then pcall(ctxRef.setTarget, kind, p, key) end
    end
    local function getTarget(kind, key)
        if ctxRef.getTarget then
            local ok, p = pcall(ctxRef.getTarget, kind, key)
            if ok then return p end
        end
    end

    function M.run(cmd, args, forceOff)
        local o, ctl = cmd.opt, cmd.ctl
        args = args or {}

        if cmd.fn then return cmd.fn(args) end

        if o.redir and args[1] and not ON[lower(args[1])] and not OFF[lower(args[1])] and not forceOff then
            local t = byTitle[o.redir]
            if t then return M.run(t, args, false) end
        end
        local coordsCandidate = gsub(args[1] or "", ",", "")
        if o.coords and args[1] and tonumber(coordsCandidate) then
            local t = byTitle[o.coords]
            if t then return M.run(t, args, false) end
        end

        local rest = {}
        for i = 1, #args do rest[i] = args[i] end

        local want
        if forceOff then want = false end
        if want == nil and rest[1] and ON[lower(rest[1])] then want = true; table.remove(rest, 1)
        elseif want == nil and rest[1] and OFF[lower(rest[1])] then want = false; table.remove(rest, 1) end

        local playerName
        if o.target then
            local turningOn = (ctl.kind ~= "T") or want == true or (want == nil and not getState(ctl))
            if turningOn then
                if rest[1] then
                    local p = findPlayer(rest[1])
                    if not p then
                        notify("Player not found: " .. rest[1], false)
                        return false, "Player not found: " .. rest[1]
                    end
                    setTarget(o.target, p, ctl.text)
                    playerName = p.DisplayName
                    table.remove(rest, 1)
                elseif not getTarget(o.target, ctl.text) then
                    local u = usage(cmd)
                    notify("Add a player name:  " .. u, false)
                    return false, "Add a player name:  " .. u
                end
            end
        end

        if ctl.kind == "T" then

            if o.box and #rest > 0 then
                local b = findBox(cmd)
                local text = concat(rest, " ")
                if b then
                    pcall(function() b.obj.Text = text end)
                    if type(b.cb) == "function" then pcall(b.cb, text) end
                end
                rest = {}
            end
            local n
            if rest[1] and o.comp and byTitle[o.comp] then n = parseValue(rest[1], byTitle[o.comp].ctl)
            elseif rest[1] then n = tonumber(rest[1]) end
            if n and o.comp and byTitle[o.comp] then
                n = setSlider(byTitle[o.comp].ctl, n)
                if want == nil then want = true end
            elseif rest[1] and not n and not o.target then
                local u = usage(cmd)
                return false, "Unknown option '" .. rest[1] .. "'.  Usage: " .. u
            end
            if want == nil then want = not getState(ctl) end
            setState(ctl, want)
            local label = cmd.name .. (want and " ON" or " OFF")
            if n then label = label .. " (" .. tostring(n) .. ")" end
            if playerName then label = label .. " → " .. playerName end
            notify(label, want)
            return true, label

        elseif ctl.kind == "S" then
            local n = rest[1] and parseValue(rest[1], ctl)
            if not n then
                local u = usage(cmd)
                notify("Usage:  " .. u, false)
                return false, "Usage:  " .. u .. "   (now " .. tostring(ctl.value) .. ")"
            end
            n = setSlider(ctl, n)
            local label = cmd.name .. " = " .. tostring(n)
            notify(label, true)
            return true, label

        else
            local posName
            if o.pos and #rest > 0 then
                local P = PhSkin.Positions
                if not P then return false, "Saved positions are not ready yet" end
                local found, why = P.select(concat(rest, " "))
                if not found then
                    notify(why, false)
                    return false, why
                end
                posName = found.Name
            end
            if o.box then
                local b = findBox(cmd)
                local text = concat(rest, " ")
                if o.fmt == "coords" then text = gsub(gsub(text, "[%s,]+", ","), "^,", "") end
                if b then
                    if text ~= "" then
                        pcall(function() b.obj.Text = text end)
                        if type(b.cb) == "function" then pcall(b.cb, text) end
                    else
                        local cur = ""
                        pcall(function() cur = b.obj.Text end)
                        if cur == "" then
                            local u = usage(cmd)
                            notify("Usage:  " .. u, false)
                            return false, "Usage:  " .. u
                        end
                    end
                end
            end
            local ok, err = pcall(ctl.cb)
            if not ok then
                pcall(warn, "[Phantom] command error: " .. tostring(err))
                return false, "Error: " .. tostring(err):sub(1, 60)
            end
            local label = cmd.name .. (playerName and (" → " .. playerName) or "") .. (posName and (" → " .. posName) or "") .. " ✓"
            notify(label, true)
            return true, label
        end
    end

    local function execLine(line)
        line = trim(line)
        local p = sub(line, 1, 1)
        if p == "/" or p == ";" then line = trim(sub(line, 2)) end
        local tokens = split(line)
        if #tokens == 0 then return false, "Type a command, e.g.  fly 80" end

        local cmd, nextI, off = lookup(tokens)
        local args = {}
        if not cmd then

            local word = gsub(norm(tokens[1]), " ", "")
            local only, count = nil, 0
            if #word >= 3 then
                for _, c in ipairs(cmds) do
                    for _, nm in ipairs(c.names) do
                        if sub(nm, 1, #word) == word then
                            if only ~= c then count = count + 1 end
                            only = c
                            break
                        end
                    end
                    if count > 1 then break end
                end
            end
            if count == 1 then
                cmd, nextI, off = only, 2, false
            else
                local res = Search.safeRun(entries, tokens[1], { limit = 6 })
                local top = res.results[1] and res.results[1].entry and res.results[1].entry.cmd
                if top then
                    return false, "Unknown command '" .. tokens[1] .. "'.  Did you mean  ;" .. top.name .. " ?", res
                end
                return false, "No command named '" .. tokens[1] .. "'", res
            end
        end
        for i = nextI, #tokens do args[#args + 1] = tokens[i] end
        return M.run(cmd, args, off)
    end

    local chainSeq, liveChains = 0, {}

    local function splitChain(line)
        local groups, seps, cur, pendingSep = {}, {}, {}, nil
        for w in gmatch(line, "%S+") do
            if w == "+" or w == "&&" or w == "&" then
                if #cur > 0 then groups[#groups + 1] = cur; cur = {}; seps[#groups + 1] = w end
            else
                cur[#cur + 1] = w
            end
        end
        if #cur > 0 then groups[#groups + 1] = cur end

        local out = {}
        for i, g in ipairs(groups) do
            local prev = out[#out]
            local glue = false
            if prev and not WAITERS[lower(g[1])] and not lookup(g) then
                local pc = lookup(prev)
                if pc and pc.opt and pc.opt.box then glue = true end
            end
            if glue then
                prev[#prev + 1] = seps[i] or "+"
                for _, w in ipairs(g) do prev[#prev + 1] = w end
            else
                out[#out + 1] = g
            end
        end
        return out
    end

    local function waitSeconds(g)
        if not WAITERS[lower(g[1])] then return nil end
        local waitMatch = match(tostring(g[2] or ""), "^(%d+%.?%d*)s?$")
            local n = tonumber(waitMatch)
        if not n then return nil, "wait needs seconds, e.g.  wait 5" end
        return min(n, 600)
    end

    function M.stopChains() liveChains = {} end

    function M.validate(line)
        local plain = trim(gsub(tostring(line or ""), "^[/;]", ""))
        local groups = splitChain(plain)
        if #groups == 0 then return false, "Type a command first" end
        for _, g in ipairs(groups) do
            if WAITERS[lower(g[1])] then
                local _, err = waitSeconds(g)
                if err then return false, err end
            elseif not lookup(g) then
                return false, "Unknown command '" .. g[1] .. "'"
            end
        end
        return true
    end

    local function isRepeatLine(plain)
        for _, g in ipairs(splitChain(plain)) do
            local w = lower(g[1] or "")
            if w == "again" or w == "redo" or w == "!!" then return true end
        end
        return false
    end

    local function remember(raw)
        if history[#history] ~= raw then history[#history + 1] = raw end
        if #history > 30 then table.remove(history, 1) end
    end

    function M.exec(line)
        local raw = trim(line)
        local plain = trim(gsub(raw, "^[/;]", ""))
        if plain == "!!" then
            local last = history[#history]
            if not last then return false, "Nothing to repeat yet" end
            return M.exec(last)
        end
        if M.onExec then pcall(M.onExec, raw) end

        local head = lookup(split(plain))
        if head and head.raw then
            local ok, msg, res = execLine(raw)
            return ok, msg, res
        end
        local steps, hasWait, total = {}, false, 0
        for _, g in ipairs(splitChain(plain)) do
            local secs, werr = waitSeconds(g)
            if werr then return false, werr end
            if secs then
                steps[#steps + 1] = { wait = secs }
                hasWait = true
                total = total + secs
            else
                steps[#steps + 1] = { line = concat(g, " ") }
            end
        end
        if #steps > 30 then return false, "Too many steps (max 30)" end
        if hasWait then
            chainSeq = chainSeq + 1
            local mine = chainSeq
            liveChains[mine] = true
            task.spawn(function()
                for _, st in ipairs(steps) do
                    if not liveChains[mine] then return end
                    if st.wait then task.wait(st.wait) else pcall(execLine, st.line) end
                end
                liveChains[mine] = nil
            end)
            if not isRepeatLine(plain) then remember(raw) end
            return true, "Chain started: " .. #steps .. " steps, about " .. floor(total) .. "s   (stopchain cancels)"
        end
        if #steps > 1 then
            local allOk, msgs = true, {}
            for _, st in ipairs(steps) do
                local ok, msg = execLine(st.line)
                msgs[#msgs + 1] = tostring(msg)
                if not ok then allOk = false end
            end
            if allOk and not isRepeatLine(plain) then remember(raw) end
            return allOk, #steps .. " commands:  " .. concat(msgs, "  •  ")
        end
        local ok, msg, res = execLine(raw)
        if ok and not isRepeatLine(plain) then remember(raw) end
        return ok, msg, res
    end

    function M.query(text, chip)
        local t = gsub(tostring(text or ""), "^%s+", "")
        local p = sub(t, 1, 1)
        local slashFilter = false
        if p == ";" then
            t = sub(t, 2)
        elseif p == "/" then
            local first = match(t, "^/(%S*)") or ""
            if first ~= "" and not lookup({ first }) then slashFilter = true else t = sub(t, 2) end
        end
        local tokens = split(t)
        local cmd, nextI
        if not slashFilter then cmd, nextI = lookup(tokens) end
        local q = t
        if cmd then q = concat(tokens, " ", 1, nextI - 1) end
        if chip then q = "/" .. chip .. " " .. q end

        local list, seen = {}, {}
        local res
        if trim(q) == "" or trim(q) == "/" then
            for _, c in ipairs(allSorted) do list[#list + 1] = c end
        else
            res = Search.safeRun(entries, q, { limit = 150 })
            for _, r in ipairs(res.results) do
                local c = r.entry and r.entry.cmd
                if c and not seen[c] then seen[c] = true; list[#list + 1] = c end
            end
        end
        if cmd then
            for i, c in ipairs(list) do if c == cmd then table.remove(list, i); break end end
            table.insert(list, 1, cmd)
        end
        return list, cmd, res
    end

    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        if parent then o.Parent = parent end
        return o
    end
    local function corner(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o end
    local function stroke(o, color, th)
        local s = Instance.new("UIStroke")
        s.Color, s.Thickness, s.ApplyStrokeMode, s.Parent = color, th, Enum.ApplyStrokeMode.Border, o
        return s
    end

    local function setStatus(text, color)
        if statusBtn then
            statusBtn.Text = text or ""
            statusBtn.TextColor3 = color or Theme.TextSecondary
        end
    end

    local function makeRow(i)
        local row = mk("Frame", { Size = UDim2.new(1, -6, 0, 60), BackgroundColor3 = Theme.ContentBg, LayoutOrder = i, ZIndex = 1002, Visible = false }, listFrame)
        corner(row, 8)
        local nameL = mk("TextLabel", { Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -110, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 1003, Text = "" }, row)
        local descL = mk("TextLabel", { Position = UDim2.new(0, 10, 0, 22), Size = UDim2.new(1, -110, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 1003, Text = "" }, row)
        local exL = mk("TextLabel", { Position = UDim2.new(0, 10, 0, 40), Size = UDim2.new(1, -110, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 12, TextColor3 = Theme.TextSecondary, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 1003, Text = "" }, row)
        local stateL = mk("TextLabel", { Position = UDim2.new(1, -96, 0, 6), Size = UDim2.new(0, 42, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 1003, Text = "" }, row)
        local runB = mk("TextButton", { Position = UDim2.new(1, -50, 0, 12), Size = UDim2.new(0, 40, 0, 36), BackgroundColor3 = Theme.Accent, Text = "▶", TextColor3 = Theme.MainBg, Font = Enum.Font.GothamBlack, TextSize = 16, ZIndex = 1004, AutoButtonColor = true }, row)
        corner(runB, 8)
        local fillB = mk("TextButton", { Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 1003 }, row)
        local r = { row = row, nameL = nameL, descL = descL, exL = exL, stateL = stateL, runB = runB, fillB = fillB }
        PhSkin.Tap(fillB, function()
            if r.cmd and inputBox then
                inputBox.Text = r.cmd.name .. " "
                inputBox:CaptureFocus()
            end
        end)
        PhSkin.Tap(runB, function()
            if r.cmd then
                local ok, msg = M.run(r.cmd, {}, false)
                setStatus(msg or "", ok and Theme.Green or Theme.Red)
                M.refresh(true, true)
            end
        end)
        rows[i] = r
        return r
    end

    local function setT(r, key, label, v)
        if r[key] ~= v then r[key] = v; label.Text = v end
    end

    local function fillRow(r, cmd)
        r.cmd = cmd
        setT(r, "tName", r.nameL, usage(cmd))
        setT(r, "tDesc", r.descL, (cmd.kind == "X" and "" or (gsub(cmd.title, "^[^%w]+", "") .. " — ")) .. cmd.desc)
        setT(r, "tEx", r.exL, "e.g. " .. example(cmd))
        local st, col = "", Theme.TextSecondary
        if cmd.kind == "T" then
            local on = getState(cmd.ctl)
            st = on and "ON" or "OFF"
            col = on and Theme.Green or Theme.TextSecondary
        end
        setT(r, "tState", r.stateL, st)
        if r.tCol ~= col then r.tCol = col; r.stateL.TextColor3 = col end
        local runVis = (cmd.kind == "T") or (cmd.kind == "X" and cmd.noArgs == true) or (cmd.kind == "B" and not cmd.opt.target and not cmd.opt.box)
        if r.tRun ~= runVis then r.tRun = runVis; r.runB.Visible = runVis end
        if not r.row.Visible then r.row.Visible = true end
    end

    function M.refresh(keepStatus, keepScroll)
        if not (panel and listFrame and inputBox) then return end
        local list, exact, res = M.query(inputBox.Text, chipKey)
        suggestText = nil
        local n = min(#list, shown)
        for i = 1, n do
            fillRow(rows[i] or makeRow(i), list[i])
        end
        for i = n + 1, #rows do
            local r = rows[i]
            if r.row.Visible then r.row.Visible = false end
            r.cmd = nil
        end
        if moreBtn then
            local hidden = #list - shown
            moreBtn.Visible = hidden > 0
            if hidden > 0 then moreBtn.Text = "Show " .. min(PAGE, hidden) .. " more  (" .. hidden .. " hidden)" end
            moreBtn.LayoutOrder = 100000
        end
        if not keepStatus then
            if #list == 0 then
                if res and res.suggestion then
                    suggestText = res.suggestion
                    setStatus("No match. Did you mean:  " .. res.suggestion .. " ?  (tap)", Theme.Yellow)
                else
                    setStatus("No command matches that.", Theme.Red)
                end
            elseif exact then
                setStatus(usage(exact) .. "   — press Enter to run", Theme.TextSecondary)
            else
                setStatus(#list .. " command" .. (#list == 1 and "" or "s") .. "  •  tap a row to fill  •  ▶ runs it  •  Enter runs typed text  •  chain:  fly 80 + noclip", Theme.TextSecondary)
            end
        end
        if not keepScroll then listFrame.CanvasPosition = Vector2.new(0, 0) end
    end

    M.BLOCKED_KEYS = { W = true, A = true, S = true, D = true, Space = true, Return = true, Escape = true, Slash = true, Tab = true, Unknown = true }
    local CHAR_KEYS = { [";"] = "Semicolon", ["`"] = "Backquote", ["'"] = "Quote", ["\\"] = "BackSlash", [","] = "Comma", ["."] = "Period", ["-"] = "Minus", ["="] = "Equals", ["["] = "LeftBracket", ["]"] = "RightBracket", ["/"] = "Slash" }
    function M.parseKey(text)
        local t = lower(tostring(text or ""))
        local want = CHAR_KEYS[t] and lower(CHAR_KEYS[t]) or t
        for _, item in ipairs(Enum.KeyCode:GetEnumItems()) do
            if lower(item.Name) == want then return item end
        end
    end
    function M.hotkeyCode()
        local name = Settings.CmdHotkey
        if name == "off" then return nil end
        if type(name) ~= "string" or name == "" then name = "Semicolon" end
        local ok, kc = pcall(function() return Enum.KeyCode[name] end)
        if ok and kc and not M.BLOCKED_KEYS[kc.Name] then return kc end
        return Enum.KeyCode.Semicolon
    end

    M.CHAT_KEY = "💬 Chat Commands"
    local lastChat, lastChatT = nil, 0
    local function chatEnabled()
        if M.chatOn ~= nil then return M.chatOn end
        return Settings[M.CHAT_KEY] ~= false
    end
    function M.onChat(msg)
        if type(msg) ~= "string" or not chatEnabled() then return end
        local now = os.clock()
        if msg == lastChat and now - lastChatT < 0.5 then return end
        lastChat, lastChatT = msg, now
        local t = trim(msg)
        local pre = sub(t, 1, 1)
        if pre ~= "/" and pre ~= ";" then return end
        local plain = trim(sub(t, 2))
        local tokens = split(plain)
        if #tokens == 0 then return end
        if not (lookup(tokens) or WAITERS[lower(tokens[1])]) then return end

        for _, k in ipairs({ "chat mimic", "chat spam" }) do
            local c = byTitle[k]
            if c and c.ctl and getState(c.ctl) then return end
        end
        task.spawn(function()
            local ok, err = pcall(M.exec, plain)
            if not ok then pcall(warn, "[Phantom] chat command error: " .. tostring(err)) end
        end)
    end
    function M.hookChat()
        pcall(function()
            ctxRef.AddConnection(Player.Chatted:Connect(function(msg) M.onChat(msg) end))
        end)
        pcall(function()
            local TCS = game:GetService("TextChatService")
            ctxRef.AddConnection(TCS.MessageReceived:Connect(function(m)
                local src = m.TextSource
                if src and src.UserId == Player.UserId then
                    local text = tostring(m.Text or "")
                    text = gsub(gsub(gsub(gsub(text, "&lt;", "<"), "&gt;", ">"), "&quot;", '"'), "&amp;", "&")
                    M.onChat(text)
                end
            end))
        end)
    end

    local sugFrame, sugRows, sugGen = nil, {}, 0
    local SUG_MAX, SUG_ROW_H, SUG_LINGER = 5, 24, 2
    local hookedBoxes = {}

    local function esc(t) return (gsub(gsub(gsub(tostring(t), "&", "&amp;"), "<", "&lt;"), ">", "&gt;")) end
    local function hex(c) return string.format("#%02x%02x%02x", floor(c.R * 255 + 0.5), floor(c.G * 255 + 0.5), floor(c.B * 255 + 0.5)) end
    local function clip(t, n)
        t = tostring(t or "")
        local len = utf8.len(t)
        if len and len > n then return sub(t, 1, utf8.offset(t, n + 1) - 1) .. "…" end
        return t
    end

    local function hideSug() if sugFrame then sugFrame.Visible = false end end

    local function ensureSug()
        if sugFrame and sugFrame.Parent then return true end
        local gui = ctxRef.ScreenGui
        if not gui then return false end

        sugFrame = mk("Frame", { Name = "PhantomChatSuggest", Size = UDim2.new(0, 260, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.8, BorderSizePixel = 0, Visible = false, ZIndex = 2000, Active = false }, gui)
        corner(sugFrame, 8)
        mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, sugFrame)
        mk("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder }, sugFrame)
        sugRows = {}
        for i = 1, SUG_MAX do
            local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, SUG_ROW_H), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", RichText = true, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = Color3.fromRGB(235, 235, 235), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.35, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = i, ZIndex = 2001, Visible = false, AutoButtonColor = false }, sugFrame)
            local r = { btn = b }
            PhSkin.Tap(b, function()
                local tb = r.tb
                if r.fill and tb and tb.Parent then
                    tb.Text = r.fill
                    pcall(function() tb:CaptureFocus() end)
                    pcall(function() tb.CursorPosition = #r.fill + 1 end)
                elseif tb and tb.Parent then
                    pcall(function() tb:CaptureFocus() end)
                end
            end)
            sugRows[i] = r
        end
        return true
    end

    local function chatMatches(word)
        local scored = {}
        for _, c in ipairs(cmds) do
            local bestR, bestN
            for _, nm in ipairs(c.names) do
                local r
                if byName[nm] ~= c then r = nil
                elseif nm == word then r = 0
                elseif sub(nm, 1, #word) == word then r = 1
                elseif find(nm, word, 1, true) then r = 2 end
                if r and (not bestR or r < bestR or (r == bestR and #nm < #bestN)) then bestR, bestN = r, nm end
            end
            if bestR then scored[#scored + 1] = { c = c, r = bestR, n = bestN } end
        end
        sort(scored, function(a, b)
            if a.r ~= b.r then return a.r < b.r end
            if #a.n ~= #b.n then return #a.n < #b.n end
            return a.n < b.n
        end)
        if #scored == 0 then
            local ok, res = pcall(Search.safeRun, entries, word, { limit = SUG_MAX })
            if ok and res and res.results then
                for _, r in ipairs(res.results) do
                    local c = r.entry and r.entry.cmd
                    if c then scored[#scored + 1] = { c = c, r = 3, n = c.name } end
                end
            end
        end
        return scored
    end

    function M.updateChatSuggest(tb)
        if not (ctxRef.ScreenGui and ctxRef.ScreenGui.Parent) then return end
        if not (tb and tb.Parent) or not chatEnabled() then hideSug(); return end
        local text = tb.Text
        local pre = sub(text, 1, 1)
        if pre ~= "/" and pre ~= ";" then hideSug(); return end
        local body = sub(text, 2)
        local seg = match(body, ".*[%+&]%s+(.*)$") or body
        local lead = match(seg, "^%s*(%S*)") or ""
        if lead == "" then hideSug(); return end
        local base = sub(text, 1, #text - #seg)
        local hasArgs = find(seg, "^%s*%S+%s") ~= nil
        local items = {}

        if hasArgs then
            local cmd = lookup(split(seg))
            if not cmd then hideSug(); return end
            local args = match(usage(cmd), "^;%S+%s*(.*)$") or ""
            local P = PhSkin.Positions
            if cmd.opt and cmd.opt.pos and P then
                local argq = match(seg, "^%s*%S+%s+(.*)$") or ""
                for _, nm in ipairs(P.names(argq)) do
                    if #items >= SUG_MAX then break end
                    items[#items + 1] = { name = lower(lead) .. " " .. nm, args = "", fill = base .. lead .. " " .. nm }
                end
            end
            if #items == 0 then
                items[1] = { name = lower(lead), args = args }
                items[2] = { text = "e.g. " .. gsub(example(cmd), ";", pre) }
            end
        else
            local word = gsub(norm(lead), " ", "")
            if word == "" then hideSug(); return end
            for _, m in ipairs(chatMatches(word)) do
                if #items >= SUG_MAX then break end
                local c = m.c
                local args = match(usage(c), "^;%S+%s*(.*)$") or ""
                items[#items + 1] = { name = m.n, args = args, fill = base .. m.n .. " " }
            end
        end
        if #items == 0 or not ensureSug() then hideSug(); return end

        local gui = ctxRef.ScreenGui
        local bar = tb
        for _ = 1, 8 do
            if not bar.Parent then break end
            if find(lower(bar.Name), "chatinputbar", 1, true) then break end
            bar = bar.Parent
        end
        if not (bar and bar:IsA("GuiObject") and find(lower(bar.Name), "chatinputbar", 1, true)) then bar = tb end
        local ap, asz, gp, gs = bar.AbsolutePosition, bar.AbsoluteSize, gui.AbsolutePosition, gui.AbsoluteSize
        local tbx = tb.AbsolutePosition.X - gp.X
        local w = math.clamp(gs.X - tbx - 8, 160, 300)
        local x = max(4, min(tbx + 12, gs.X - w - 4))
        local y = ap.Y - gp.Y + asz.Y + 4
        local fit = floor((gs.Y - y - 10) / SUG_ROW_H)
        local n = max(1, min(#items, fit))
        if fit < 1 then y = max(4, gs.Y - SUG_ROW_H - 10) end

        local acc = hex(Theme.Accent)
        for i = 1, SUG_MAX do
            local r, it = sugRows[i], items[i]
            if it and i <= n then
                r.tb, r.fill = tb, it.fill
                if it.text then
                    r.btn.Text = '<font color="#bdbdbd">' .. esc(clip(it.text, 40)) .. '</font>'
                else
                    r.btn.Text = '<font color="' .. acc .. '"><b>' .. esc(pre .. it.name) .. '</b></font>  <font color="#d6d6d6">' .. esc(clip(it.args, 24)) .. '</font>'
                end
                r.btn.Visible = true
            else
                r.btn.Visible = false
            end
        end
        sugFrame.Size = UDim2.new(0, w, 0, 0)
        sugFrame.Position = UDim2.fromOffset(x, y)
        sugFrame.Visible = true
    end

    local function attachChatBox(tb)
        if not tb or hookedBoxes[tb] then return end
        hookedBoxes[tb] = true
        local c1, c2, c3
        local function alive()
            if ctxRef.ScreenGui and ctxRef.ScreenGui.Parent then return true end
            if c1 then c1:Disconnect() end
            if c2 then c2:Disconnect() end
            if c3 then c3:Disconnect() end
            return false
        end
        c1 = tb:GetPropertyChangedSignal("Text"):Connect(function()
            if alive() then M.updateChatSuggest(tb) end
        end)
        c2 = tb.FocusLost:Connect(function(enter)
            if not alive() then return end
            if enter then hideSug(); return end
            local token = (M.sugHideToken or 0) + 1
            M.sugHideToken = token
            task.delay(SUG_LINGER, function()
                if M.sugHideToken ~= token then return end
                if ctxRef.ScreenGui and ctxRef.ScreenGui.Parent and not tb:IsFocused() then hideSug() end
            end)
        end)
        c3 = tb.Focused:Connect(function() M.sugHideToken = (M.sugHideToken or 0) + 1 end)
        if tb:IsFocused() then M.updateChatSuggest(tb) end
    end

    local function looksLikeChatBox(tb)
        if not tb or not tb:IsA("TextBox") then return false end
        local gui = ctxRef.ScreenGui
        if gui and tb:IsDescendantOf(gui) then return false end
        local a = tb
        for _ = 1, 14 do
            if not a then break end
            if find(lower(a.Name), "chat", 1, true) then return true end
            a = a.Parent
        end
        return false
    end

    local function findChatBoxes()
        local found = {}
        pcall(function()
            local core = game:GetService("CoreGui")
            local ec = core:FindFirstChild("ExperienceChat")
            local tb = ec and ec:FindFirstChild("TextBox", true)
            if tb then found[#found + 1] = tb end
        end)
        pcall(function()
            local pg = Player:FindFirstChildOfClass("PlayerGui")
            local chat = pg and pg:FindFirstChild("Chat")
            local tb = chat and chat:FindFirstChild("ChatBar", true)
            if tb then found[#found + 1] = tb end
        end)
        return found
    end

    function M.hookChatSuggest()
        sugGen = sugGen + 1
        local gen = sugGen
        pcall(function()
            ctxRef.AddConnection(UserInputService.TextBoxFocused:Connect(function(tb)
                if looksLikeChatBox(tb) then attachChatBox(tb) end
            end))
        end)
        for _, tb in ipairs(findChatBoxes()) do attachChatBox(tb) end
        task.spawn(function()
            for _ = 1, 20 do
                task.wait(2)
                if gen ~= sugGen or not (ctxRef.ScreenGui and ctxRef.ScreenGui.Parent) then return end
                for _, tb in ipairs(findChatBoxes()) do attachChatBox(tb) end
            end
        end)
    end

    local TUT_STEPS = {
        { title = "Welcome to Phantom 9.2", body = "A quick tour of the essentials, about 30 seconds. You can replay it any time: type  tutorial  in the Command Bar, or open Settings and tap Show Tutorial." },
        { title = "Main menu", body = "Tap the P button to open or close the menu. Drag it wherever you like. If you leave it off screen it slides back in when you let go.", target = "OpenButton" },
        { title = "Command Bar", body = "Run any feature by typing it, for example  fly 80,  tp john  or  noclip.  Open the bar with the round >_ button (Settings > Show Command Button) or press ;  on PC. Tap ? inside the bar for the full guide.", target = "CommandButton" },
        { title = "Chat commands", body = "You can also type commands in the Roblox chat, like  /fly 5.  Only your own messages run commands, everyone else just sees the text. Matching commands pop up under the chat box while you type." },
        { title = "Panic and undo", body = "alloff  turns every active feature off at once.  undo  brings back exactly what it turned off, including slider values. Save your whole setup with  preset save pvp  and load it later with  preset load pvp." },
        { title = "Saved positions", body = "savepos home  saves the spot you are standing on.  tppos home  teleports you back,  positions  lists them all. Spots are remembered for each game." },
    }

    function M.closeTutorial(done)
        if M.tutFrame then pcall(function() M.tutFrame:Destroy() end) end
        M.tutFrame = nil
        M.tutOpen = false
        if done then
            Settings.CmdTutorialDone = true
            saveSettings()
        end
    end

    function M.tutorial(startAt)
        local gui = ctxRef.ScreenGui
        if not gui then return false, "The interface is not ready yet" end
        M.closeTutorial(false)
        if panel and panel.Visible then M.close() end
        M.tutOpen = true
        local N = #TUT_STEPS
        local step = math.clamp(tonumber(startAt) or 1, 1, N)

        local dim = mk("TextButton", { Name = "PhantomTutorial", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true, ZIndex = 9000 }, gui)
        M.tutFrame = dim

        local card = mk("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.9, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.MainBg, BorderSizePixel = 0, ZIndex = 9002 }, dim)
        corner(card, 14)
        stroke(card, Theme.Accent, 2)
        mk("UISizeConstraint", { MaxSize = Vector2.new(420, 10000), MinSize = Vector2.new(250, 0) }, card)
        mk("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, card)
        mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

        local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 9003 }, card)
        local titleL = mk("TextLabel", { Size = UDim2.new(1, -38, 1, 0), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9003 }, header)
        local closeX = mk("TextButton", { Position = UDim2.new(1, -30, 0, 0), Size = UDim2.new(0, 30, 0, 30), BackgroundColor3 = Theme.ContentBg, Text = "X", TextColor3 = Theme.Red, Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = true, ZIndex = 9003 }, header)
        corner(closeX, 8)

        local bodyL = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextPrimary, Font = Enum.Font.Gotham, TextSize = 15, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 9003 }, card)
        local progL = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextSecondary, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 3, ZIndex = 9003 }, card)

        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, LayoutOrder = 4, ZIndex = 9003 }, card)
        local backB = mk("TextButton", { Size = UDim2.new(0.3, -4, 1, 0), BackgroundColor3 = Theme.ContentBg, Text = "Back", TextColor3 = Theme.TextPrimary, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = true, ZIndex = 9003 }, row)
        corner(backB, 9)
        local nextB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.7, -4, 1, 0), BackgroundColor3 = Theme.Accent, Text = "Next", TextColor3 = Theme.MainBg, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = true, ZIndex = 9003 }, row)
        corner(nextB, 9)

        local ring, ringTween
        local function clearRing()
            if ringTween then pcall(function() ringTween:Cancel() end) ringTween = nil end
            if ring then pcall(function() ring:Destroy() end) ring = nil end
        end

        local function render()
            local st = TUT_STEPS[step]
            titleL.Text = st.title
            bodyL.Text = st.body
            progL.Text = "Step " .. step .. " of " .. N
            backB.Visible = step > 1
            nextB.Text = (step == N) and "Done" or "Next"
            nextB.Size = (step > 1) and UDim2.new(0.7, -4, 1, 0) or UDim2.new(1, 0, 1, 0)

            clearRing()
            local target = st.target and gui:FindFirstChild(st.target)
            if target and target:IsA("GuiObject") and target.Visible then
                local ap, sz, gp, gs = target.AbsolutePosition, target.AbsoluteSize, gui.AbsolutePosition, gui.AbsoluteSize
                ring = mk("Frame", { Size = UDim2.fromOffset(sz.X + 18, sz.Y + 18), Position = UDim2.fromOffset(ap.X - gp.X - 9, ap.Y - gp.Y - 9), BackgroundTransparency = 1, ZIndex = 9004 }, dim)
                corner(ring, 40)
                local rs = stroke(ring, Theme.Accent, 3)
                ringTween = TweenService:Create(rs, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.75 })
                ringTween:Play()

                if ap.Y + sz.Y / 2 < gs.Y * 0.5 then
                    card.AnchorPoint, card.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -16)
                else
                    card.AnchorPoint, card.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 16)
                end
            else
                card.AnchorPoint, card.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
            end
        end

        PhSkin.Tap(backB, function() if step > 1 then step = step - 1; render() end end)
        PhSkin.Tap(nextB, function()
            if step >= N then M.closeTutorial(true) else step = step + 1; render() end
        end)
        PhSkin.Tap(closeX, function() M.closeTutorial(true) end)
        render()
        return true, "Tutorial opened"
    end

    function M.scheduleTutorial()
        if Settings.CmdTutorialDone == true then return end
        task.spawn(function()
            task.wait(3)
            local gui = ctxRef.ScreenGui
            if not (gui and gui.Parent) or M.tutOpen or hudActive or Settings.CmdTutorialDone == true then return end
            M.tutorial(1)
        end)
    end

    function M.open()
        if not panel then return end
        if guideOpen then M.showGuide(false) end
        panel.Visible = true
        M.refresh()
        task.defer(function() if inputBox and panel.Visible then inputBox:CaptureFocus() end end)
    end
    function M.close()
        if not panel then return end
        pcall(function() inputBox:ReleaseFocus() end)
        panel.Visible = false
    end
    function M.toggle()
        if panel and panel.Visible then M.close() else M.open() end
    end

    function M.submit()
        if not inputBox then return end
        local text = trim(inputBox.Text)
        if text == "" then return end
        local ok, msg = M.exec(text)
        if ok then
            inputBox.Text = ""
            M.refresh(true)
            setStatus("✓ " .. tostring(msg), Theme.Green)
        else
            setStatus(tostring(msg), Theme.Red)
            M.refresh(true)
        end
    end

    local function buildChips()
        for _, c in ipairs(chipFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local present, order = {}, {}
        for _, c in ipairs(cmds) do
            local tb = Search.tabOf({ f = c.tab })
            if tb and not present[tb] then present[tb] = true; order[#order + 1] = tb end
        end
        sort(order, function(a, b) return a.order < b.order end)
        local chips = { { label = "ALL", key = nil } }
        for _, tb in ipairs(order) do chips[#chips + 1] = { label = tb.label, key = tb.key } end
        local btns = {}
        for i, ch in ipairs(chips) do
            local b = mk("TextButton", { Size = UDim2.new(0, 10, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.ContentBg, Text = "  " .. ch.label .. "  ", TextColor3 = Theme.TextSecondary, Font = Enum.Font.GothamBold, TextSize = 11, LayoutOrder = i, ZIndex = 1002 }, chipFrame)
            corner(b, 6)
            btns[i] = b
            PhSkin.Tap(b, function()
                chipKey = ch.key
                for j, ob in ipairs(btns) do
                    local on = (chips[j].key == chipKey)
                    ob.BackgroundColor3 = on and Theme.Accent or Theme.ContentBg
                    ob.TextColor3 = on and Theme.MainBg or Theme.TextSecondary
                end
                shown = PAGE
                M.refresh()
            end)
        end
        btns[1].BackgroundColor3, btns[1].TextColor3 = Theme.Accent, Theme.MainBg
    end

    local GUIDE_URL = "https://raw.githubusercontent.com/Emdadul01/Phantom-Script/main/commands_guide.json"

    local function fetchText(url)
        url = url .. "?t=" .. os.time()
        local req = getHttpRequest()
        if req then
            local ok, res = pcall(req, { Url = url, Method = "GET" })
            if ok and type(res) == "table" then
                local st = res.StatusCode or res.status_code or res.Status or 0
                local body = res.Body or res.body
                if st == 200 and type(body) == "string" and body ~= "" then return body end
            end
        end
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and type(body) == "string" and body ~= "" then return body end
    end

    local function clearGuide()
        for _, c in ipairs(guideFrame:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end
        guideBuilt = false
    end

    local function guideMessage(text, retry)
        clearGuide()
        local b = mk("TextButton", { Size = UDim2.new(1, -6, 0, 70), BackgroundColor3 = Theme.ContentBg, Text = text, TextColor3 = retry and Theme.Yellow or Theme.TextSecondary, Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true, ZIndex = 1002, AutoButtonColor = retry == true }, guideFrame)
        corner(b, 8)
        if retry then PhSkin.Tap(b, function() M.loadGuide() end) end
    end

    local function buildTips(holder, sec)
        local body = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, ZIndex = 1002 }, holder)
        mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, body)
        for ti, tip in ipairs(sec.tips or {}) do
            local box = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.ContentBg, LayoutOrder = ti, ZIndex = 1002 }, body)
            corner(box, 8)
            mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, box)
            mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
            local n = 0
            if tip.title then
                n = n + 1
                mk("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = tostring(tip.title), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Theme.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = n, ZIndex = 1003 }, box)
            end
            n = n + 1
            mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = tostring(tip.text or ""), TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.TextSecondary, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = n, ZIndex = 1003 }, box)
            local exs = tip.ex
            if type(exs) == "string" then exs = { exs } end
            for _, ex in ipairs(type(exs) == "table" and exs or {}) do
                n = n + 1
                local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.MainBg, Text = "▶  " .. tostring(ex), Font = Enum.Font.Code, TextSize = 12, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = n, ZIndex = 1003 }, box)
                corner(b, 6)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, b)
                PhSkin.Tap(b, function()
                    M.showGuide(false)
                    inputBox.Text = tostring(ex)
                    inputBox:CaptureFocus()
                end)
            end
        end
        return body
    end

    local function renderGuide(data)
        clearGuide()
        local order = 0
        local function add(class, props)
            order = order + 1
            props.LayoutOrder = order
            return mk(class, props, guideFrame)
        end
        add("TextLabel", { Size = UDim2.new(1, -6, 0, 22), BackgroundTransparency = 1, Text = tostring(data.title or "Command guide"), Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Theme.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1002 })
        add("TextLabel", { Size = UDim2.new(1, -6, 0, 30), BackgroundTransparency = 1, Text = "Tap a section to open it.  Tap any ▶ example to put it in the text box, then press Enter.", TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.TextSecondary, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 1002 })
        local first = true
        for _, sec in ipairs(data.sections or {}) do
            local holder = add("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 1002 })
            mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
            local head = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.ContentBg, Text = "", LayoutOrder = 1, ZIndex = 1002 }, holder)
            corner(head, 8)
            mk("TextLabel", { Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = tostring(sec.icon or "•") .. "  " .. tostring(sec.title or ""), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 1003 }, head)
            local arrow = mk("TextLabel", { Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -28, 0, 0), BackgroundTransparency = 1, Text = "▸", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.TextSecondary, ZIndex = 1003 }, head)
            local body, isOpen
            local function setOpen(v)
                isOpen = v
                arrow.Text = v and "▾" or "▸"
                if v and not body then body = buildTips(holder, sec) end
                if body then body.Visible = v end
            end
            PhSkin.Tap(head, function() setOpen(not isOpen) end)
            if first then setOpen(true); first = false end
        end
        guideBuilt = true
    end

    function M.loadGuide()
        if not guideFrame then return end
        if guideData then
            if not guideBuilt then renderGuide(guideData) end
            return
        end
        if guideLoading then return end
        guideLoading = true
        guideMessage("Loading guide…")
        task.spawn(function()
            local body = fetchText(GUIDE_URL)
            local data
            if body then
                local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
                if ok and type(d) == "table" and type(d.sections) == "table" then data = d end
            end
            guideLoading = false
            if not (guideFrame and guideFrame.Parent) then return end
            if data then
                guideData = data
                renderGuide(data)
            else
                guideMessage("Could not load the guide.\nCheck your internet, then tap here to retry.", true)
            end
        end)
    end

    function M.showGuide(on)
        guideOpen = on and true or false
        if not (panel and guideFrame) then return end
        guideFrame.Visible = guideOpen
        listFrame.Visible = not guideOpen
        chipFrame.Visible = not guideOpen
        guideBtn.TextColor3 = guideOpen and Theme.Green or Theme.Accent
        if guideOpen then
            setStatus("Tap any example to try it", Theme.TextSecondary)
            M.loadGuide()
        else
            M.refresh()
        end
    end

    function M.afterRebuild()
        if panel and chipFrame and chipFrame.Parent then
            buildChips()
            M.refresh()
        end
    end

    function M.buildUI()
        local gui = ctxRef.ScreenGui
        if not gui then return end
        guideBuilt, guideOpen = false, false
        local sp = Settings.CmdBtnPos
        cmdBtn = mk("TextButton", {
            Name = "CommandButton", Size = UDim2.new(0, 48, 0, 48),
            Position = sp and UDim2.new(sp.X, sp.XOff, sp.Y, sp.YOff) or UDim2.new(0.01, 0, 0.55, 0),
            BackgroundColor3 = Theme.MainBg, Text = ">_", TextColor3 = Theme.Accent, Font = Enum.Font.GothamBlack,
            TextSize = 18, Draggable = true, ZIndex = 999, Visible = (M.wantBtn == true) or (Settings["⌨️ Show Command Button"] == true),
        }, gui)
        corner(cmdBtn, 24)
        stroke(cmdBtn, Theme.Accent, 2)

        local downPos
        cmdBtn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                downPos = cmdBtn.AbsolutePosition
            end
        end)
        PhSkin.Tap(cmdBtn, function()
            if downPos and (cmdBtn.AbsolutePosition - downPos).Magnitude > 6 then return end
            M.toggle()
        end)
        local lastSaved
        local function savePos()
            if not cmdBtn or not cmdBtn.Parent then return end
            local p = cmdBtn.Position
            local key = p.X.Scale .. "|" .. p.X.Offset .. "|" .. p.Y.Scale .. "|" .. p.Y.Offset
            if key == lastSaved then return end
            lastSaved = key
            Settings.CmdBtnPos = { X = p.X.Scale, XOff = p.X.Offset, Y = p.Y.Scale, YOff = p.Y.Offset }
            saveSettings()
        end
        lastSaved = (function() local p = cmdBtn.Position; return p.X.Scale .. "|" .. p.X.Offset .. "|" .. p.Y.Scale .. "|" .. p.Y.Offset end)()
        M.savePos = savePos
        ctxRef.AddConnection(UserInputService.InputBegan:Connect(function(input, processed)
            if processed or hudActive or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if UserInputService:GetFocusedTextBox() then return end
            local kc = M.hotkeyCode()
            if not kc or input.KeyCode ~= kc then return end
            if panel and panel.Visible then
                M.close()
            else
                M.open()

                task.spawn(function()
                    local ch = lower(UserInputService:GetStringForKeyCode(kc) or "")
                    for _ = 1, 4 do
                        task.wait()
                        if inputBox and ch ~= "" and lower(inputBox.Text) == ch then inputBox.Text = "" end
                    end
                end)
            end
        end))
        ctxRef.AddConnection(UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                savePos()
                if M.saveCustomPos then M.saveCustomPos() end
            end
        end))

        panel = mk("Frame", { Name = "PhantomCommandPanel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.03, 0), Size = UDim2.new(0.92, 0, 0.5, 0), BackgroundColor3 = Theme.MainBg, Visible = false, ZIndex = 1000, Active = true }, gui)
        corner(panel, 12)
        stroke(panel, Theme.Accent, 1.5)
        mk("UISizeConstraint", { MaxSize = Vector2.new(480, 10000), MinSize = Vector2.new(260, 220) }, panel)

        inputBox = mk("TextBox", { Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(1, -92, 0, 38), BackgroundColor3 = Theme.ContentBg, TextColor3 = Theme.TextPrimary, PlaceholderText = "Type a command…  fly 80  •  tp john  •  /esp", PlaceholderColor3 = Theme.TextSecondary, Font = Enum.Font.Gotham, TextSize = 15, ClearTextOnFocus = false, Text = "", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1001 }, panel)
        corner(inputBox, 8)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, inputBox)
        local closeB = mk("TextButton", { Position = UDim2.new(1, -40, 0, 10), Size = UDim2.new(0, 30, 0, 38), BackgroundColor3 = Theme.ContentBg, Text = "X", TextColor3 = Theme.Red, Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 1001 }, panel)
        corner(closeB, 8)
        PhSkin.Tap(closeB, M.close)
        guideBtn = mk("TextButton", { Position = UDim2.new(1, -76, 0, 10), Size = UDim2.new(0, 30, 0, 38), BackgroundColor3 = Theme.ContentBg, Text = "?", TextColor3 = Theme.Accent, Font = Enum.Font.GothamBlack, TextSize = 18, ZIndex = 1001 }, panel)
        corner(guideBtn, 8)
        PhSkin.Tap(guideBtn, function() M.showGuide(not guideOpen) end)

        chipFrame = mk("ScrollingFrame", { Position = UDim2.new(0, 10, 0, 54), Size = UDim2.new(1, -20, 0, 26), BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ZIndex = 1001, BorderSizePixel = 0 }, panel)
        mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chipFrame)

        listFrame = mk("ScrollingFrame", { Position = UDim2.new(0, 10, 0, 86), Size = UDim2.new(1, -20, 1, -118), BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 1001, BorderSizePixel = 0 }, panel)
        mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)

        guideFrame = mk("ScrollingFrame", { Position = listFrame.Position, Size = listFrame.Size, BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 1001, BorderSizePixel = 0 }, panel)
        mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, guideFrame)

        moreBtn = mk("TextButton", { Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = Theme.ContentBg, Text = "", TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 12, LayoutOrder = 100000, ZIndex = 1002, Visible = false }, listFrame)
        corner(moreBtn, 8)
        PhSkin.Tap(moreBtn, function() shown = shown + PAGE; M.refresh(true, true) end)

        statusBtn = mk("TextButton", { Position = UDim2.new(0, 10, 1, -28), Size = UDim2.new(1, -20, 0, 22), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextSecondary, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 1001, AutoButtonColor = false }, panel)
        PhSkin.Tap(statusBtn, function()
            if suggestText then inputBox.Text = suggestText; inputBox:CaptureFocus() end
        end)

        buildChips()

        inputBox:GetPropertyChangedSignal("Text"):Connect(function()
            if guideOpen then M.showGuide(false) end
            refreshToken = refreshToken + 1
            local mine = refreshToken
            shown = PAGE
            task.delay(0.12, function() if mine == refreshToken then M.refresh() end end)
        end)
        inputBox.FocusLost:Connect(function(enter) if enter then M.submit() end end)
    end

    local HUD_ITEMS = {
        { name = "OpenButton",         key = "ToggleBtnPos",     def = UDim2.new(0.01, 0, 0.45, 0) },
        { name = "QuickFlyButton",     key = "QuickFlyPos",      def = UDim2.new(0.5, -24, 0.4, 0) },
        { name = "QuickNoclipButton",  key = "QuickNoclipPos",   def = UDim2.new(0.5, -24, 0.5, 0) },
        { name = "QuickSitButton",     key = "QuickSitPos",      def = UDim2.new(0.5, -24, 0.6, 0) },
        { name = "QuickVFlyButton",    key = "QuickVFlyPos",     def = UDim2.new(0.5, -24, 0.7, 0) },
        { name = "ChatButton",         key = "QuickChatPos",     def = UDim2.new(0.5, -24, 0.8, 0) },
        { name = "QuickDashButton",    key = "QuickDashPos",     def = UDim2.new(0.5, -24, 0.9, 0) },
        { name = "QuickFreezeButton",  key = "QuickFreezePos",   def = UDim2.new(0.5, -24, 0.3, 0) },
        { name = "CommandButton",      key = "CmdBtnPos",        def = UDim2.new(0.01, 0, 0.55, 0) },
    }

    local function look(name)
        local l = type(Settings.HudLook) == "table" and Settings.HudLook[name]
        if type(l) == "table" then return tonumber(l.size) or 48, tonumber(l.alpha) or 0 end
        return 48, 0
    end

    local function lookOf(it)
        if it.rec then return tonumber(it.rec.size) or 48, tonumber(it.rec.alpha) or 0 end
        return look(it.name)
    end

    local function applyLook(btn, size, alpha)
        local base = btn:GetAttribute("PhBaseText")
        if not base then base = btn.TextSize; btn:SetAttribute("PhBaseText", base) end
        btn.Size = UDim2.new(0, size, 0, size)
        btn.TextSize = max(8, floor(base * size / 48 + 0.5))
        btn.BackgroundTransparency = alpha
        local st = btn:FindFirstChildOfClass("UIStroke")
        if st then st.Transparency = min(alpha, 0.9) end
    end

    function M.applyAllLooks()
        local gui = ctxRef.ScreenGui
        if not gui or type(Settings.HudLook) ~= "table" then return end
        for _, it in ipairs(HUD_ITEMS) do
            local b = gui:FindFirstChild(it.name)
            if b and Settings.HudLook[it.name] then
                local s, a = look(it.name)
                pcall(applyLook, b, (it.name == "OpenButton") and 48 or s, a)
            end
        end
    end

    function M.openHud()
        if hudActive then return end
        local gui = ctxRef.ScreenGui
        if not gui then return end
        hudActive = true
        local main = ctxRef.MainFrame
        local mainWas = main and main.Visible
        if main then main.Visible = false end
        if panel then M.close() end

        local items, selected = {}, nil
        local tool, selLbl, sizeVal, fadeVal

        local function refreshTool()
            if not selected then
                selLbl.Text = "Tap a button to select it"
                sizeVal.Text, fadeVal.Text = "-", "-"
            else
                selLbl.Text = "Selected:  " .. tostring(selected.prox.Text)
                sizeVal.Text = (selected.it.name == "OpenButton") and "fixed" or (selected.size .. " px")
                fadeVal.Text = floor(selected.alpha * 100 + 0.5) .. "%"
            end
        end
        local function paint(item)
            if item.it.name == "OpenButton" then item.size = 48 end
            item.prox.Size = UDim2.new(0, item.size, 0, item.size)
            item.prox.TextSize = max(8, floor(item.base * item.size / 48 + 0.5))
            item.prox.BackgroundTransparency = item.alpha
        end
        local function select(item)
            selected = item
            for _, o in ipairs(items) do
                o.stroke.Color = (o == item) and Theme.Green or Theme.Accent
                o.stroke.Thickness = (o == item) and 3.5 or 2
            end
            refreshTool()
        end

        for _, it in ipairs(M.hudItems()) do
            local real = gui:FindFirstChild(it.name)
            if real then
                local s, a = lookOf(it)
                local base = real:GetAttribute("PhBaseText") or real.TextSize
                local prox = mk("TextButton", {
                    Name = "HudProxy", Position = real.Position, Size = UDim2.new(0, s, 0, s), Text = real.Text,
                    TextSize = base, Font = real.Font, TextColor3 = Theme.Accent, BackgroundColor3 = Theme.MainBg,
                    BackgroundTransparency = a, Draggable = true, AutoButtonColor = false, ZIndex = 1100,
                }, gui)
                if real.TextScaled then
                    prox.TextScaled = true
                    mk("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 6 }, prox)
                    mk("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, prox)
                end
                corner(prox, 30)
                local st = stroke(prox, Theme.Accent, 2)
                local item = { it = it, real = real, prox = prox, stroke = st, size = s, alpha = a, base = base, wasVisible = real.Visible }
                items[#items + 1] = item
                real.Visible = false
                prox.TextSize = max(8, floor(base * s / 48 + 0.5))
                prox.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then select(item) end
                end)
            end
        end

        tool = mk("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(0.92, 0, 0, 176), BackgroundColor3 = Theme.MainBg, ZIndex = 1200, Active = true }, gui)
        corner(tool, 12); stroke(tool, Theme.Accent, 1.5)
        mk("UISizeConstraint", { MaxSize = Vector2.new(460, 400) }, tool)
        mk("TextLabel", { Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -20, 0, 18), BackgroundTransparency = 1, Text = "🎛️  HUD LAYOUT  —  drag any button to move it", TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1201 }, tool)
        selLbl = mk("TextLabel", { Position = UDim2.new(0, 10, 0, 26), Size = UDim2.new(1, -20, 0, 16), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextSecondary, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1201 }, tool)

        local function stepRow(y, title)
            local rowF = mk("Frame", { Position = UDim2.new(0, 10, 0, y), Size = UDim2.new(1, -20, 0, 32), BackgroundTransparency = 1, ZIndex = 1201 }, tool)
            mk("TextLabel", { Size = UDim2.new(0, 56, 1, 0), BackgroundTransparency = 1, Text = title, TextColor3 = Theme.TextPrimary, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 1202 }, rowF)
            local function sb(text, x)
                local b = mk("TextButton", { Position = UDim2.new(0, x, 0, 0), Size = UDim2.new(0, 44, 1, 0), BackgroundColor3 = Theme.ContentBg, Text = text, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBlack, TextSize = 18, ZIndex = 1202 }, rowF)
                corner(b, 8)
                return b
            end
            local minus, plus = sb("−", 60), sb("+", 170)
            local val = mk("TextLabel", { Position = UDim2.new(0, 108, 0, 0), Size = UDim2.new(0, 58, 1, 0), BackgroundTransparency = 1, Text = "-", TextColor3 = Theme.TextPrimary, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 1202 }, rowF)
            return minus, plus, val
        end
        local sMinus, sPlus
        sMinus, sPlus, sizeVal = stepRow(46, "Size")
        local fMinus, fPlus
        fMinus, fPlus, fadeVal = stepRow(82, "Fade")
        PhSkin.Tap(sMinus, function() if selected then selected.size = max(32, selected.size - 4); paint(selected); refreshTool() end end)
        PhSkin.Tap(sPlus, function() if selected then selected.size = min(84, selected.size + 4); paint(selected); refreshTool() end end)
        PhSkin.Tap(fMinus, function() if selected then selected.alpha = max(0, floor((selected.alpha - 0.1) * 10 + 0.5) / 10); paint(selected); refreshTool() end end)
        PhSkin.Tap(fPlus, function() if selected then selected.alpha = min(0.8, floor((selected.alpha + 0.1) * 10 + 0.5) / 10); paint(selected); refreshTool() end end)

        local btnRow = mk("Frame", { Position = UDim2.new(0, 10, 0, 124), Size = UDim2.new(1, -20, 0, 40), BackgroundTransparency = 1, ZIndex = 1201 }, tool)
        mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, btnRow)
        local function ab(text, color, order)
            local b = mk("TextButton", { Size = UDim2.new(0.3333, -4, 1, 0), BackgroundColor3 = color, Text = text, TextColor3 = Theme.MainBg, Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = order, ZIndex = 1202 }, btnRow)
            corner(b, 8)
            return b
        end
        local resetB, cancelB, doneB = ab("Reset all", Theme.Yellow, 1), ab("Cancel", Theme.Red, 2), ab("Done ✓", Theme.Green, 3)

        local function close(save)
            for _, item in ipairs(items) do
                if save then
                    local real, prox = item.real, item.prox
                    real.Position = prox.Position
                    if item.it.name == "OpenButton" then
                        real.BackgroundTransparency = item.alpha
                        local st0 = real:FindFirstChildOfClass("UIStroke")
                        if st0 then st0.Transparency = min(item.alpha, 0.9) end
                    else
                        applyLook(real, item.size, item.alpha)
                    end
                    local p = prox.Position
                    local posT = { X = p.X.Scale, XOff = p.X.Offset, Y = p.Y.Scale, YOff = p.Y.Offset }
                    if item.it.rec then
                        item.it.rec.pos, item.it.rec.size, item.it.rec.alpha = posT, item.size, item.alpha
                    else
                        Settings[item.it.key] = posT
                        if type(Settings.HudLook) ~= "table" then Settings.HudLook = {} end
                        Settings.HudLook[item.it.name] = { size = item.size, alpha = item.alpha }
                    end
                end
                item.real.Visible = item.wasVisible
                item.prox:Destroy()
            end
            if save and PhSkin.KeepAllOnScreen then
                PhSkin.KeepAllOnScreen(false)
                for _, item in ipairs(items) do
                    local p = item.real.Position
                    local posT = { X = p.X.Scale, XOff = p.X.Offset, Y = p.Y.Scale, YOff = p.Y.Offset }
                    if item.it.rec then item.it.rec.pos = posT else Settings[item.it.key] = posT end
                end
            end
            tool:Destroy()
            if main and mainWas then main.Visible = true end
            hudActive = false
            if save then saveSettings(); notify("HUD layout saved ✓", true) else notify("HUD layout unchanged", nil) end
        end
        PhSkin.Tap(doneB, function() close(true) end)
        PhSkin.Tap(cancelB, function() close(false) end)
        PhSkin.Tap(resetB, function()
            for _, item in ipairs(items) do
                item.prox.Position = item.it.def
                item.size, item.alpha = 48, 0
                paint(item)
            end
            refreshTool()
        end)
        refreshTool()
    end

    local customBtns, customKey = {}, {}

    local function hudList()
        if type(Settings.CmdHudButtons) ~= "table" then Settings.CmdHudButtons = {} end
        return Settings.CmdHudButtons
    end
    local function defPosOf(i) return UDim2.new(0.88, 0, 0.12 + ((i - 1) % 7) * 0.1, 0) end
    local function posKey(p) return p.X.Scale .. "|" .. p.X.Offset .. "|" .. p.Y.Scale .. "|" .. p.Y.Offset end

    local function autoLabel(line)
        local plain = trim(gsub(line, "^[/;]", ""))
        local first = match(plain, "^(%S+)") or "?"
        local lab = upper(sub(first, 1, 4))
        if find(plain, "%s[%+&]+%s") then lab = sub(lab, 1, 3) .. "+" end
        return lab
    end

    local function createCustomBtn(rec, index)
        local gui = ctxRef.ScreenGui
        if not gui then return end
        local old = customBtns[rec.id]
        if old then pcall(function() old:Destroy() end) end
        local pos = type(rec.pos) == "table" and UDim2.new(rec.pos.X, rec.pos.XOff, rec.pos.Y, rec.pos.YOff) or defPosOf(index)
        local btn = mk("TextButton", {
            Name = "CustomHud_" .. tostring(rec.id), Size = UDim2.new(0, 48, 0, 48), Position = pos,
            BackgroundColor3 = Theme.MainBg, Text = rec.label, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold,
            TextSize = 12, TextScaled = true, Draggable = true, ZIndex = 998,
        }, gui)
        mk("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 6 }, btn)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, btn)
        corner(btn, 24)
        stroke(btn, Theme.Accent, 2)
        applyLook(btn, tonumber(rec.size) or 48, tonumber(rec.alpha) or 0)
        local downPos
        btn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                downPos = btn.AbsolutePosition
            end
        end)
        PhSkin.Tap(btn, function()
            if downPos and (btn.AbsolutePosition - downPos).Magnitude > 6 then return end
            btn.BackgroundColor3, btn.TextColor3 = Theme.Accent, Theme.MainBg
            task.delay(0.18, function()
                if btn.Parent then btn.BackgroundColor3, btn.TextColor3 = Theme.MainBg, Theme.Accent end
            end)
            local ok, msg = M.exec(rec.line)
            if not ok then notify(tostring(msg), false) end
        end)
        customBtns[rec.id] = btn
        customKey[rec.id] = posKey(btn.Position)
        return btn
    end

    function M.buildCustomHud()
        for id, b in pairs(customBtns) do pcall(function() b:Destroy() end); customBtns[id] = nil end
        for i, rec in ipairs(hudList()) do
            if type(rec) == "table" and rec.label and rec.line then createCustomBtn(rec, i) end
        end
    end

    function M.saveCustomPos()
        local changed = false
        for _, rec in ipairs(hudList()) do
            local b = customBtns[rec.id]
            if b and b.Parent then
                local k = posKey(b.Position)
                if customKey[rec.id] ~= k then
                    customKey[rec.id] = k
                    local p = b.Position
                    rec.pos = { X = p.X.Scale, XOff = p.X.Offset, Y = p.Y.Scale, YOff = p.Y.Offset }
                    changed = true
                end
            end
        end
        if changed then saveSettings() end
    end

    function M.hudItems()
        local list = {}
        for _, it in ipairs(HUD_ITEMS) do list[#list + 1] = it end
        for i, rec in ipairs(hudList()) do
            if customBtns[rec.id] then list[#list + 1] = { name = "CustomHud_" .. tostring(rec.id), rec = rec, def = defPosOf(i) } end
        end
        return list
    end

    function M.addHudButton(label, line)
        line = trim(gsub(tostring(line or ""), "^[/;]", ""))
        local ok, err = M.validate(line)
        if not ok then notify(err, false); return false, err end
        local list = hudList()
        local cut = label ~= nil and #trim(label) > 8
        label = (label and trim(label) ~= "") and sub(trim(label), 1, 8) or autoLabel(line)
        for _, old in ipairs(list) do
            if lower(old.label) == lower(label) then
                old.line = line
                saveSettings()
                notify("HUD button '" .. old.label .. "' updated", true)
                return true, "HUD button [" .. old.label .. "] updated  →  " .. line
            end
        end
        if #list >= 12 then return false, "HUD button limit reached (12).  Remove one:  hudbtn remove <label>" end
        local id = (tonumber(Settings.CmdHudNext) or 0) + 1
        Settings.CmdHudNext = id
        local rec = { id = id, label = label, line = line }
        list[#list + 1] = rec
        saveSettings()
        createCustomBtn(rec, #list)
        notify("HUD button '" .. label .. "' added", true)
        return true, "HUD button [" .. label .. "] added  →  " .. line .. (cut and "     (label shortened to 8 letters)" or "     (drag it, or use the HUD Layout Editor)")
    end

    function M.removeHudButton(arg)
        arg = lower(tostring(arg or ""))
        local list = hudList()
        if arg == "" then return false, "Usage:  hudbtn remove <label>   (or  hudbtn clear)" end
        local removed = 0
        for i = #list, 1, -1 do
            local rec = list[i]
            if arg == "all" or lower(rec.label) == arg or tostring(rec.id) == arg then
                local b = customBtns[rec.id]
                if b then pcall(function() b:Destroy() end) end
                customBtns[rec.id] = nil
                table.remove(list, i)
                removed = removed + 1
            end
        end
        if removed == 0 then return false, "No HUD button named '" .. arg .. "'" end
        saveSettings()
        local msg = removed .. " HUD button" .. (removed == 1 and "" or "s") .. " removed"
        notify(msg, true)
        return true, msg
    end

    function M.listHudButtons()
        local t = {}
        for _, rec in ipairs(hudList()) do t[#t + 1] = rec.label .. " (" .. rec.line .. ")" end
        local msg = (#t == 0) and "No HUD buttons yet.  Try:  hudbtn fly 80 + noclip" or ("HUD buttons:  " .. concat(t, "   "))
        notify(msg, nil)
        return true, msg
    end

    function M.Init(ctx)
        ctxRef = ctx
        local function guard(name, fn)
            local ok, err = pcall(fn)
            if not ok then pcall(warn, "[Phantom] " .. name .. " failed: " .. tostring(err)) end
        end

        guard("settings controls", function()
            local sf = ctx.SettingsFrame
            if not sf then return end
            createButton(sf, "⌨️ Open Command Bar", "Type commands like  fly 80,  tp john,  noclip  (round >_ button).  PC: press ;  (change it with  hotkey F2)", Theme.Accent, function() M.open() end)
            createButton(sf, "🎛️ HUD Layout Editor", "Drag, resize and fade your on-screen buttons. Saved automatically.", Theme.Accent, function() M.openHud() end)

            createToggleSwitch(sf, "⌨️ Show Command Button", "Show the round >_ button on screen. Off by default.", function(s)
                M.wantBtn = s and true or false
                if cmdBtn then cmdBtn.Visible = M.wantBtn end
            end)

            local chatSw = createToggleSwitch(sf, M.CHAT_KEY, "Type /fly 5 (or ;fly 5) in the Roblox chat to run a command. Only your own messages work, everyone still sees the text.", function(s)
                M.chatOn = s and true or false
            end)
            if Settings[M.CHAT_KEY] == nil and chatSw and chatSw.SetState then pcall(chatSw.SetState, chatSw, true) end
            _RegFeature("💬 Chat Commands", "Run commands by typing /fly 5 in the Roblox chat", sf)
            _RegFeature("⌨️ Command Bar", "Type commands like fly 80, tp john, noclip off (round >_ button)", sf)
            _RegFeature("🎛️ HUD Layout Editor", "Move, resize and fade your on-screen buttons", sf)
            createButton(sf, "🎓 Show Tutorial", "Replay the quick tour of Phantom's main features.", Theme.Accent, function() M.tutorial(1) end)
            _RegFeature("🎓 Show Tutorial", "Replay the quick tour of the main features", sf)
        end)

        guard("build commands", function()
            M.build()
        end)

        guard("command panel", function() M.buildUI() end)
        guard("chat commands", function() M.hookChat(); M.hookChatSuggest() end)
        guard("tutorial", function() M.scheduleTutorial() end)
        guard("custom hud buttons", function() M.buildCustomHud() end)
        guard("hud looks", function() M.applyAllLooks() end)
    end

    return M
end)()
