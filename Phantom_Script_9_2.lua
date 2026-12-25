if not getgenv then getgenv = function() return _G end end
local Phantom_Auth = getgenv().Phantom_Auth
local Phantom_Key = getgenv().Phantom_Key

getgenv().Phantom_Auth    = nil
getgenv().Phantom_Key     = nil
getgenv().Phantom_IsLoading = false
getgenv().Phantom_ScriptReady = false
getgenv().Phantom_UIReady = false

if not (function()
    local StarterGui  = game:GetService("StarterGui")
    local HttpService = game:GetService("HttpService")

    local function notify(title, text)
        pcall(function()
            StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 10 })
        end)
    end
    local function bypass()
        notify("⚠️ Security Alert", "Direct execution blocked! Please use the Key System.")
        game.Players.LocalPlayer:Kick("Phantom: Bypass Detected. Please use the official Key System.")
        return false
    end

    local genv = getgenv()
    local code = genv.Phantom_Code
    local sharedHwid = genv.Phantom_HWID
    genv.Phantom_Code = nil
    genv.Phantom_HWID = nil
    if type(Phantom_Key) ~= "string" then

        return bypass()
    end
    if type(code) ~= "string" then

        notify("⚠️ Phantom", "Your Key System is outdated. Re-execute the official loader to get the latest one.")
        return false
    end

    local hwid
    if type(sharedHwid) == "string" and sharedHwid ~= "" then
        hwid = sharedHwid
    else
        local okH, h = pcall(gethwid)
        if okH and h and h ~= "" then
            hwid = tostring(h)
        else
            hwid = (tostring(game:GetService("RbxAnalyticsService"):GetClientId()):gsub("-", ""))
        end
    end

    local reqFn
    for _, getter in ipairs({
        function() return request end,
        function() return http_request end,
        function() return http and http.request end,
        function() return syn and syn.request end,
        function() return fluxus and fluxus.request end,
        function() return genv.request end,
    }) do
        local ok, fn = pcall(getter)
        if ok and type(fn) == "function" then reqFn = fn break end
    end
    if not reqFn then
        notify("⚠️ Phantom", "Your executor does not support HTTP requests.")
        return false
    end

    local body = HttpService:JSONEncode({ Key = Phantom_Key, HWID = hwid, Code = code })
    local lastErr
    for attempt = 1, 4 do
        local ok, res = pcall(reqFn, {
            Url     = "https://phantom-script.vercel.app/api/auth/confirm",
            Method  = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body    = body,
        })
        if ok and type(res) == "table" and type(res.Body) == "string" then
            local dOk, d = pcall(HttpService.JSONDecode, HttpService, res.Body)
            if dOk and type(d) == "table" then
                if d.ok == true then return true end
                if d.bypass == true then return bypass() end

                if res.StatusCode == 403 and type(d.error) == "string" then
                    notify("⚠️ Phantom", d.error)
                    return false
                end
                lastErr = d.error
            end
        end

        if attempt < 4 then task.wait(attempt) end
    end

    notify("⚠️ Phantom", "Verification failed. Check your connection and re-execute.")
    return false
end)() then
    return
end

getgenv().Phantom_ScriptReady = true

local RestrictedPlaceIds = {
    [99567941238278] = true, [100117331123089] = true, [2753915549] = true,
    [109983668079237] = true, [96342491571673] = true, [83645629621104] = true,
    [136764190843219] = true, [11379739543] = true, [139766023909499] = true,
    [91046261736871] = true, [98502499119821] = true, [18649596490] = true,
    [139576168444589] = true, [104818261591360] = true, [5373028495] = true
}

if RestrictedPlaceIds[game.PlaceId] then
    game:GetService("StarterGui"):SetCore("SendNotification", { Title = "⚠️ Execution Blocked", Text = "If You Use This Script In This Game, Your Account Will Be Banned!", Duration = 10 })
    return
end

local Player = game.Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local UserInputService, RunService, TweenService, TeleportService, VirtualUser, HttpService, GuiService, Lighting, MarketplaceService, ReplicatedStorage, TextChatService, PathfindingService = game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("TweenService"), game:GetService("TeleportService"), game:GetService("VirtualUser"), game:GetService("HttpService"), game:GetService("GuiService"), game:GetService("Lighting"), game:GetService("MarketplaceService"), game:GetService("ReplicatedStorage"), game:GetService("TextChatService"), game:GetService("PathfindingService")

local EXECUTION_WEBHOOK = "https://phantom-proxy-w.emdadul-byte.workers.dev/exec"
local FEEDBACK_WEBHOOK  = "https://phantom-proxy-w.emdadul-byte.workers.dev/feedback"
local BAN_WEBHOOK       = "https://phantom-proxy-w.emdadul-byte.workers.dev/ban"
local CRASH_WEBHOOK     = "https://phantom-proxy-w.emdadul-byte.workers.dev/crash"
local COUNTER_API = "https://api.counterapi.dev/v1/phantom_execute_counter/visits/up"
local function getHttpRequest()
    return (syn and syn.request)
        or (http and http.request)
        or (type(http_request) == "function" and http_request)
        or (fluxus and fluxus.request)
        or (type(request) == "function" and request)
        or (krnl and krnl.request)
        or (type(KRNL_LOADED) ~= "nil" and type(request) == "function" and request)
        or nil
end

local FOLDER_NAME = "Phantom"
local POSITIONS_FILE = FOLDER_NAME .. "/Positions.json"

local function getExecutorName()
    if identifyexecutor then return identifyexecutor() elseif getexecutorname then return getexecutorname() elseif syn then return "Synapse X" elseif secure_load then return "Sentinel" elseif is_sirhurt_closure then return "Sirhurt" elseif pebc_execute then return "ProtoSmasher" elseif KRNL_LOADED then return "KRNL" elseif fluxus then return "Fluxus" else return "Unknown Executor" end
end

local function getGlobalExecutionsAsync(onResult)
    task.spawn(function()
        local count = "N/A"
        local success, response = pcall(function() return game:HttpGet(COUNTER_API) end)
        if success and response and response ~= "" then
            local decOk, data = pcall(HttpService.JSONDecode, HttpService, response)
            if decOk and type(data) == "table" then
                count = data.count and tostring(data.count)
                     or (data.value and tostring(data.value))
                     or "N/A"
            end
        end
        if onResult then onResult(count) end
    end)
end

local function getUserExecutionCount()
    local filePath, count = FOLDER_NAME .. "/UserStats.json", 0
    if not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end
    if isfile(filePath) then pcall(function() count = HttpService:JSONDecode(readfile(filePath)).Executes or 0 end) end
    count = count + 1
    pcall(function() writefile(filePath, HttpService:JSONEncode({["Executes"] = count, ["LastExecute"] = tostring(os.date("%x %X"))})) end)
    return count
end

local function getStoredExecutionCount()
    local filePath, count = FOLDER_NAME .. "/UserStats.json", 0
    if isfile(filePath) then pcall(function() count = HttpService:JSONDecode(readfile(filePath)).Executes or 0 end) end
    return count
end

local function sendWebhook(userCount)
    if not EXECUTION_WEBHOOK or EXECUTION_WEBHOOK == "" then return end
    task.spawn(function()
        local globalCount = "N/A"
        local cOk, cRes = pcall(function() return game:HttpGet(COUNTER_API) end)
        if cOk and cRes and cRes ~= "" then
            local dOk, d = pcall(HttpService.JSONDecode, HttpService, cRes)
            if dOk and type(d) == "table" then
                globalCount = d.count and tostring(d.count)
                           or (d.value and tostring(d.value))
                           or "N/A"
            end
        end

        local GameName = "Unknown Game"
        pcall(function() GameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

        local data = { ["content"] = "", ["embeds"] = {{ ["title"] = "🚀 Phantom Ultimate 9.2 Executed!", ["description"] = "A user has successfully executed the script.", ["color"] = 65535, ["fields"] = { {["name"] = "User", ["value"] = Player.Name .. " ("..Player.DisplayName..")", ["inline"] = true}, {["name"] = "🆔 User ID", ["value"] = tostring(Player.UserId), ["inline"] = true}, {["name"] = "💻 Executor", ["value"] = "**" .. getExecutorName() .. "**", ["inline"] = true}, {["name"] = "👤 User Executes", ["value"] = "**" .. tostring(userCount) .. " times**", ["inline"] = true}, {["name"] = "🌍 Total Executes", ["value"] = globalCount, ["inline"] = true}, {["name"] = "🎮 Game Name", ["value"] = GameName, ["inline"] = false}, {["name"] = "🎫 Job ID", ["value"] = "```" .. tostring(game.JobId) .. "```", ["inline"] = false} }, ["footer"] = {["text"] = "Phantom Ultimate 9.2 Logger | " .. os.date("%X")} }} }
        local httpRequest = getHttpRequest()
        if httpRequest then pcall(function() httpRequest({ Url = EXECUTION_WEBHOOK, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode(data) }) end) end
    end)
end

local function sendFeedback(msg)
    if not FEEDBACK_WEBHOOK or FEEDBACK_WEBHOOK == "" then return end
    task.spawn(function()
        local GameName = "Unknown Game"
        pcall(function() GameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)
        local data = { ["content"] = "", ["embeds"] = {{ ["title"] = "💡 Phantom Ultimate 9.2 Feedback / Idea", ["description"] = "A user has submitted feedback.", ["color"] = 16776960, ["fields"] = { {["name"] = "👤 User", ["value"] = Player.Name .. " ("..Player.DisplayName..")", ["inline"] = true}, {["name"] = "💻 Executor", ["value"] = getExecutorName(), ["inline"] = true}, {["name"] = "🔢 User Executes", ["value"] = "**" .. tostring(getStoredExecutionCount()) .. " times**", ["inline"] = true}, {["name"] = "📝 Message", ["value"] = "```" .. msg .. "```", ["inline"] = false}, {["name"] = "🎮 Game Name", ["value"] = GameName, ["inline"] = true}, }, ["footer"] = {["text"] = "Phantom Ultimate 9.2 Feedback System | " .. os.date("%X")} }} }
        local httpRequest = getHttpRequest()
        if httpRequest then pcall(function() httpRequest({ Url = FEEDBACK_WEBHOOK, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode(data) }) end) end
    end)
end

local _crashLogFile   = FOLDER_NAME .. "/CrashLog.json"
local _crashHistory   = {}
local _crashLogLabel  = nil
local _crashCount     = 0

local function _loadCrashHistory()
    pcall(function()
        if not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end
        if isfile(_crashLogFile) then
            local decoded = HttpService:JSONDecode(readfile(_crashLogFile))
            if type(decoded) == "table" then
                _crashHistory = decoded
                _crashCount   = #_crashHistory
            end
        end
    end)
end
_loadCrashHistory()

local function _saveCrashHistory()
    pcall(function()
        while #_crashHistory > 25 do table.remove(_crashHistory, 1) end
        writefile(_crashLogFile, HttpService:JSONEncode(_crashHistory))
    end)
end

local _crashAntiSpam = { bySig = {}, lastGlobal = 0, sigCooldown = 30, globalCooldown = 3 }
local function _crashShouldSend(sig)
    local a, now = _crashAntiSpam, os.clock()
    if (now - a.lastGlobal) < a.globalCooldown then return false end
    local last = a.bySig[sig]
    if last and (now - last) < a.sigCooldown then return false end
    a.bySig[sig] = now
    a.lastGlobal = now
    return true
end

local function sendCrashReport(errorMsg, source, context)
    if not errorMsg then return end
    local sig = tostring(source or "") .. "|" .. tostring(errorMsg)
    if not _crashShouldSend(sig) then return end
    _crashCount = _crashCount + 1

    local timestamp = os.date("%x %X")
    local GameName  = "Unknown Game"
    pcall(function() GameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

    local entry = {
        n  = _crashCount,
        ts = timestamp,
        gm = GameName,
        er = tostring(errorMsg),
        sr = tostring(source or "Unknown"),
        cx = tostring(context or "—"),
        ex = getExecutorName()
    }
    table.insert(_crashHistory, entry)
    _saveCrashHistory()

    if _crashLogLabel and _crashLogLabel.Parent then
        _crashLogLabel.Text = "⚠️ " .. tostring(_crashCount) .. " crash(es) detected this session"
    end

    pcall(function()
        if type(SendNotification) == "function" then
            SendNotification("⚠️ Script Error Detected (#" .. _crashCount .. ") — Logged!", Theme and Theme.Red or Color3.fromRGB(255,75,75))
        else
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title    = "⚠️ Phantom Crash #" .. _crashCount,
                Text     = "Error logged. Check Discord crash channel.",
                Duration = 8
            })
        end
    end)

    task.spawn(function()
        if not CRASH_WEBHOOK or CRASH_WEBHOOK == "" or CRASH_WEBHOOK == "YOUR_CRASH_WEBHOOK_HERE" then return end

        local errShort     = string.sub(tostring(errorMsg),           1, 990)
        local sourceShort  = string.sub(tostring(source  or "Unknown"), 1, 200)
        local contextShort = string.sub(tostring(context or "—"),       1, 200)

        local body = HttpService:JSONEncode({
            ["username"] = "Phantom Crash Logger",
            ["embeds"] = {{
                ["title"]       = "🔴 Phantom 9.2 — Crash Detected",
                ["color"]       = 16711680,
                ["fields"] = {
                    { ["name"] = "👤 User",      ["value"] = Player.Name .. " (" .. Player.DisplayName .. ")", ["inline"] = true  },
                    { ["name"] = "🆔 User ID",   ["value"] = tostring(Player.UserId),                          ["inline"] = true  },
                    { ["name"] = "💻 Executor",  ["value"] = getExecutorName(),                                ["inline"] = true  },
                    { ["name"] = "🎮 Game",      ["value"] = GameName,                                         ["inline"] = true  },
                    { ["name"] = "📍 Place ID",  ["value"] = tostring(game.PlaceId),                           ["inline"] = true  },
                    { ["name"] = "🔢 Crash #",   ["value"] = tostring(_crashCount),                            ["inline"] = true  },
                    { ["name"] = "📂 Source",    ["value"] = "```\n" .. sourceShort  .. "\n```",               ["inline"] = false },
                    { ["name"] = "🔍 Context",   ["value"] = "```\n" .. contextShort .. "\n```",               ["inline"] = false },
                    { ["name"] = "❌ Error",     ["value"] = "```\n" .. errShort     .. "\n```",               ["inline"] = false },
                },
                ["footer"] = { ["text"] = "Phantom Ultimate 9.2 | " .. timestamp }
            }}
        })

        local httpRequest = getHttpRequest()
        if httpRequest then
            local ok, err = pcall(function()
                httpRequest({
                    Url     = CRASH_WEBHOOK,
                    Method  = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body    = body
                })
            end)
            if not ok then
                pcall(function()
                    game:HttpPost(CRASH_WEBHOOK, body, "application/json")
                end)
            end
        else
            pcall(function()
                game:HttpPost(CRASH_WEBHOOK, body, "application/json")
            end)
        end
    end)
end

local function PhantomProtectedCall(context, fn, ...)
    local ok, err = xpcall(fn, function(e)
        return debug and debug.traceback and debug.traceback(e, 2) or e
    end, ...)
    if not ok then
        sendCrashReport(err, "PhantomProtectedCall", context)
    end
    return ok, err
end

do











    if _G.PhantomErrConn then pcall(function() _G.PhantomErrConn:Disconnect() end); _G.PhantomErrConn = nil end





    if _G.PhantomLogConn then pcall(function() _G.PhantomLogConn:Disconnect() end); _G.PhantomLogConn = nil end
    -- Uncaught errors are reported ONLY when they come from Phantom's own code.
    pcall(function()
        local src = debug.info(1, "s")
        if type(src) ~= "string" then return end
        local name = string.match(src, '^%[string "(.*)"%]$') or src
        name = string.gsub(name, "^[=@]", "")
        if #name < 8 then return end   -- no unique chunk name: scripts cannot be told apart, so send nothing
        _G.PhantomErrConn = game:GetService("ScriptContext").Error:Connect(function(message, trace)
            local text = tostring(message) .. "\n" .. tostring(trace)
            if string.find(text, name, 1, true) or string.find(text, "PhantomSkinUI", 1, true) then
                sendCrashReport(tostring(message), "Phantom Runtime Error", tostring(trace))
            end
        end)
    end)
    pcall(function()
        local LogService = game:GetService("LogService")
        _G.PhantomLogConn = LogService.MessageOut:Connect(function(message, messageType)
            if messageType ~= Enum.MessageType.MessageError and messageType ~= Enum.MessageType.MessageWarning then return end
            local msgStr = tostring(message)
            if string.sub(msgStr, 1, 9) ~= "[Phantom]" then return end
            sendCrashReport(msgStr, "Logged Warning ([Phantom] tag)", messageType == Enum.MessageType.MessageError and "LogService: error" or "LogService: warning")
        end)
    end)
end

if _G.PhantomBanConn then pcall(function() _G.PhantomBanConn:Disconnect() end); _G.PhantomBanConn = nil end
_G.PhantomBanConn = game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
    if not (msg and msg ~= "" and BAN_WEBHOOK ~= "" and BAN_WEBHOOK ~= "Your_Ban_Discord_Web") then return end
    local GameName = "Unknown Game"
    pcall(function() GameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
    local P = game.Players.LocalPlayer
    local data = {["content"]="",["embeds"]={{["title"]="🚨 Player Kicked / Disconnected",["description"]="A player has been kicked out of the game.",["color"]=16711680,["fields"]={{["name"]="📛 Display Name",["value"]=P.DisplayName,["inline"]=true},{["name"]="👤 Username",["value"]="@"..P.Name,["inline"]=true},{["name"]="🆔 User ID",["value"]=tostring(P.UserId),["inline"]=true},{["name"]="🎮 Game Name",["value"]=GameName,["inline"]=true},{["name"]="📍 Place ID",["value"]=tostring(game.PlaceId),["inline"]=true},{["name"]="💻 Executor",["value"]=getExecutorName(),["inline"]=true},{["name"]="📝 Reason",["value"]="```\n"..msg.."\n```",["inline"]=false}},["footer"]={["text"]="Phantom Ultimate Logger | "..os.date("%X")}}}}
    local httpRequest = getHttpRequest()
    if httpRequest then pcall(function() httpRequest({Url=BAN_WEBHOOK,Method="POST",Headers={["Content-Type"]="application/json"},Body=game:GetService("HttpService"):JSONEncode(data)}) end) end
end)

local FILE_NAME, FULL_PATH = "Settings.json", FOLDER_NAME .. "/Settings.json"

if _G.DefaultWalkSpeed == nil then
    _G.DefaultWalkSpeed = 16
    task.spawn(function()
        local char = Player.Character or Player.CharacterAdded:Wait()
        local hum = char:WaitForChild("Humanoid", 10)
        if hum then _G.DefaultWalkSpeed, _G.DefaultJumpPower = hum.WalkSpeed, hum.JumpPower end
    end)
end
if _G.DefaultJumpPower == nil then _G.DefaultJumpPower = 50 end
if _G.OriginalAmbient == nil then _G.OriginalAmbient, _G.OriginalBrightness, _G.OriginalClockTime, _G.OriginalFogStart, _G.OriginalFogEnd, _G.OriginalMaxZoom, _G.OriginalGravity = Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime, Lighting.FogStart, Lighting.FogEnd, Player.CameraMaxZoomDistance, workspace.Gravity end
if _G.Phantom_AntiFling == nil then _G.Phantom_AntiFling = false end

local Settings, PositionsData = {}, {}
Settings.MenuKey = "RightControl"
Settings.FlightSpeed, Settings.WalkSpeed, Settings.JumpPower = 3, 16, 50
Settings.CurrentTheme = "Phantom Ultimate 8.8"

local c = Color3.fromRGB
local Themes = {
    ["Phantom Ultimate 8.8"] = { MainBg = c(12,12,16), SidebarBg = c(18,18,24), ContentBg = c(23,23,30), Accent = c(0,220,255), TextPrimary = c(245,245,245), TextSecondary = c(160,160,180), Outline = c(40,40,58), ItemHover = c(32,32,44), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    ["Phantom Ultimate 5.0"] = { MainBg = c(12,12,16), SidebarBg = c(18,18,24), ContentBg = c(23,23,30), Accent = c(0,220,255), TextPrimary = c(245,245,245), TextSecondary = c(160,160,180), Outline = c(40,40,58), ItemHover = c(32,32,44), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Cyan = { MainBg = c(20,20,20), SidebarBg = c(25,25,30), ContentBg = c(32,32,36), Accent = c(0,160,255), TextPrimary = c(245,245,245), TextSecondary = c(180,180,180), Outline = c(50,50,60), ItemHover = c(40,40,50), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Red = { MainBg = c(20,20,20), SidebarBg = c(30,25,25), ContentBg = c(36,32,32), Accent = c(255,60,60), TextPrimary = c(255,245,245), TextSecondary = c(180,150,150), Outline = c(60,50,50), ItemHover = c(50,40,40), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Green = { MainBg = c(20,20,20), SidebarBg = c(25,30,25), ContentBg = c(32,36,32), Accent = c(60,255,100), TextPrimary = c(245,255,245), TextSecondary = c(150,180,150), Outline = c(50,60,50), ItemHover = c(40,50,40), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Purple = { MainBg = c(20,20,20), SidebarBg = c(28,25,30), ContentBg = c(34,32,36), Accent = c(170,0,255), TextPrimary = c(250,245,255), TextSecondary = c(170,160,180), Outline = c(55,50,60), ItemHover = c(45,40,50), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Orange = { MainBg = c(20,20,20), SidebarBg = c(30,28,25), ContentBg = c(36,34,32), Accent = c(255,140,0), TextPrimary = c(255,250,245), TextSecondary = c(180,170,160), Outline = c(60,55,50), ItemHover = c(50,45,40), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Midnight = { MainBg = c(10,10,15), SidebarBg = c(15,15,20), ContentBg = c(20,20,25), Accent = c(100,100,255), TextPrimary = c(200,200,255), TextSecondary = c(120,120,160), Outline = c(30,30,50), ItemHover = c(25,25,40), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Synapse = { MainBg = c(40,40,40), SidebarBg = c(50,50,50), ContentBg = c(45,45,45), Accent = c(255,255,255), TextPrimary = c(255,255,255), TextSecondary = c(200,200,200), Outline = c(70,70,70), ItemHover = c(60,60,60), Red = c(255,75,75), Green = c(75,255,120), Yellow = c(255,200,50) },
    Gold = { MainBg = c(25,25,25), SidebarBg = c(30,30,30), ContentBg = c(35,35,35), Accent = c(255,215,0), TextPrimary = c(255,255,240), TextSecondary = c(189,183,107), Outline = c(70,65,50), ItemHover = c(50,50,40), Red = c(255,80,80), Green = c(80,255,80), Yellow = c(255,215,0) },
    Toxic = { MainBg = c(10,15,10), SidebarBg = c(15,20,15), ContentBg = c(20,25,20), Accent = c(124,252,0), TextPrimary = c(200,255,200), TextSecondary = c(100,150,100), Outline = c(30,50,30), ItemHover = c(25,35,25), Red = c(255,50,50), Green = c(50,255,50), Yellow = c(255,255,50) },
    CottonCandy = { MainBg = c(255,240,245), SidebarBg = c(255,228,225), ContentBg = c(240,248,255), Accent = c(255,105,180), TextPrimary = c(70,70,90), TextSecondary = c(100,100,120), Outline = c(200,200,220), ItemHover = c(230,230,250), Red = c(255,100,100), Green = c(100,200,100), Yellow = c(255,200,100) },
    Ocean = { MainBg = c(10,25,40), SidebarBg = c(15,35,55), ContentBg = c(20,45,70), Accent = c(0,190,255), TextPrimary = c(220,240,255), TextSecondary = c(100,140,170), Outline = c(30,60,90), ItemHover = c(25,55,85), Red = c(255,80,80), Green = c(80,255,150), Yellow = c(255,220,80) },
    Vaporwave = { MainBg = c(20,10,30), SidebarBg = c(30,15,40), ContentBg = c(40,20,50), Accent = c(255,0,255), TextPrimary = c(0,255,255), TextSecondary = c(255,150,255), Outline = c(60,30,80), ItemHover = c(50,25,60), Red = c(255,50,100), Green = c(50,255,150), Yellow = c(255,255,100) },
    Dracula = { MainBg = c(40,42,54), SidebarBg = c(68,71,90), ContentBg = c(56,58,89), Accent = c(255,121,198), TextPrimary = c(248,248,242), TextSecondary = c(98,114,164), Outline = c(98,114,164), ItemHover = c(80,80,100), Red = c(255,85,85), Green = c(80,250,123), Yellow = c(241,250,140) }
}

local function saveSettings() pcall(function() if not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end writefile(FULL_PATH, HttpService:JSONEncode(Settings)) end) end
local function loadSettings() pcall(function() if isfile(FULL_PATH) then for k, v in pairs(HttpService:JSONDecode(readfile(FULL_PATH))) do Settings[k] = v end end end) end
local function savePositions() pcall(function() if not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end writefile(POSITIONS_FILE, HttpService:JSONEncode(PositionsData)) end) end
local function loadPositions() pcall(function() PositionsData = isfile(POSITIONS_FILE) and HttpService:JSONDecode(readfile(POSITIONS_FILE)) or {} end) end

loadSettings()
loadPositions()
if type(Settings.Keybinds) ~= "table" then Settings.Keybinds = {} end
local _validMenuKeys={RightControl=true,RightShift=true,Insert=true,F1=true,F2=true,F3=true,F4=true}
if not _validMenuKeys[Settings.MenuKey] then Settings.MenuKey="RightControl" end

local Theme = Themes[Settings.CurrentTheme] or Themes["Phantom Ultimate 8.8"]

local PhSkin = { Active = nil, ActiveName = nil, Fallback = nil, Cache = {}, Blocked = {}, LastError = "", Default = "Classic" }

-- A button only clicks if the finger never travelled more than a few pixels during that press,
-- even when it swipes around and comes back to the same button before lifting.
function PhSkin.Tap(btn, fn)
    local press
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if press and press.done then press = nil end
            return
        end
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        if press and press.input == input then return end
        if press and press.stop then press.stop() end
        local p = { input = input, moved = false, done = false }
        press = p
        local x, y = input.Position.X, input.Position.Y
        local c1, c2
        p.stop = function()
            if c1 then c1:Disconnect() c1 = nil end
            if c2 then c2:Disconnect() c2 = nil end
        end
        local function track()
            local dx, dy = input.Position.X - x, input.Position.Y - y
            if dx * dx + dy * dy > 144 then p.moved = true end
            local state = input.UserInputState
            if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                p.done = true
                p.stop()
            end
        end
        c1 = input.Changed:Connect(track)
        c2 = game:GetService("UserInputService").InputChanged:Connect(function(i)
            if i == input then track() end
        end)
    end)
    return btn.MouseButton1Click:Connect(function(...)
        if press and press.moved then return end
        if fn then fn(...) end
    end)
end


PhSkin.Order = { "Classic", "Folio", "Ember" }
PhSkin.Registry = {
    Classic = { File = "Phantom_UI_1.lua", Next = "Folio" },
    Folio   = { File = "Phantom_UI_2.lua", Next = "Ember" },
    Ember   = { File = "Phantom_UI_3.lua", Next = "Classic" },
}
PhSkin.Repo = "https://raw.githubusercontent.com/Emdadul01/Phantom-Script/"
PhSkin.Required = {
    "MakeTheme", "Mount", "createLayout", "createSectionHeader", "createToggleSwitch",
    "createSlider", "createButton", "createTextBox", "createConfirmation", "SendNotification",
}

do
    local TS = game:GetService("TweenService")
    local KEY = "✨ UI Animations"
    local A = { Key = KEY }
    PhSkin.Anim = A
    local Q, DIR = Enum.EasingStyle, Enum.EasingDirection
    local weak = { __mode = "k" }
    local anchors, runs = setmetatable({}, weak), setmetatable({}, weak)

    function A.on() return Settings[KEY] ~= false end

    function A.tween(o, dur, props, style, dir, delay)
        if not o or not o.Parent then return nil end
        if not A.on() then
            for k, v in pairs(props) do pcall(function() o[k] = v end) end
            return nil
        end
        local t = TS:Create(o, TweenInfo.new(dur, style or Q.Quint, dir or DIR.Out, 0, false, delay or 0), props)
        t:Play()
        return t
    end

    local function scaler(o, name)
        local sc = o:FindFirstChild(name)
        if not sc then
            sc = Instance.new("UIScale")
            sc.Name = name
            sc.Parent = o
        end
        return sc
    end

    function A.popIn(f)
        if not A.on() or not f or not f.Parent then return end
        local base = anchors[f] or f.Position
        anchors[f] = base
        f.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 18)
        TS:Create(f, TweenInfo.new(0.32, Q.Quint, DIR.Out), { Position = base }):Play()
        task.delay(0.36, function()
            if anchors[f] == base then anchors[f] = nil end
        end)
    end

    function A.popOut(f, done)
        if not f then return end
        if not A.on() then
            f.Visible = false
            if done then done() end
            return
        end
        local base = anchors[f] or f.Position
        anchors[f] = base
        TS:Create(f, TweenInfo.new(0.16, Q.Quad, DIR.In), {
            Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 14),
        }):Play()
        task.delay(0.18, function()
            anchors[f] = nil
            if not f.Parent then return end
            f.Visible = false
            f.Position = base
            if done then done() end
        end)
    end

    function A.watchOpen(f, onOpen)
        f:GetPropertyChangedSignal("Visible"):Connect(function()
            if f.Visible then
                A.popIn(f)
                if onOpen then task.defer(onOpen) end
            end
        end)
    end

    function A.scaleIn(o, from, dur)
        if not A.on() or not o then return end
        dur = dur or 0.3
        local sc = scaler(o, "PhScaleIn")
        sc.Scale = from or 0.85
        TS:Create(sc, TweenInfo.new(dur, Q.Back, DIR.Out), { Scale = 1 }):Play()
        task.delay(dur + 0.05, function()
            if sc.Parent then sc:Destroy() end
        end)
    end

    local function collect(row, out)
        local function grab(o)
            local rec
            if o:IsA("GuiObject") then
                if o.BackgroundTransparency < 1 then
                    rec = { o = o, p = { BackgroundTransparency = o.BackgroundTransparency } }
                end
                if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                    if o.TextTransparency < 1 then
                        rec = rec or { o = o, p = {} }
                        rec.p.TextTransparency = o.TextTransparency
                    end
                end
            elseif o:IsA("UIStroke") then
                if o.Transparency < 1 then rec = { o = o, p = { Transparency = o.Transparency } } end
            end
            if rec then out[#out + 1] = rec end
        end
        grab(row)
        for _, d in ipairs(row:GetDescendants()) do grab(d) end
    end

    local function runRows(key, rows, step)
        if not A.on() then return end
        step = step or 0.03
        local prev = runs[key]
        if prev then
            for _, rec in ipairs(prev) do
                if rec.t then rec.t:Cancel() end
                if rec.o.Parent then
                    for k, v in pairs(rec.p) do pcall(function() rec.o[k] = v end) end
                end
            end
            runs[key] = nil
        end
        local recs, shown, used = {}, 0, 0
        local host = rows[1] and rows[1].Parent
        local budget = (host and host:IsA("GuiObject") and host.AbsoluteSize.Y > 0) and host.AbsoluteSize.Y or 320
        for _, row in ipairs(rows) do
            if row:IsA("GuiObject") and row.Visible then
                shown = shown + 1
                local mine = {}
                collect(row, mine)
                for _, rec in ipairs(mine) do
                    rec.i = shown
                    recs[#recs + 1] = rec
                end
                local h = row.Size.Y.Offset
                used = used + (h > 0 and h or 48) + 6
                if used >= budget or shown >= 8 then break end
            end
        end
        if #recs == 0 then return end
        runs[key] = recs
        for _, rec in ipairs(recs) do
            for k in pairs(rec.p) do pcall(function() rec.o[k] = 1 end) end
            rec.t = TS:Create(rec.o, TweenInfo.new(0.32, Q.Quint, DIR.Out, 0, false, (rec.i - 1) * step), rec.p)
            rec.t:Play()
        end
        task.delay(0.5 + 8 * step, function()
            if runs[key] == recs then runs[key] = nil end
        end)
    end

    function A.stagger(page, step)
        if page then runRows(page, page:GetChildren(), step) end
    end

    function A.staggerList(list, step)
        if list and list[1] then runRows(list, list, step) end
    end

    function A.ripple(host, input, color)
        if not A.on() or not host or not host.Parent then return end
        local ap, as = host.AbsolutePosition, host.AbsoluteSize
        if as.X <= 0 or as.Y <= 0 then return end
        local x, y = as.X / 2, as.Y / 2
        if input and input.Position then
            x, y = input.Position.X - ap.X, input.Position.Y - ap.Y
        end
        x, y = math.clamp(x, 0, as.X), math.clamp(y, 0, as.Y)
        host.ClipsDescendants = true
        local d = math.max(as.X, as.Y) * 2.1
        local dot = Instance.new("Frame")
        dot.Name = "PhRipple"
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.new(0, x, 0, y)
        dot.Size = UDim2.new(0, 0, 0, 0)
        dot.BackgroundColor3 = color or Color3.new(1, 1, 1)
        dot.BackgroundTransparency = 0.8
        dot.BorderSizePixel = 0
        dot.ZIndex = host.ZIndex + 1
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = dot
        dot.Parent = host
        TS:Create(dot, TweenInfo.new(0.55, Q.Quint, DIR.Out), { Size = UDim2.new(0, d, 0, d), BackgroundTransparency = 1 }):Play()
        task.delay(0.6, function()
            if dot.Parent then dot:Destroy() end
        end)
    end

    function A.bindRipple(host, color)
        if not host then return end
        local last
        host.InputBegan:Connect(function(input)
            local t = input.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                last = { Position = input.Position }
            end
        end)
        PhSkin.Tap(host, function() A.ripple(host, last, color) end)
    end

    function A.shimmer(g, period)
        if not A.on() or not g then return end
        g.Offset = Vector2.new(-1, 0)
        TS:Create(g, TweenInfo.new(period or 1.4, Q.Quad, DIR.InOut), { Offset = Vector2.new(1, 0) }):Play()
    end

    function A.breathe(o, props, period)
        if not A.on() or not o then return end
        TS:Create(o, TweenInfo.new(period or 1.6, Q.Sine, DIR.InOut, -1, true), props):Play()
    end

    function A.hoverScale(btn, up, down)
        if not btn or btn:FindFirstChild("PhHoverScale") then return end
        local sc = Instance.new("UIScale")
        sc.Name = "PhHoverScale"
        sc.Parent = btn
        local function to(v, dur, style)
            if A.on() then TS:Create(sc, TweenInfo.new(dur, style or Q.Quint, DIR.Out), { Scale = v }):Play() end
        end
        local function isPressInput(i)
            return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
        end
        btn.MouseEnter:Connect(function() to(up or 1.1, 0.18, Q.Back) end)
        btn.MouseLeave:Connect(function() to(1, 0.18) end)
        btn.InputBegan:Connect(function(i) if isPressInput(i) then to(down or 0.9, 0.08) end end)
        btn.InputEnded:Connect(function(i) if isPressInput(i) then to(1, 0.22, Q.Back) end end)
    end
end

function PhSkin.readLocal(fileName)
    local code
    pcall(function()
        local p = FOLDER_NAME .. "/" .. fileName
        if type(isfile) == "function" and isfile(p) then code = readfile(p) end
    end)
    return code
end

function PhSkin.saveLocal(fileName, code)
    pcall(function()
        if type(writefile) ~= "function" then return end
        if type(isfolder) == "function" and not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end
        writefile(FOLDER_NAME .. "/" .. fileName, code)
    end)
end

function PhSkin.compile(code)
    if type(loadstring) ~= "function" then return nil, "loadstring missing" end

    local patched = "local function __PhFont(n) local ok, f = pcall(function() return Enum.Font[n] end) if ok and f then return f end return Enum.Font.GothamBold end\n"
        .. (code:gsub("Enum%.Font%.(%w+)", '__PhFont("%1")'))
    local fn, cerr = loadstring(patched, "=PhantomSkinUI")
    if not fn then return nil, "compile: " .. tostring(cerr):sub(1, 90) end
    local ok, skin = pcall(fn)
    if not ok then return nil, "run: " .. tostring(skin):sub(1, 90) end
    if type(skin) ~= "table" then return nil, "UI file returned no table" end
    for _, fname in ipairs(PhSkin.Required) do
        if type(skin[fname]) ~= "function" then return nil, "UI file is missing " .. fname .. "()" end
    end
    return skin
end

function PhSkin.load(name)
    local entry = PhSkin.Registry[name]
    if not entry then PhSkin.LastError = "unknown UI style: " .. tostring(name); return nil end
    if PhSkin.Cache[name] then return PhSkin.Cache[name] end
    local errs = {}
    local stamp = "?t=" .. tostring(os.time())

    local urls = { PhSkin.Repo .. "main/" .. entry.File, PhSkin.Repo .. "refs/heads/main/" .. entry.File }
    for i, url in ipairs(urls) do
        local ok, res = pcall(function() return game:HttpGet(url .. stamp) end)
        if not ok then
            errs[#errs + 1] = "http" .. i .. ": " .. tostring(res):sub(1, 60)
        elseif type(res) ~= "string" or #res < 200 then
            errs[#errs + 1] = "http" .. i .. ": empty reply"
        elseif res:sub(1, 3) == "404" or res:find("^%s*<") then
            errs[#errs + 1] = "http" .. i .. ": not found (404/html page)"
        else
            local skin, cerr = PhSkin.compile(res)
            if skin then
                PhSkin.Cache[name] = skin
                PhSkin.saveLocal(entry.File, res)
                return skin
            end
            errs[#errs + 1] = "http" .. i .. ": " .. tostring(cerr)
        end
    end

    local names = { entry.File }
    for _, legacy in ipairs(entry.Legacy or {}) do names[#names + 1] = legacy end
    for _, fname in ipairs(names) do
        local code = PhSkin.readLocal(fname)
        if code and #code > 200 then
            local skin, cerr = PhSkin.compile(code)
            if skin then PhSkin.Cache[name] = skin; return skin end
            errs[#errs + 1] = "local " .. fname .. ": " .. tostring(cerr)
        end
    end
    PhSkin.LastError = table.concat(errs, " | ")
    return nil
end

function PhSkin.Pick()
    local hasConfig = true
    if type(isfile) == "function" then
        local ok, res = pcall(isfile, FULL_PATH)
        hasConfig = ok and res == true
    end
    if hasConfig and PhSkin.Registry[Settings.UIStyle] then return Settings.UIStyle end
    return PhSkin.Default
end

function PhSkin.Resolve()
    local first = PhSkin.Pick()
    local order, seen = {}, {}
    local function add(n)
        if n and not seen[n] and not PhSkin.Blocked[n] then seen[n] = true; order[#order + 1] = n end
    end
    add(first); add(PhSkin.Default)
    for _, n in ipairs(PhSkin.Order) do add(n) end
    local errs = {}
    for _, name in ipairs(order) do
        local skin = PhSkin.load(name)
        if skin then
            PhSkin.Fallback = (name ~= first) and { wanted = first, reason = errs[first] or PhSkin.Blocked[first] or "unavailable" } or nil
            return skin, name
        end
        errs[name] = PhSkin.LastError
    end
    local parts = {}
    for _, n in ipairs(PhSkin.Order) do
        if errs[n] or PhSkin.Blocked[n] then parts[#parts + 1] = n .. ": " .. tostring(errs[n] or PhSkin.Blocked[n]) end
    end
    PhSkin.LastError = table.concat(parts, " | ")
    return nil
end
local GUI_NAME = "Phantom_Ultimate_9.0_Rel_Invisible"

local function AddStroke(parent, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness, stroke.ApplyStrokeMode, stroke.Parent = color or Theme.Outline, thickness or 1, Enum.ApplyStrokeMode.Border, parent
    return stroke
end

local function SendNotification(text, color)
    if PhSkin.Active then return PhSkin.Active.SendNotification(text, color) end
end

local GLOBAL_TAGS_API = "https://phantom-chat-c1bec-default-rtdb.firebaseio.com/global_tags"
local CachedTags = {}
local GlobalTagsEnabled = false
local CurrentTagAnimation = "Falling Stars"

local CurrentTagStyle = "Dark Premium"

local function CreatePremiumTag(character, tagText, userName, animType, styleType)
    local head = character:WaitForChild("Head", 5)
    if not head then return end

    local player = game.Players:GetPlayerFromCharacter(character)
    local actualUserName = userName or (player and player.Name) or "Unknown"
    local animToUse = animType or CurrentTagAnimation
    local styleToUse = styleType or CurrentTagStyle

    local existing = head:FindFirstChild("PhantomPremiumTag")
    if existing then
        if existing:GetAttribute("TagText") == tagText and existing:GetAttribute("TagAnim") == animToUse and existing:GetAttribute("TagStyle") == styleToUse then
            return
        end
        existing:Destroy()
    end
    if not tagText or tagText == "" then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PhantomPremiumTag"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 140, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3.8, 0)
    billboard.AlwaysOnTop = true
    billboard:SetAttribute("TagText", tagText)
    billboard:SetAttribute("TagAnim", animToUse)
    billboard:SetAttribute("TagStyle", styleToUse)
    billboard.Parent = head

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(1, 0, 1, 0)
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = billboard

    local corner = Instance.new("UICorner")
    local stroke = Instance.new("UIStroke")
    local strokeGradient = Instance.new("UIGradient")

    if styleToUse == "Glassmorphism" then
        mainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        mainFrame.BackgroundTransparency = 0.85
        corner.CornerRadius = UDim.new(0, 8)
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Transparency = 0.5
        stroke.Parent = mainFrame
    elseif styleToUse == "Cyberpunk" then
        mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
        mainFrame.BackgroundTransparency = 0.2
        corner.CornerRadius = UDim.new(0, 0)
        stroke.Thickness = 2
        strokeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 60)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 0))
        })
        strokeGradient.Parent = stroke
        stroke.Parent = mainFrame
    elseif styleToUse == "Crimson Void" then
        mainFrame.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
        mainFrame.BackgroundTransparency = 0.3
        corner.CornerRadius = UDim.new(0, 4)
        stroke.Thickness = 1.5
        strokeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 0, 0))
        })
        strokeGradient.Parent = stroke
        stroke.Parent = mainFrame
    elseif styleToUse == "Neon Toxic" then
        mainFrame.BackgroundColor3 = Color3.fromRGB(10, 25, 10)
        mainFrame.BackgroundTransparency = 0.2
        corner.CornerRadius = UDim.new(0, 4)
        stroke.Thickness = 2
        strokeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 255, 50)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 255, 0))
        })
        strokeGradient.Parent = stroke
        stroke.Parent = mainFrame
    elseif styleToUse == "Royal Gold" then
        mainFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 5)
        mainFrame.BackgroundTransparency = 0.2
        corner.CornerRadius = UDim.new(0, 4)
        stroke.Thickness = 1.5
        strokeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(218, 165, 32))
        })
        strokeGradient.Parent = stroke
        stroke.Parent = mainFrame
    elseif styleToUse == "Holographic" then
        mainFrame.BackgroundColor3 = Color3.fromRGB(10, 30, 40)
        mainFrame.BackgroundTransparency = 0.4
        corner.CornerRadius = UDim.new(0, 8)
        stroke.Thickness = 1.5
        strokeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 150, 255))
        })
        strokeGradient.Parent = stroke
        stroke.Parent = mainFrame
    else
        mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
        mainFrame.BackgroundTransparency = 0.4
        corner.CornerRadius = UDim.new(0, 6)
        stroke.Thickness = 1.5
        strokeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 170)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 0, 255))
        })
        strokeGradient.Parent = stroke
        stroke.Parent = mainFrame
    end
    corner.Parent = mainFrame

    if animToUse == "Falling Stars" then
        task.spawn(function()
            while billboard.Parent do
                local star = Instance.new("Frame")
                star.Size = UDim2.new(0, 1, 0, math.random(3, 5))
                star.Position = UDim2.new(math.random() * 1, 0, 0, -10)
                star.BackgroundColor3 = Color3.fromRGB(255, 255, 200)
                star.BackgroundTransparency = 0.6
                star.BorderSizePixel = 0
                star.Parent = mainFrame

                local tween = TweenService:Create(star, TweenInfo.new(math.random(2, 4), Enum.EasingStyle.Linear), {
                    Position = UDim2.new(star.Position.X.Scale, 0, 1, 10),
                    BackgroundTransparency = 1
                })
                tween:Play()
                tween.Completed:Connect(function() star:Destroy() end)
                task.wait(math.random(2, 6) / 10)
            end
        end)
    elseif animToUse == "Bubbles" then
        task.spawn(function()
            while billboard.Parent do
                local bubble = Instance.new("Frame")
                local size = math.random(3, 5)
                bubble.Size = UDim2.new(0, size, 0, size)
                bubble.Position = UDim2.new(math.random() * 1, 0, 1, 5)
                bubble.BackgroundTransparency = 0.9
                bubble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

                local bStroke = Instance.new("UIStroke", bubble)
                bStroke.Thickness = 0.5
                bStroke.Color = Color3.fromRGB(255, 255, 255)
                bStroke.Transparency = 0.6

                Instance.new("UICorner", bubble).CornerRadius = UDim.new(1, 0)
                bubble.Parent = mainFrame

                local endX = bubble.Position.X.Scale + (math.random(-10, 10)/100)
                local tween = TweenService:Create(bubble, TweenInfo.new(math.random(3, 5), Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    Position = UDim2.new(endX, 0, 0, -10),
                    BackgroundTransparency = 1
                })
                tween:Play()
                tween.Completed:Connect(function() bubble:Destroy() end)
                task.wait(math.random(3, 8) / 10)
            end
        end)
    elseif animToUse == "Snow" then
        task.spawn(function()
            while billboard.Parent do
                local flake = Instance.new("Frame")
                flake.Size = UDim2.new(0, 2, 0, 2)
                flake.Position = UDim2.new(math.random() * 1, 0, 0, -5)
                flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                flake.BackgroundTransparency = 0.5
                Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)
                flake.Parent = mainFrame

                local endX = flake.Position.X.Scale + (math.random(-15, 15) / 100)
                local tween = TweenService:Create(flake, TweenInfo.new(math.random(3, 5), Enum.EasingStyle.Sine), {
                    Position = UDim2.new(endX, 0, 1, 5),
                    BackgroundTransparency = 1
                })
                tween:Play()
                tween.Completed:Connect(function() flake:Destroy() end)
                task.wait(math.random(2, 5) / 10)
            end
        end)
    end

    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 0.55, 0)
    textLabel.Position = UDim2.new(0, 0, 0.05, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = tagText
    textLabel.Font = Enum.Font.GothamBlack
    textLabel.TextSize = 13
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextWrapped = true
    textLabel.Parent = mainFrame

    local userLabel = Instance.new("TextLabel")
    userLabel.Size = UDim2.new(1, 0, 0.35, 0)
    userLabel.Position = UDim2.new(0, 0, 0.65, 0)
    userLabel.BackgroundTransparency = 1
    userLabel.Text = "@" .. actualUserName .. " | Phantom"
    userLabel.Font = Enum.Font.Gotham
    userLabel.TextSize = 9
    userLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    userLabel.Parent = mainFrame

    task.spawn(function()
        local rotation = 0
        while billboard.Parent do
            rotation = rotation + 2
            if rotation >= 360 then rotation = 0 end
            strokeGradient.Rotation = rotation
            task.wait(0.02)
        end
    end)
end

local _tabLayoutRegistry = {}

local function createLayout(parent)
    return PhSkin.Active.createLayout(parent)
end

local function createSectionHeader(parent, text)
    return PhSkin.Active.createSectionHeader(parent, text)
end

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

local _FeatureRegistry = {}
local _KeybindRegistry = {}
local openKeybindPopup
local function _RegFeature(n,d,f,k) _FeatureRegistry[#_FeatureRegistry+1]={n=n,d=d,f=f,k=k} end

local function createToggleSwitch(parent, text, description, callback, externalControl, noSave)
    local hh
    if PhSkin.Inspect and PhSkin.Inspect.kinds[text] then callback = PhSkin.Inspect.guardToggle(text, callback, function() return hh end) end
    local ctl = PhSkin.Cmd and PhSkin.Cmd.track("T", parent, text, description, callback)
    local h = PhSkin.Active.createToggleSwitch(parent, text, description, ctl and ctl.cb or callback, externalControl, noSave)
    hh = h
    if PhSkin.Press then pcall(PhSkin.Press.track, parent, true) end
    if ctl then ctl.handle = h end
    local pk = PhSkin.Inspect and PhSkin.Inspect.kinds[text]
    if pk then pcall(PhSkin.Inspect.attach, parent, pk, text) end
    return h
end

local function createSlider(parent, text, description, minVal, maxVal, defaultVal, callback, noSave)
    local ctl = PhSkin.Cmd and PhSkin.Cmd.track("S", parent, text, description, callback, minVal, maxVal, defaultVal)
    local before = ctl and PhSkin.Cmd.snapshot(parent)
    local h = PhSkin.Active.createSlider(parent, text, description, minVal, maxVal, defaultVal, ctl and ctl.cb or callback, noSave)
    if ctl then ctl.handle = h; PhSkin.Cmd.attachRow(ctl, parent, before, h) end
    return h
end

local function createButton(parent, text, description, color, callback)
    if PhSkin.Inspect and PhSkin.Inspect.kinds[text] then callback = PhSkin.Inspect.guardButton(text, callback) end
    local ctl = PhSkin.Cmd and PhSkin.Cmd.track("B", parent, text, description, callback)
    local h = PhSkin.Active.createButton(parent, text, description, color, callback)
    if PhSkin.Press then pcall(PhSkin.Press.track, parent) end
    if ctl then ctl.handle = h end
    local pk = PhSkin.Inspect and PhSkin.Inspect.kinds[text]
    if pk then pcall(PhSkin.Inspect.attach, parent, pk, text) end
    return h
end

local function createTextBox(parent, placeholder, description, callback)
    local box = PhSkin.Active.createTextBox(parent, placeholder, description, callback)
    if PhSkin.Cmd then PhSkin.Cmd.trackBox(parent, placeholder, description, callback, box) end
    return box
end

local function createConfirmation(parent, text, onYes)
    return PhSkin.Active.createConfirmation(parent, text, onYes)
end

local oldScript = _G.Phantom_Cleanup
if oldScript then pcall(oldScript) end

local Connections = {}
local function AddConnection(conn)
    local n = #Connections + 1
    Connections[n] = conn
    if n % 64 == 0 then
        local live, k = {}, 0
        for i = 1, n do
            local c = Connections[i]
            if c and c.Connected ~= false then k = k + 1; live[k] = c end
        end
        for i = 1, n do Connections[i] = live[i] end
    end
    return conn
end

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

local ScreenGui

local _PhHudToggle
local _PhHudFly, _PhHudFlyStroke
local _PhHudNoclip, _PhHudNoclipStroke
local _PhHudSit, _PhHudSitStroke
local _PhHudVFly, _PhHudVFlyStroke
local _PhHudChat, _PhHudChatStroke
local _PhHudDash, _PhHudDashStroke
local _PhHudFreeze, _PhHudFreezeStroke
local _PhMainFrame, _PhBlackScreen


-- ============================================================
--  SCROLL GUARD
--  A system gesture (3-finger screenshot, app switch...) can swallow the "finger up" event.
--  1) sliders turn page scrolling OFF while a finger is down and turn it ON when the finger lifts,
--     so a swallowed event leaves scrolling dead -> restored here;
--  2) the engine's own scroll state can get stuck too -> when a page does not move although it
--     should, that page is scrolled by hand (drag + inertia) instead, for the rest of the session.
-- ============================================================
PhSkin.ScrollGuard = (function()
    local G = { started = false }
    local touches, suspect = {}, false
    local manual = setmetatable({}, { __mode = "k" })      -- frames we scroll ourselves
    local drag, inertiaToken = nil, 0
    local cache, cacheT = {}, -1e9
    local STALE = 1.5

    local function activeCount()
        local now, n = os.clock(), 0
        for t, last in pairs(touches) do
            if now - last > STALE then touches[t] = nil; suspect = true   -- finger "never lifted": the system took it
            else n = n + 1 end
        end
        return n
    end

    local function frames(force)
        local mf = _PhMainFrame
        if not (mf and mf.Parent) then return {} end
        if force or os.clock() - cacheT > 3 then
            cache = {}
            for _, d in ipairs(mf:GetDescendants()) do
                if d:IsA("ScrollingFrame") and d.Name ~= "AIFrame" then cache[#cache + 1] = d end
            end
            cacheT = os.clock()
        end
        return cache
    end

    local function shown(sf)
        local o = sf
        local mf = _PhMainFrame
        while o and o ~= mf do
            if o:IsA("GuiObject") and not o.Visible then return false end
            o = o.Parent
        end
        return o == mf and mf.Visible
    end

    local function insetY()
        local mf = _PhMainFrame
        local sg = mf and mf:FindFirstAncestorWhichIsA("ScreenGui")
        if sg and not sg.IgnoreGuiInset then
            local ok, v = pcall(function() return GuiService:GetGuiInset().Y end)
            return ok and v or 0
        end
        return 0
    end

    -- smallest visible scrolling frame under the finger
    local function pick(pos)
        local iy = insetY()
        local best, bestArea
        for _, sf in ipairs(frames(false)) do
            if sf.Parent then
                local ap, as = sf.AbsolutePosition, sf.AbsoluteSize
                if as.X > 0 and as.Y > 0 and pos.X >= ap.X and pos.X <= ap.X + as.X
                    and pos.Y >= ap.Y + iy and pos.Y <= ap.Y + iy + as.Y and shown(sf) then
                    local a = as.X * as.Y
                    if not bestArea or a < bestArea then best, bestArea = sf, a end
                end
            end
        end
        return best, iy
    end

    -- sliders are Active frames: never scroll when the finger is on one
    local function overActive(sf, pos, iy)
        for _, d in ipairs(sf:GetDescendants()) do
            if d.ClassName == "Frame" and d.Active then
                local ap, as = d.AbsolutePosition, d.AbsoluteSize
                if pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y + iy and pos.Y <= ap.Y + iy + as.Y then
                    local vis, o = true, d
                    while o and o ~= sf do
                        if o:IsA("GuiObject") and not o.Visible then vis = false break end
                        o = o.Parent
                    end
                    if vis then return true end
                end
            end
        end
        return false
    end

    local function maxCanvas(sf) return math.max(0, sf.AbsoluteCanvasSize.Y - sf.AbsoluteWindowSize.Y) end

    local function inertia(sf, v)
        inertiaToken = inertiaToken + 1
        local tok = inertiaToken
        task.spawn(function()
            local last = os.clock()
            while tok == inertiaToken and sf.Parent and math.abs(v) > 30 do
                task.wait()
                local now = os.clock()
                local dt = now - last
                last = now
                sf.CanvasPosition = Vector2.new(sf.CanvasPosition.X, math.clamp(sf.CanvasPosition.Y - v * dt, 0, maxCanvas(sf)))
                v = v * 0.5 ^ (dt / 0.18)
            end
        end)
    end

    -- turn scrolling back on everywhere it should be on (AI tab page stays off on purpose)
    function G.restore(poke)
        if PhSkin.Inspect and PhSkin.Inspect.isOpen and PhSkin.Inspect.isOpen() then return end   -- Player window open: keep the page behind it still
        local poked = {}
        for _, sf in ipairs(frames(true)) do
            if not manual[sf] then
                if not sf.ScrollingEnabled then
                    sf.ScrollingEnabled = true
                elseif poke and sf.Visible and sf.AbsoluteSize.Y > 0 then
                    sf.ScrollingEnabled = false
                    poked[#poked + 1] = sf
                end
            end
        end
        if #poked > 0 then
            task.defer(function()
                for _, sf in ipairs(poked) do
                    if sf.Parent and not manual[sf] then sf.ScrollingEnabled = true end
                end
            end)
        end
    end

    function G.start(addConn)
        if G.started then return end
        G.started = true
        local alive = true
        addConn = addConn or function(c) return c end

        addConn(UserInputService.TouchStarted:Connect(function(t)
            touches[t] = os.clock()
            local n = 0
            for _ in pairs(touches) do n = n + 1 end
            if n >= 3 then suspect = true end            -- 3 fingers = screenshot gesture
        end))
        addConn(UserInputService.TouchMoved:Connect(function(t) if touches[t] then touches[t] = os.clock() end end))
        addConn(UserInputService.TouchEnded:Connect(function(t) touches[t] = nil end))
        addConn(UserInputService.WindowFocusReleased:Connect(function() suspect = true end))
        addConn(UserInputService.WindowFocused:Connect(function() suspect = true end))

        -- a new finger always cancels whatever drag we thought was still running
        addConn(UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Touch then return end
            drag = nil
            if PhSkin.Inspect and PhSkin.Inspect.isOpen and PhSkin.Inspect.isOpen() then return end
            local mf = _PhMainFrame
            if not (mf and mf.Parent and mf.Visible) then return end
            local sf, iy = pick(input.Position)
            if not sf then return end
            local d = {
                input = input, sf = sf, y0 = input.Position.Y, c0 = sf.CanvasPosition.Y, last = input.Position.Y,
                lt = os.clock(), v = 0, decided = false, drive = false,
            }
            if manual[sf] then
                if overActive(sf, input.Position, iy) then return end
                sf.ScrollingEnabled = false              -- a slider may have switched it back on
                inertiaToken = inertiaToken + 1
                d.drive, d.decided = true, true
            elseif not sf.ScrollingEnabled then
                return                                   -- disabled on purpose (slider drag) -> leave it alone
            end
            drag = d
        end))

        addConn(UserInputService.InputChanged:Connect(function(input)
            local d = drag
            if not d or input ~= d.input then return end
            local sf = d.sf
            if not sf.Parent then drag = nil return end
            local y = input.Position.Y
            local dy = y - d.y0
            local now = os.clock()
            local dt = now - d.lt
            if dt > 0 then d.v = 0.6 * d.v + 0.4 * ((y - d.last) / dt) end
            d.last, d.lt = y, now
            local maxY = maxCanvas(sf)
            if not d.decided and math.abs(dy) > 45 and sf.ScrollingEnabled then
                d.decided = true
                local moved = math.abs(sf.CanvasPosition.Y - d.c0)
                local room = (dy > 0 and d.c0 > 2) or (dy < 0 and d.c0 < maxY - 2)
                if maxY > 6 and room and moved < 1.5 then
                    -- finger dragged 45px, the page can move, but it did not: the engine scroll is stuck
                    manual[sf] = true
                    sf.ScrollingEnabled = false
                    d.drive = true
                end
            end
            if d.drive and math.abs(dy) > 4 then
                sf.CanvasPosition = Vector2.new(sf.CanvasPosition.X, math.clamp(d.c0 - dy, 0, maxY))
            end
        end))

        addConn(UserInputService.InputEnded:Connect(function(input)
            local d = drag
            if d and input == d.input then
                drag = nil
                if d.drive and math.abs(d.v) > 120 then inertia(d.sf, d.v) end
            end
        end))

        addConn({ Connected = true, Disconnect = function() alive = false end })

        task.spawn(function()
            local idle, lastCheck = 0, 0
            while alive do
                task.wait(0.75)
                if not alive then break end
                if drag and os.clock() - drag.lt > STALE then drag = nil end
                if activeCount() == 0 then
                    idle = idle + 0.75
                    if suspect and idle >= 1.2 then
                        suspect = false
                        pcall(G.restore, true)          -- also "pokes" every visible page to reset a stuck drag
                    elseif idle >= 2 and os.clock() - lastCheck >= 5 then
                        lastCheck = os.clock()
                        pcall(G.restore, false)         -- nothing should be disabled while idle
                    end
                else
                    idle = 0
                end
            end
        end)
    end

    return G
end)()

-- ============================================================
--  LEVEL / QUESTS / BADGES / LEADERBOARD  (PhSkin.Level)
--  * Progress is stored locally in Phantom/Level.json
--  * The SERVER (Cloudflare Worker + D1) owns the real score; this file is only a local cache/prediction.
--    The script reports what happened (minutes, commands...), the server converts it to XP with
--    real-time limits, so nobody can edit their way to the top.
--  * No new chunk-level locals: everything lives inside this table.
-- ============================================================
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

-- ============================================================
--  PRESS FIX (touch)
--  * a button pressed while the finger starts scrolling must not stay highlighted
--  * a finger that slid more than a few pixels must NOT tap the button when it lifts
-- ============================================================
PhSkin.Press = (function()
    local P = {}
    local TweenService = game:GetService("TweenService")
    local dirty = setmetatable({}, { __mode = "k" })     -- box -> { color, size, t }
    local hooked = setmetatable({}, { __mode = "k" })
    local off = {}                                       -- boxes made untappable for the rest of this touch
    local drag = nil
    local started = false
    local MOVE_LIMIT = 18
    local alive = true
    local lastTouch = 0                                  -- last time any finger did something

    local function isTouch(i) return i.UserInputType == Enum.UserInputType.Touch end
    local function touchMode()
        return UserInputService.LastInputType == Enum.UserInputType.Touch
            or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)
    end

    local function settle(only)
        for box, base in pairs(dirty) do
            if not only or box == only then
                dirty[box] = nil
                if box.Parent then
                    pcall(function()
                        TweenService:Create(box, TweenInfo.new(0.12), { BackgroundColor3 = base.color, Size = base.size }):Play()
                    end)
                end
            end
        end
    end

    local function start()
        if started then return end
        started = true
        AddConnection(UserInputService.InputBegan:Connect(function(i)
            if isTouch(i) then lastTouch = os.clock() end
        end))
        AddConnection(UserInputService.InputChanged:Connect(function(i)
            if isTouch(i) then lastTouch = os.clock() end
            local d = drag
            if d and isTouch(i) and i == d.input and not off[d.box] and (i.Position - d.pos).Magnitude > MOVE_LIMIT then
                off[d.box] = true
                pcall(function() d.box.Active = false end)     -- the finger moved: this is a swipe, not a tap
            end
        end))
        AddConnection(UserInputService.InputEnded:Connect(function(i)
            if not isTouch(i) then return end
            lastTouch = os.clock()
            if drag and i == drag.input then drag = nil end
            task.delay(0.25, function()
                for box in pairs(off) do
                    off[box] = nil
                    pcall(function() if box.Parent then box.Active = true end end)
                end
                settle()
            end)
        end))
        AddConnection({ Connected = true, Disconnect = function() alive = false end })
        task.spawn(function()                                -- safety net: nothing may stay highlighted
            while alive do
                task.wait(0.5)
                local now = os.clock()
                for box, base in pairs(dirty) do
                    if now - base.t > 0.9 then settle(box) end
                end
            end
        end)
    end

    -- swipe protection for any button
    function P.watch(box)
        if not box then return end
        start()
        box.InputBegan:Connect(function(i)
            if isTouch(i) then drag = { box = box, pos = i.Position, input = i } end
        end)
    end

    -- row just created in `parent` (a button or a toggle)
    function P.track(parent, isToggle)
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
        if not box:IsA("GuiButton") then return end
        P.watch(box)
        if isToggle then return end
        local base = { color = box.BackgroundColor3, size = box.Size, t = 0 }
        local function mark()
            if touchMode() then base.t = os.clock(); dirty[box] = base end
        end
        box.InputBegan:Connect(function(i) if isTouch(i) then mark() end end)
        box.MouseEnter:Connect(mark)
        -- whatever the skin did (hover / pressed colour, shrink): once the finger is quiet the button goes back to normal
        local tok = 0
        local function check()
            if not touchMode() then return end
            if box.BackgroundColor3 == base.color and box.Size == base.size then return end
            tok = tok + 1
            local my = tok
            local function arm()
                task.delay(0.4, function()
                    if my ~= tok or not box.Parent then return end
                    if os.clock() - lastTouch < 0.3 then return arm() end
                    if box.BackgroundColor3 ~= base.color or box.Size ~= base.size then
                        pcall(function()
                            TweenService:Create(box, TweenInfo.new(0.12), { BackgroundColor3 = base.color, Size = base.size }):Play()
                        end)
                    end
                end)
            end
            arm()
        end
        box:GetPropertyChangedSignal("BackgroundColor3"):Connect(check)
        box:GetPropertyChangedSignal("Size"):Connect(check)
        if parent:IsA("ScrollingFrame") and not hooked[parent] then
            hooked[parent] = true
            parent:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                if next(dirty) and touchMode() then settle() end
            end)
        end
    end

    return P
end)()

-- ============================================================
--  PLAYER HUB  (Inspect Player + target picker)
--  * "Inspect Player" button  -> popup: search by username / display name / UserId, "In this server" list, full details
--  * a small chip on every row that needs a player (Teleport, Spectate, Copy Outfit, ...) -> popup: pick the target
--  Nothing here needs tapping players in the world.
-- ============================================================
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

local _infoGeneration = 0

local function Cleanup()
    _G.Phantom_Cleanup = nil
    _infoGeneration = _infoGeneration + 1
    infoLoopRunning = false
    espLoopRunning  = false
    pcall(function()
        local cam = workspace.CurrentCamera
        cam.CameraSubject, cam.CameraType = Player.Character:FindFirstChild("Humanoid"), Enum.CameraType.Custom
        Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime, Lighting.FogStart, Lighting.FogEnd, workspace.Gravity, Player.CameraMaxZoomDistance = _G.OriginalAmbient or Lighting.Ambient, _G.OriginalBrightness or Lighting.Brightness, _G.OriginalClockTime or Lighting.ClockTime, _G.OriginalFogStart or Lighting.FogStart, _G.OriginalFogEnd or Lighting.FogEnd, _G.OriginalGravity or workspace.Gravity, _G.OriginalMaxZoom or 128
        if Player.Character then
            local hum = Player.Character:FindFirstChild("Humanoid")
            if hum then hum.WalkSpeed, hum.JumpPower, hum.PlatformStand = _G.DefaultWalkSpeed or 16, _G.DefaultJumpPower or 50, false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
            local root = Player.Character:FindFirstChild("HumanoidRootPart")
            if root then for _, v in pairs(root:GetChildren()) do if v.Name == "Phantom_BodyGyro" or v.Name == "Phantom_BodyVel" or v.Name == "Phantom_Spin" or v.Name == "Phantom_Fling" then v:Destroy() end end end
            for _, part in ipairs(Player.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    local isAccessoryHandle = part.Parent and part.Parent:IsA("Accessory")
                    part.CanCollide = not isAccessoryHandle
                    part.Massless = false
                    part.CustomPhysicalProperties = nil
                end
            end
        end
    end)
    for _, conn in ipairs(Connections) do if conn and conn.Connected then conn:Disconnect() end end
    table.clear(Connections)
    if PlayerGui:FindFirstChild(GUI_NAME) then PlayerGui[GUI_NAME]:Destroy() end
end
_G.Phantom_Cleanup = Cleanup

do
    local PH_LOADER_URLS = {
        "https://raw.githubusercontent.com/Emdadul01/Phantom-Script/refs/heads/main/Phantom-Script.lua",
    }

    local queueFn = (type(queue_on_teleport) == "function" and queue_on_teleport)
        or (type(queueonteleport) == "function" and queueonteleport)
        or (syn and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
        or (fluxus and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)

    if queueFn then
        local genv = getgenv()

        local PAYLOAD_BODY = [==[
local genv = (getgenv and getgenv()) or _G
local jobKey = tostring(game.JobId) .. ":" .. tostring(game.PlaceId)
if genv.Phantom_RerunRanFor == jobKey then return end
genv.Phantom_RerunRanFor = jobKey
genv.Phantom_RerunQueuedFor = nil
genv.Phantom_IsLoading = false

local function notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Phantom", Text = text, Duration = 8 })
    end)
end

if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
while not Players.LocalPlayer do task.wait(0.1) end
pcall(function() Players.LocalPlayer:WaitForChild("PlayerGui", 30) end)
task.wait(2)

local function fetch(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and body ~= "" then return body end
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if req then
        local okReq, res = pcall(req, { Url = url, Method = "GET" })
        if okReq and type(res) == "table" and type(res.Body) == "string" and res.Body ~= ""
            and (res.StatusCode == nil or res.StatusCode == 200) then
            return res.Body
        end
    end
    return nil
end

local src
for attempt = 1, 4 do
    for _, url in ipairs(URLS) do
        src = fetch(url)
        if src then break end
    end
    if src then break end
    task.wait(attempt * 1.5)
end

if not src then
    notify("Auto re-run failed: could not download the loader. Execute Phantom manually.")
    return
end

local fn, cerr = loadstring(src)
if not fn then
    notify("Auto re-run failed: loader error. Execute Phantom manually.")
    return
end

local okRun, runErr = pcall(fn)
if not okRun then
    notify("Auto re-run failed: " .. tostring(runErr):sub(1, 80))
end
]==]

        local function queueRerun()

            local serverKey = tostring(game.JobId) .. ":" .. tostring(game.PlaceId)
            if genv.Phantom_RerunQueuedFor == serverKey then return end
            genv.Phantom_RerunQueuedFor = serverKey

            local list = {}
            for _, u in ipairs(PH_LOADER_URLS) do list[#list + 1] = string.format("%q", u) end
            local payload = "local URLS = {" .. table.concat(list, ", ") .. "}\n" .. PAYLOAD_BODY
            local ok = pcall(queueFn, payload)
            if not ok then genv.Phantom_RerunQueuedFor = nil end
        end

        queueRerun()

        AddConnection(Player.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Failed then

                genv.Phantom_RerunQueuedFor = nil
            else
                queueRerun()
            end
        end))
    end
end

local flyEnabled, flySpeed, flyBodyGyro, flyBodyVel, MenuFlySwitch
local vflyEnabled, vflySpeed, vflyBodyGyro, vflyBodyVel, MenuVFlySwitch, vflyInputBegan, vflyInputEnded
local dashPower
local speedEnabled, jumpEnabled, currentSpeed, currentJump
local gravityEnabled, currentGravity
local noclipEnabled, MenuNoclipSwitch, NoclipConnection
local freezeEnabled, MenuFreezeSwitch
local hitboxEnabled, hitboxTransparency, cachedHitboxSize, hitboxRunning
local flinging, Noclipping
local noFogEnabled, noFogConn
local invisRunning, InvisibleCharacter, invisFix, invisDied, realChar
local zoomToggleState, customZoomValue
local selectedPlayer, mimicEnabled, mimicConnection
local combatSelectedPlayer
local spectating
local originalMaterials, savedLightingItems, originalTerrainProps
local noNpcAnimConn, shadowsConn, vfxConn
local render3DToggleBtn, afkScreenToggleBtn
local autoReconnectEnabled, antiAfkOn, spinVelocity, autoJumpOn
local infoLoopRunning, espLoopRunning
local scriptStartTime
local gameNameLbl, runTimeLbl, playerCountLbl, globalExecLbl
local feedbackLabel, feedbackBox, jobIdBox
local selectedPos
local defaultMaxZoom
local rainbowHue, rainbowConn
local killAuraEnabled, killAuraRange
local loopKillEnabled
local autoClickEnabled
local antiRagdollConn
local bunnyHopConn
local wanderEnabled
local followEnabled, followConn
local autoRejoinOnDeath, deathConn
local autoWalkEnabled, autoWalkConn
local soundMuted
local watermarkLabel, watermarkEnabled
local crosshairFrame
local antiCFrameEnabled, antiCFrameConn, antiCFrameLastCF
_G.Phantom_FlingInProgress = false
local showInvisWalls
local instantInteractEnabled
local V6S = {
    autoSprintConn=nil, trailEnabled=false, trailConn=nil, trailParts=nil,
    recordingEnabled=false, recordedFrames=nil, replayConn=nil, isReplaying=false,
    glowEnabled=false, glowPart=nil,
    cameraShakeEnabled=false, cameraShakeConn=nil,
    firstPersonLocked=false, firstPersonConn=nil,
    aimlockEnabled=false, aimlockConn=nil,
    orbitEnabled=false, orbitConn=nil,
    autoCollectEnabled=false, autoCollectConn=nil,
    chatLoggerEnabled=false, chatLoggerConn=nil, chatLoggerFrame=nil,
    chatSpamEnabled=false, chatSpamConn=nil, chatSpamMessage="",
    nameSpoofEnabled=false, nameSpoofBillboard=nil,
    minimapEnabled=false, minimapFrame=nil, minimapConn=nil,
    spinCameraEnabled=false, spinCameraConn=nil, autoSprintEnabled=false,
    bodyColorR=255, bodyColorG=255, bodyColorB=255,
    freezeAllEnabled=false,
    playerListOverlayEnabled=false, playerListFrame=nil, playerListConn=nil,
    espColorR=255, espColorG=75, espColorB=75
}
V6S.trailParts = {}
V6S.recordedFrames = {}

V6S.afCache, V6S.afClear = {}, 0
function V6S.antiFlingStep()
    local now = tick()
    if now - V6S.afClear > 30 then V6S.afCache, V6S.afClear = {}, now end
    local cache = V6S.afCache
    for _, player in ipairs(game.Players:GetPlayers()) do
        local char = player ~= Player and player.Character
        if char then
            local c = cache[char]
            if not c or now - c.t > 1 then
                local list, n = {}, 0
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("BasePart") then n = n + 1; list[n] = d end
                end
                c = { t = now, list = list }
                cache[char] = c
            end
            local list = c.list
            for i = 1, #list do
                local p = list[i]
                if p.CanCollide then p.CanCollide = false end
            end
        end
    end
end

function V6S.ownParts()
    local char = Player.Character
    if not char then return nil end
    local now = tick()
    if V6S._opChar ~= char or now - (V6S._opT or 0) > 0.5 then
        local list, n = {}, 0
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then n = n + 1; list[n] = d end
        end
        V6S._opChar, V6S._opT, V6S._opList = char, now, list
    end
    return V6S._opList
end

local function BuildInterface(isReload)

    local _skin, _skinName = PhSkin.Resolve()
    if not _skin then
        warn("[Phantom] No UI could be loaded: " .. tostring(PhSkin.LastError))
        pcall(function() sendCrashReport(PhSkin.LastError, "PhSkin.Resolve()", "No UI file could be loaded") end)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "⚠️ Phantom", Text = "UI failed to load. Check your internet connection and re-execute.", Duration = 10,
            })
        end)
        return false
    end
    _FeatureRegistry = {}
    _KeybindRegistry = {}
    _tabLayoutRegistry = {}
    PhSkin.Cmd.Reset()
    PhSkin.Active, PhSkin.ActiveName = _skin, _skinName
    Theme = _skin.MakeTheme(Themes[Settings.CurrentTheme] or Themes["Phantom Ultimate 8.8"], Settings.CurrentTheme)
    infoLoopRunning  = true
    _infoGeneration  = _infoGeneration + 1
    _G.Phantom_Cleanup = Cleanup
    scriptStartTime  = scriptStartTime or tick()
    if PlayerGui:FindFirstChild(GUI_NAME) then PlayerGui[GUI_NAME]:Destroy() end

    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name, ScreenGui.ResetOnSpawn, ScreenGui.IgnoreGuiInset, ScreenGui.Parent = GUI_NAME, false, true, PlayerGui
    ScreenGui.DisplayOrder = 999

    defaultMaxZoom = _G.OriginalMaxZoom or Player.CameraMaxZoomDistance

    _PhHudToggle = Instance.new("TextButton")
    local ToggleBtn = _PhHudToggle
    ToggleBtn.Name = "OpenButton"
    ToggleBtn.Size = UDim2.new(0, 48, 0, 48)
    ToggleBtn.Position = Settings.ToggleBtnPos and UDim2.new(Settings.ToggleBtnPos.X, Settings.ToggleBtnPos.XOff, Settings.ToggleBtnPos.Y, Settings.ToggleBtnPos.YOff) or UDim2.new(0.01, 0, 0.45, 0)
    ToggleBtn.BackgroundColor3 = Theme.MainBg
    ToggleBtn.Text = "◆"
    ToggleBtn.TextColor3 = Theme.Accent
    ToggleBtn.Font = Enum.Font.GothamBlack
    ToggleBtn.TextSize = 22
    ToggleBtn.Draggable = true
    ToggleBtn.ZIndex = 999
    ToggleBtn.Parent = ScreenGui
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
    AddStroke(ToggleBtn, Theme.Accent, 2)

    local function createHudBtn(name, text, size, posSetting, defaultPos)
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0, 48, 0, 48)
        btn.Position = Settings[posSetting] and UDim2.new(Settings[posSetting].X, Settings[posSetting].XOff, Settings[posSetting].Y, Settings[posSetting].YOff) or defaultPos
        btn.BackgroundColor3 = Theme.MainBg
        btn.Text = text
        btn.TextColor3 = Theme.Accent
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = size
        btn.Visible = false
        btn.Draggable = true
        btn.ZIndex = 999
        btn.Parent = ScreenGui
        Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
        local stroke = AddStroke(btn, Theme.Accent, 1.5)
        return btn, stroke
    end

    _PhHudFly, _PhHudFlyStroke = createHudBtn("QuickFlyButton", "FLY", 13, "QuickFlyPos", UDim2.new(0.5, -24, 0.4, 0))
    _PhHudNoclip, _PhHudNoclipStroke = createHudBtn("QuickNoclipButton", "NOCLIP", 11, "QuickNoclipPos", UDim2.new(0.5, -24, 0.5, 0))
    _PhHudSit, _PhHudSitStroke = createHudBtn("QuickSitButton", "SIT", 13, "QuickSitPos", UDim2.new(0.5, -24, 0.6, 0))
    _PhHudVFly, _PhHudVFlyStroke = createHudBtn("QuickVFlyButton", "VFLY", 11, "QuickVFlyPos", UDim2.new(0.5, -24, 0.7, 0))
    _PhHudChat, _PhHudChatStroke = createHudBtn("ChatButton", "CHAT", 11, "QuickChatPos", UDim2.new(0.5, -24, 0.8, 0))
    _PhHudDash, _PhHudDashStroke = createHudBtn("QuickDashButton", "DASH", 11, "QuickDashPos", UDim2.new(0.5, -24, 0.9, 0))
    _PhHudFreeze, _PhHudFreezeStroke = createHudBtn("QuickFreezeButton", "FRZ", 11, "QuickFreezePos", UDim2.new(0.5, -24, 0.3, 0))
    local QuickFlyBtn, QuickFlyStroke = _PhHudFly, _PhHudFlyStroke
    local QuickNoclipBtn, QuickNoclipStroke = _PhHudNoclip, _PhHudNoclipStroke
    local QuickSitBtn, QuickSitStroke = _PhHudSit, _PhHudSitStroke
    local QuickVFlyBtn, QuickVFlyStroke = _PhHudVFly, _PhHudVFlyStroke
    local ChatBtn, ChatBtnStroke = _PhHudChat, _PhHudChatStroke
    local QuickDashBtn, QuickDashStroke = _PhHudDash, _PhHudDashStroke
    local QuickFreezeBtn, QuickFreezeStroke = _PhHudFreeze, _PhHudFreezeStroke

    do
        local HUD_NAMES = { OpenButton = true, QuickFlyButton = true, QuickNoclipButton = true, QuickSitButton = true, QuickVFlyButton = true, ChatButton = true, QuickDashButton = true, QuickFreezeButton = true, CommandButton = true }
        local tweens = setmetatable({}, { __mode = "k" })
        function PhSkin.KeepOnScreen(btn, animate)
            if not (btn and btn.Parent) then return false end
            local gui = btn:FindFirstAncestorOfClass("ScreenGui")
            if not gui then return false end
            local gs = gui.AbsoluteSize
            if gs.X < 50 or gs.Y < 50 then return false end
            local sz = btn.AbsoluteSize
            local ap = btn.AbsolutePosition - gui.AbsolutePosition
            local m = 4
            local nx = math.clamp(ap.X, m, math.max(m, gs.X - sz.X - m))
            local ny = math.clamp(ap.Y, m, math.max(m, gs.Y - sz.Y - m))
            local dx, dy = nx - ap.X, ny - ap.Y
            if math.abs(dx) < 0.5 and math.abs(dy) < 0.5 then return false end
            local pos = btn.Position
            local target = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy)
            if tweens[btn] then pcall(function() tweens[btn]:Cancel() end) end
            if animate then
                local tw = TweenService:Create(btn, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = target })
                tweens[btn] = tw
                tw:Play()
            else
                btn.Position = target
            end
            return true
        end
        function PhSkin.KeepAllOnScreen(animate)
            local moved = false
            for _, ch in ipairs(ScreenGui:GetChildren()) do
                if ch:IsA("GuiButton") and (HUD_NAMES[ch.Name] or string.sub(ch.Name, 1, 10) == "CustomHud_") then
                    if PhSkin.KeepOnScreen(ch, animate) then moved = true end
                end
            end
            return moved
        end
    end

    local function addDragWarningToHUD(btn)
        local holding, dragStartPos = false, nil
        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                holding, dragStartPos = true, input.Position
            end
        end)
        btn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                holding = false
            end
        end)
        btn.InputChanged:Connect(function(input)
            if holding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                if Settings["🔒 Lock GUI Drag"] == true and dragStartPos then
                    if (input.Position - dragStartPos).Magnitude > 5 then
                        holding = false
                        SendNotification("Disable lock gui first", Theme.Red)
                    end
                end
            end
        end)
    end

    addDragWarningToHUD(ToggleBtn)
    addDragWarningToHUD(QuickFlyBtn)
    addDragWarningToHUD(QuickNoclipBtn)
    addDragWarningToHUD(QuickSitBtn)
    addDragWarningToHUD(QuickVFlyBtn)
    addDragWarningToHUD(ChatBtn)
    addDragWarningToHUD(QuickDashBtn)
    addDragWarningToHUD(QuickFreezeBtn)

    PhSkin.Tap(QuickSitBtn, function() local char = Player.Character; local hum = char and char:FindFirstChild("Humanoid"); if hum then hum.Sit = not hum.Sit end end)

    local function saveBtnPos()
        local function p(b) return {X = b.Position.X.Scale, XOff = b.Position.X.Offset, Y = b.Position.Y.Scale, YOff = b.Position.Y.Offset} end
        Settings.ToggleBtnPos, Settings.QuickFlyPos, Settings.QuickNoclipPos, Settings.QuickSitPos, Settings.QuickVFlyPos, Settings.QuickChatPos, Settings.QuickDashPos, Settings.QuickFreezePos = p(ToggleBtn), p(QuickFlyBtn), p(QuickNoclipBtn), p(QuickSitBtn), p(QuickVFlyBtn), p(ChatBtn), p(QuickDashBtn), p(QuickFreezeBtn)
        saveSettings()
    end
    do
        local function saveAllHudPos()
            saveBtnPos()
            local C = PhSkin.Cmd
            if C and C.savePos then pcall(C.savePos) end
            if C and C.saveCustomPos then pcall(C.saveCustomPos) end
        end
        AddConnection(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                saveBtnPos()
                task.defer(function()
                    if PhSkin.KeepAllOnScreen(true) then task.delay(0.4, saveAllHudPos) end
                end)
            end
        end))

        task.spawn(function()
            for _ = 1, 50 do
                if ScreenGui.AbsoluteSize.X > 100 then break end
                task.wait(0.1)
            end
            task.wait(0.5)
            if PhSkin.KeepAllOnScreen(false) then saveAllHudPos() end
        end)

        local resizeStamp = 0
        AddConnection(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            resizeStamp = resizeStamp + 1
            local mine = resizeStamp
            task.delay(0.4, function()
                if mine == resizeStamp and PhSkin.KeepAllOnScreen(true) then task.delay(0.4, saveAllHudPos) end
            end)
        end))
    end

    local BlackScreen = Instance.new("TextButton")
    BlackScreen.Name, BlackScreen.Size, BlackScreen.BackgroundColor3, BlackScreen.ZIndex, BlackScreen.AutoButtonColor, BlackScreen.Text, BlackScreen.Active, BlackScreen.Visible, BlackScreen.Parent = "BlackScreenFrame", UDim2.new(1, 0, 1, 0), Color3.new(0, 0, 0), 10000, false, "", true, false, ScreenGui

    local CloseX = Instance.new("TextButton")
    CloseX.Name, CloseX.Size, CloseX.Position, CloseX.BackgroundColor3, CloseX.Text, CloseX.TextColor3, CloseX.Font, CloseX.TextSize, CloseX.ZIndex, CloseX.Parent = "CloseButton", UDim2.new(0, 30, 0, 30), UDim2.new(1, -40, 0, 10), Color3.fromRGB(40, 40, 40), "X", Theme.Red, Enum.Font.GothamBold, 18, 10001, BlackScreen
    Instance.new("UICorner", CloseX).CornerRadius = UDim.new(0, 5); AddStroke(CloseX, Theme.Red, 1)

    PhSkin.Search.bind(function() return _FeatureRegistry end)
    local _mountOk, _Shell = pcall(PhSkin.Active.Mount, {
        ScreenGui = ScreenGui, Theme = Theme, Settings = Settings, saveSettings = saveSettings,
        AddConnection = AddConnection, ToggleBtn = ToggleBtn, Version = "9.2", Anim = PhSkin.Anim,
        GetFeatures = function() return _FeatureRegistry end,
        Search = PhSkin.Search,
        SearchFeatures = function(query, opts) return PhSkin.Search.safeRun(_FeatureRegistry, query, opts) end,
        GetSearchTabs = function() return PhSkin.Search.Tabs end,
        GetKeybinds = function() return _KeybindRegistry end,
        GetOpenKeybindPopup = function() return openKeybindPopup end,
        GetTabLayoutRegistry = function() return _tabLayoutRegistry end,
    })
    if not _mountOk or type(_Shell) ~= "table" or not _Shell.MainFrame then

        PhSkin.Blocked[_skinName] = "mount: " .. tostring(_Shell):sub(1, 80)
        warn("[Phantom] " .. _skinName .. " UI could not be mounted: " .. tostring(_Shell))
        if ScreenGui then ScreenGui:Destroy() end
        PhSkin.Active, PhSkin.ActiveName = nil, nil
        return BuildInterface(isReload)
    end
    local MainFrame = _Shell.MainFrame
    _PhMainFrame = MainFrame
    pcall(PhSkin.Anim.hoverScale, ToggleBtn, 1.12, 0.9)
    local CreatePage, SwitchTab, CreateTabButton = _Shell.CreatePage, _Shell.SwitchTab, _Shell.CreateTabButton

    local DiscordFrame, MovementFrame, VisualsFrame, ESPFrame, PlayersFrame, CombatFrame, PositionsFrame, AFKFrame, ServerFrame, ChangelogFrame, InfoFrame, SettingsFrame, OptimizeFrame, TagsFrame = CreatePage("Discord"), CreatePage("Movement"), CreatePage("Visuals"), CreatePage("ESP"), CreatePage("Players"), CreatePage("Combat"), CreatePage("Positions"), CreatePage("AFK"), CreatePage("Server"), CreatePage("Changelog"), CreatePage("Info"), CreatePage("Settings"), CreatePage("Optimize"), CreatePage("Tags")
    local AIFrame = CreatePage("AI")
    PhSkin.LevelFrame = CreatePage("Level")
    local UtilityFrame = CreatePage("Utility")

    local Tab1      = CreateTabButton("🏠", "HOME",     ChangelogFrame)
    local Tab2      = CreateTabButton("🏃", "MOVE",     MovementFrame)
    local TabAI     = CreateTabButton("🤖", "AI",       AIFrame)
    CreateTabButton("🏆", "LEVEL",    PhSkin.LevelFrame)
    local Tab3      = CreateTabButton("👁️", "VISUAL",      VisualsFrame)
    local TabESP    = CreateTabButton("🎯", "ESP",       ESPFrame)
    local TabPVP    = CreateTabButton("⚔️", "PVP",      CombatFrame)
    local Tab4      = CreateTabButton("👥", "PLAYER",     PlayersFrame)
    local TabTags   = CreateTabButton("🏷️", "TAGS",     TagsFrame)
    local Tab9      = CreateTabButton("📍", "POSITION",      PositionsFrame)
    local Tab5      = CreateTabButton("💤", "AFK",      AFKFrame)
    local Tab6      = CreateTabButton("🌐", "SERVER",     ServerFrame)
    local TabOpt    = CreateTabButton("⚡", "OPTIMIZE",      OptimizeFrame)
    local Tab8      = CreateTabButton("⚙️", "SETTING",      SettingsFrame)
    local TabUtility = CreateTabButton("🛠️", "UTILITY",    UtilityFrame)
    local Tab7      = CreateTabButton("ℹ️", "INFO",     InfoFrame)
    local TabDiscord = Tab1

    PhSkin.Search.setTabs({
        { key = "home",     label = "HOME",     aliases = { "changelog", "update", "news", "discord" }, kw = "updates whats new",            frames = { ChangelogFrame, DiscordFrame } },
        { key = "move",     label = "MOVE",     aliases = { "movement", "mov", "motion" },                                                 frames = { MovementFrame } },
        { key = "ai",       label = "AI",       aliases = { "bot", "gemini", "assistant" },                                                frames = { AIFrame } },
        { key = "level",    label = "LEVEL",    aliases = { "xp", "rank", "badges", "badge", "leaderboard", "lvl" }, kw = "level xp badge leaderboard rank progress", frames = { PhSkin.LevelFrame } },
        { key = "visual",   label = "VISUAL",   aliases = { "visuals", "vis", "graphics", "view" },                                        frames = { VisualsFrame } },
        { key = "esp",      label = "ESP",      aliases = {},                                          kw = "wallhack wh chams",           frames = { ESPFrame } },
        { key = "pvp",      label = "PVP",      aliases = { "combat", "fight", "war" },                                                    frames = { CombatFrame } },
        { key = "player",   label = "PLAYER",   aliases = { "players", "plr", "people" },                                                  frames = { PlayersFrame } },
        { key = "tags",     label = "TAGS",     aliases = { "tag", "nametag" },                                                            frames = { TagsFrame } },
        { key = "position", label = "POSITION", aliases = { "positions", "pos", "waypoint", "saves" }, kw = "waypoint location",          frames = { PositionsFrame } },
        { key = "afk",      label = "AFK",      aliases = { "idle" },                                                                      frames = { AFKFrame } },
        { key = "server",   label = "SERVER",   aliases = { "hop", "rejoin" },                         kw = "serverhop lobby",             frames = { ServerFrame } },
        { key = "optimize", label = "OPTIMIZE", aliases = { "optimise", "perf", "opt", "fps" },       kw = "lag performance fps boost lowend potato", frames = { OptimizeFrame } },
        { key = "setting",  label = "SETTING",  aliases = { "settings", "config", "options", "ui" },                                       frames = { SettingsFrame } },
        { key = "utility",  label = "UTILITY",  aliases = { "util", "utils", "tools", "misc" },                                            frames = { UtilityFrame } },
        { key = "info",     label = "INFO",     aliases = { "about", "crash", "stats" },                                                   frames = { InfoFrame } },
    })
    SwitchTab(Tab1, ChangelogFrame)

    local CL_VERSIONS = {}

    local _clCurrentV   = nil
    local _clDynRows    = {}
    local _clSepLbl     = nil
    local _clBadgeLbl   = nil
    local _clHeroSub    = nil
    local _clDropdown   = nil
    local _clDropOpen   = false
    local _clStartRemote = nil

    local function _addCLRow(icon, text)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(0.96, 0, 0, 34)
        row.BackgroundColor3 = Theme.ContentBg
        row.Parent = ChangelogFrame
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
        AddStroke(row, Theme.Outline, 1)
        local iconDot = Instance.new("Frame")
        iconDot.Size = UDim2.new(0, 26, 0, 26)
        iconDot.Position = UDim2.new(0, 5, 0.5, -13)
        iconDot.BackgroundColor3 = Theme.SidebarBg
        iconDot.BorderSizePixel = 0
        iconDot.Parent = row
        Instance.new("UICorner", iconDot).CornerRadius = UDim.new(0, 6)
        local ic = Instance.new("TextLabel", iconDot)
        ic.Size = UDim2.new(1, 0, 1, 0)
        ic.BackgroundTransparency = 1
        ic.Text = icon
        ic.TextSize = 13
        ic.Font = Enum.Font.Gotham
        local tx = Instance.new("TextLabel", row)
        tx.Size = UDim2.new(1, -44, 1, 0)
        tx.Position = UDim2.new(0, 38, 0, 0)
        tx.BackgroundTransparency = 1
        tx.Text = text
        tx.TextSize = 11
        tx.Font = Enum.Font.GothamMedium
        tx.TextColor3 = Theme.TextPrimary
        tx.TextXAlignment = Enum.TextXAlignment.Left
        tx.TextWrapped = true
        table.insert(_clDynRows, row)
    end

    local function _clClearRows()
        for _, r in ipairs(_clDynRows) do pcall(function() r:Destroy() end) end
        _clDynRows = {}
    end

    local function _showCLVersion(vdata)
        _clCurrentV = vdata
        _clClearRows()
        if not vdata then return end
        if _clSepLbl  then _clSepLbl.Text  = "  ✦ WHAT'S NEW IN " .. vdata.v .. "  " end
        if _clHeroSub then _clHeroSub.Text = "Roblox Script Suite  ·  " .. #vdata.changes .. " Changes" end
        if _clBadgeLbl then _clBadgeLbl.Text = "v" .. vdata.v .. " ▼" end
        for _, ch in ipairs(vdata.changes) do _addCLRow(ch[1], ch[2]) end
    end

    local function _showCLStatus(state)
        local failed = (state == "failed")
        _clCurrentV = nil
        _clClearRows()
        if _clSepLbl   then _clSepLbl.Text   = failed and "  ✦ WHAT'S NEW  ·  null  " or "  ✦ WHAT'S NEW  ·  loading  " end
        if _clHeroSub  then _clHeroSub.Text  = failed and "Roblox Script Suite  ·  null" or "Roblox Script Suite  ·  loading..." end
        if _clBadgeLbl then _clBadgeLbl.Text = failed and "null" or "..." end
        if failed then
            _addCLRow("⚠️", "null — changelog could not be loaded. Check your internet, then tap the badge above to retry.")
        else
            _addCLRow("⏳", "Loading changelog from GitHub...")
        end
    end

    do
        local heroCard = Instance.new("Frame")
        heroCard.Size = UDim2.new(0.96, 0, 0, 68)
        heroCard.BackgroundColor3 = Theme.SidebarBg
        heroCard.Parent = ChangelogFrame
        Instance.new("UICorner", heroCard).CornerRadius = UDim.new(0, 10)
        AddStroke(heroCard, Theme.Accent, 1.5)

        local heroAccent = Instance.new("Frame")
        heroAccent.Size = UDim2.new(0, 4, 0.7, 0)
        heroAccent.Position = UDim2.new(0, 0, 0.15, 0)
        heroAccent.BackgroundColor3 = Theme.Accent
        heroAccent.BorderSizePixel = 0
        heroAccent.Parent = heroCard
        Instance.new("UICorner", heroAccent).CornerRadius = UDim.new(1, 0)

        local heroTitle = Instance.new("TextLabel")
        heroTitle.Size = UDim2.new(1, -60, 0, 26)
        heroTitle.Position = UDim2.new(0, 16, 0, 10)
        heroTitle.BackgroundTransparency = 1
        heroTitle.Text = "PHANTOM ULTIMATE"
        heroTitle.TextColor3 = Theme.TextPrimary
        heroTitle.Font = Enum.Font.GothamBlack
        heroTitle.TextSize = 17
        heroTitle.TextXAlignment = Enum.TextXAlignment.Left
        heroTitle.Parent = heroCard

        local heroBadge = Instance.new("TextButton")
        heroBadge.Size = UDim2.new(0, 50, 0, 18)
        heroBadge.Position = UDim2.new(1, -58, 0, 12)
        heroBadge.BackgroundColor3 = Theme.Accent
        heroBadge.BorderSizePixel = 0
        heroBadge.AutoButtonColor = false
        heroBadge.Text = ""
        heroBadge.ZIndex = 2
        heroBadge.Parent = heroCard
        Instance.new("UICorner", heroBadge).CornerRadius = UDim.new(0, 9)
        _clBadgeLbl = Instance.new("TextLabel", heroBadge)
        _clBadgeLbl.Size = UDim2.new(1, 0, 1, 0)
        _clBadgeLbl.BackgroundTransparency = 1
        _clBadgeLbl.Text = "..."
        _clBadgeLbl.TextColor3 = Theme.MainBg
        _clBadgeLbl.Font = Enum.Font.GothamBlack
        _clBadgeLbl.TextSize = 9
        _clBadgeLbl.ZIndex = 3

        _clHeroSub = Instance.new("TextLabel")
        _clHeroSub.Size = UDim2.new(1, -20, 0, 18)
        _clHeroSub.Position = UDim2.new(0, 16, 0, 36)
        _clHeroSub.BackgroundTransparency = 1
        _clHeroSub.Text = "Roblox Script Suite"
        _clHeroSub.TextColor3 = Theme.TextSecondary
        _clHeroSub.Font = Enum.Font.Gotham
        _clHeroSub.TextSize = 10
        _clHeroSub.TextXAlignment = Enum.TextXAlignment.Left
        _clHeroSub.Parent = heroCard

        _clDropdown = Instance.new("Frame")
        _clDropdown.Name = "PhantomCLDrop"
        _clDropdown.Size = UDim2.new(0, 126, 0, #CL_VERSIONS * 26 + 10)
        _clDropdown.BackgroundColor3 = Theme.SidebarBg
        _clDropdown.BorderSizePixel = 0
        _clDropdown.Visible = false
        _clDropdown.ZIndex = 3000
        _clDropdown.Parent = ScreenGui
        Instance.new("UICorner", _clDropdown).CornerRadius = UDim.new(0, 8)
        AddStroke(_clDropdown, Theme.Accent, 1)

        local dropList = Instance.new("UIListLayout", _clDropdown)
        dropList.SortOrder = Enum.SortOrder.LayoutOrder
        dropList.Padding = UDim.new(0, 2)
        local dropPad = Instance.new("UIPadding", _clDropdown)
        dropPad.PaddingTop    = UDim.new(0, 5)
        dropPad.PaddingBottom = UDim.new(0, 5)
        dropPad.PaddingLeft   = UDim.new(0, 5)
        dropPad.PaddingRight  = UDim.new(0, 5)

        local function _rebuildCLDropdown()
        for _, oldBtn in ipairs(_clDropdown:GetChildren()) do
            if oldBtn:IsA("TextButton") then oldBtn:Destroy() end
        end
        _clDropdown.Size = UDim2.new(0, 126, 0, #CL_VERSIONS * 26 + 10)
        for idx, vdata in ipairs(CL_VERSIONS) do
            local vBtn = Instance.new("TextButton")
            vBtn.Size = UDim2.new(1, 0, 0, 22)
            vBtn.BackgroundColor3 = Theme.ContentBg
            vBtn.BackgroundTransparency = (_clCurrentV ~= nil and _clCurrentV.v == vdata.v) and 0 or 1
            vBtn.AutoButtonColor = false
            vBtn.Text = ""
            vBtn.ZIndex = 3001
            vBtn.Parent = _clDropdown
            Instance.new("UICorner", vBtn).CornerRadius = UDim.new(0, 5)

            local vLbl = Instance.new("TextLabel", vBtn)
            vLbl.Size = UDim2.new(0.6, 0, 1, 0)
            vLbl.Position = UDim2.new(0, 7, 0, 0)
            vLbl.BackgroundTransparency = 1
            vLbl.Text = "v" .. vdata.v
            vLbl.TextColor3 = (_clCurrentV ~= nil and _clCurrentV.v == vdata.v) and Theme.Accent or Theme.TextSecondary
            vLbl.Font = Enum.Font.GothamBold
            vLbl.TextSize = 10
            vLbl.TextXAlignment = Enum.TextXAlignment.Left
            vLbl.ZIndex = 3002

            local vCnt = Instance.new("TextLabel", vBtn)
            vCnt.Size = UDim2.new(0.4, -4, 1, 0)
            vCnt.Position = UDim2.new(0.6, 0, 0, 0)
            vCnt.BackgroundTransparency = 1
            vCnt.Text = tostring(#vdata.changes)
            vCnt.TextColor3 = Theme.TextSecondary
            vCnt.Font = Enum.Font.Gotham
            vCnt.TextSize = 9
            vCnt.TextXAlignment = Enum.TextXAlignment.Right
            vCnt.ZIndex = 3002

            vBtn.MouseEnter:Connect(function()
                TweenService:Create(vBtn, TweenInfo.new(0.1), {BackgroundColor3 = Theme.ItemHover, BackgroundTransparency = 0}):Play()
                vLbl.TextColor3 = Theme.TextPrimary
            end)
            vBtn.MouseLeave:Connect(function()
                local isCurr = (_clCurrentV ~= nil and _clCurrentV.v == vdata.v)
                TweenService:Create(vBtn, TweenInfo.new(0.1), {BackgroundColor3 = isCurr and Theme.ContentBg or Theme.SidebarBg, BackgroundTransparency = isCurr and 0 or 1}):Play()
                vLbl.TextColor3 = isCurr and Theme.Accent or Theme.TextSecondary
            end)
            PhSkin.Tap(vBtn, function()
                _clDropOpen = false
                _clDropdown.Visible = false
                for _, ch in pairs(_clDropdown:GetChildren()) do
                    if ch:IsA("TextButton") then
                        local l = ch:FindFirstChildWhichIsA("TextLabel")
                        TweenService:Create(ch, TweenInfo.new(0.1), {BackgroundTransparency = 1}):Play()
                        if l then l.TextColor3 = Theme.TextSecondary end
                    end
                end
                vBtn.BackgroundTransparency = 0
                vBtn.BackgroundColor3 = Theme.ContentBg
                vLbl.TextColor3 = Theme.Accent
                _showCLVersion(vdata)
            end)
        end
        end
        _rebuildCLDropdown()

        heroBadge.MouseEnter:Connect(function()
            TweenService:Create(heroBadge, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(0, 200, 235)}):Play()
        end)
        heroBadge.MouseLeave:Connect(function()
            TweenService:Create(heroBadge, TweenInfo.new(0.12), {BackgroundColor3 = Theme.Accent}):Play()
        end)
        PhSkin.Tap(heroBadge, function()
            if #CL_VERSIONS == 0 then
                if _clStartRemote then _showCLStatus("loading"); _clStartRemote() end
                return
            end
            _clDropOpen = not _clDropOpen
            _clDropdown.Visible = _clDropOpen
            if _clDropOpen then
                local ap = heroBadge.AbsolutePosition
                local as = heroBadge.AbsoluteSize
                _clDropdown.Position = UDim2.new(0, ap.X + as.X - 126, 0, ap.Y + as.Y + 4)
            end
        end)

        AddConnection(MainFrame.InputBegan:Connect(function(input)
            if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and _clDropOpen then
                task.defer(function()
                    _clDropOpen = false
                    _clDropdown.Visible = false
                end)
            end
        end))

        local _clFetching = false
        _clStartRemote = function()
            if _clFetching then return end
            _clFetching = true
            task.spawn(function()
                local CHANGELOG_URL = "https://raw.githubusercontent.com/Emdadul01/Phantom-Script/main/changelogs.json"

                local function fetchBody()
                    local url = CHANGELOG_URL .. "?t=" .. os.time()
                    local httpReq = getHttpRequest()
                    if httpReq then
                        local okReq, res = pcall(httpReq, { Url = url, Method = "GET" })
                        if okReq and type(res) == "table" then
                            local status = res.StatusCode or res.status_code or res.Status or 0
                            local body = res.Body or res.body
                            if status == 200 and type(body) == "string" and body ~= "" then return body end
                        end
                    end
                    local okGet, body = pcall(function() return game:HttpGet(url) end)
                    if okGet and type(body) == "string" and body ~= "" then return body end
                    return nil
                end

                local function parse(body)
                    local okDec, data = pcall(HttpService.JSONDecode, HttpService, body)
                    if not okDec or type(data) ~= "table" or type(data.versions) ~= "table" then return nil end
                    local list = {}
                    for _, ver in ipairs(data.versions) do
                        if type(ver) == "table" and type(ver.version) == "string" and type(ver.changes) == "table" then
                            local ch = {}
                            for _, c in ipairs(ver.changes) do
                                if type(c) == "table" and type(c.text) == "string" then
                                    ch[#ch + 1] = { tostring(c.icon or "•"), c.text }
                                end
                            end
                            if #ch > 0 then
                                list[#list + 1] = { v = ver.version, tagline = tostring(ver.tagline or ""), changes = ch }
                            end
                        end
                    end
                    if #list == 0 then return nil end
                    local function vkey(str)
                        local a, b, c = str:match("^(%d+)%.?(%d*)%.?(%d*)")
                        return (tonumber(a) or 0) * 1e6 + (tonumber(b) or 0) * 1e3 + (tonumber(c) or 0)
                    end
                    table.sort(list, function(x, y) return vkey(x.v) > vkey(y.v) end)
                    return list
                end

                local list
                for attempt = 1, 3 do
                    local body = fetchBody()
                    if body then list = parse(body) end
                    if list then break end
                    if attempt < 3 then task.wait(attempt * 1.5) end
                end
                _clFetching = false

                if not _clDropdown or not _clDropdown.Parent then return end
                if not list then pcall(_showCLStatus, "failed") return end

                for i = #CL_VERSIONS, 1, -1 do CL_VERSIONS[i] = nil end
                for i, v in ipairs(list) do CL_VERSIONS[i] = v end
                pcall(_showCLVersion, CL_VERSIONS[1])
                pcall(_rebuildCLDropdown)
            end)
        end
    end

    do
        local discPill = Instance.new("TextButton")
        discPill.Size = UDim2.new(0.96, 0, 0, 36)
        discPill.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
        discPill.Text = ""
        discPill.AutoButtonColor = false
        discPill.Parent = ChangelogFrame
        Instance.new("UICorner", discPill).CornerRadius = UDim.new(0, 9)
        local discIcon = Instance.new("TextLabel", discPill)
        discIcon.Size = UDim2.new(0, 22, 1, 0); discIcon.Position = UDim2.new(0, 12, 0, 0)
        discIcon.BackgroundTransparency = 1; discIcon.Text = "💬"
        discIcon.TextSize = 14; discIcon.Font = Enum.Font.Gotham
        local discLblTx = Instance.new("TextLabel", discPill)
        discLblTx.Size = UDim2.new(1, -50, 1, 0); discLblTx.Position = UDim2.new(0, 36, 0, 0)
        discLblTx.BackgroundTransparency = 1
        discLblTx.Text = "Join Phantom Discord"
        discLblTx.TextColor3 = Color3.new(1,1,1)
        discLblTx.Font = Enum.Font.GothamBold; discLblTx.TextSize = 12
        discLblTx.TextXAlignment = Enum.TextXAlignment.Left
        local discArrow = Instance.new("TextLabel", discPill)
        discArrow.Size = UDim2.new(0, 18, 1, 0); discArrow.Position = UDim2.new(1, -26, 0, 0)
        discArrow.BackgroundTransparency = 1; discArrow.Text = "›"
        discArrow.TextColor3 = Color3.new(1,1,1); discArrow.Font = Enum.Font.GothamBold; discArrow.TextSize = 18
        PhSkin.Tap(discPill, function()
            if setclipboard then setclipboard("https://discord.gg/JEgsFtwABp"); SendNotification("Discord Link Copied!", Theme.Green)
            else SendNotification("Executor does not support clipboard.", Theme.Red) end
        end)
        discPill.MouseEnter:Connect(function() TweenService:Create(discPill, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(110, 124, 255)}):Play() end)
        discPill.MouseLeave:Connect(function() TweenService:Create(discPill, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(88, 101, 242)}):Play() end)
    end

    createButton(DiscordFrame, "📋 Copy Discord Link", "Click to copy our official Discord server link.", Theme.Accent, function()
        if setclipboard then
            setclipboard("https://discord.gg/JEgsFtwABp")
            SendNotification("Discord Link Copied!", Theme.Green)
        else
            SendNotification("Your executor does not support clipboard copying.", Theme.Red)
        end
    end)

    do
        local clSep = Instance.new("Frame")
        clSep.Size = UDim2.new(0.96, 0, 0, 28)
        clSep.BackgroundTransparency = 1
        clSep.Parent = ChangelogFrame
        local clLine = Instance.new("Frame", clSep)
        clLine.Size = UDim2.new(1, 0, 0, 1); clLine.Position = UDim2.new(0, 0, 0.5, 0)
        clLine.BackgroundColor3 = Theme.Outline; clLine.BorderSizePixel = 0
        _clSepLbl = Instance.new("TextLabel", clSep)
        _clSepLbl.Size = UDim2.new(0, 0, 1, 0); _clSepLbl.AutomaticSize = Enum.AutomaticSize.X
        _clSepLbl.Position = UDim2.new(0, 8, 0, 0)
        _clSepLbl.BackgroundColor3 = Theme.MainBg; _clSepLbl.BorderSizePixel = 0
        _clSepLbl.Text = "  ✦ WHAT'S NEW  "
        _clSepLbl.TextColor3 = Theme.Accent; _clSepLbl.Font = Enum.Font.GothamBold; _clSepLbl.TextSize = 9
        _showCLStatus("loading")
        if _clStartRemote then _clStartRemote() end
    end

    openKeybindPopup = function(featureName, refreshVisualFn, toggleObjRef)
        local existing = ScreenGui:FindFirstChild("PhantomKeybindPopup")
        if existing then existing:Destroy() end

        local overlay = Instance.new("Frame")
        overlay.Name = "PhantomKeybindPopup"
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.new(0, 0, 0)
        overlay.BackgroundTransparency = 0.55
        overlay.ZIndex = 5000
        overlay.Parent = ScreenGui

        local popup = Instance.new("Frame")
        popup.Name = "PopupFrame"
        popup.Size = UDim2.new(0, 300, 0, 218)
        popup.Position = UDim2.new(0.5, -150, 0.58, -109)
        popup.BackgroundColor3 = Theme.SidebarBg
        popup.BackgroundTransparency = 1
        popup.ZIndex = 5001
        popup.Parent = overlay
        Instance.new("UICorner", popup).CornerRadius = UDim.new(0, 14)
        AddStroke(popup, Theme.Accent, 1.5)

        local titleBar = Instance.new("Frame", popup)
        titleBar.Size = UDim2.new(1, 0, 0, 42); titleBar.BackgroundColor3 = Theme.ContentBg
        titleBar.BorderSizePixel = 0; titleBar.ZIndex = 5002
        Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 14)
        local tFix = Instance.new("Frame", titleBar)
        tFix.Size = UDim2.new(1,0,0,14); tFix.Position = UDim2.new(0,0,1,-14)
        tFix.BackgroundColor3 = Theme.ContentBg; tFix.BorderSizePixel = 0; tFix.ZIndex = 5002
        local tIcon = Instance.new("TextLabel", titleBar)
        tIcon.Size = UDim2.new(0,28,1,0); tIcon.Position = UDim2.new(0,12,0,0)
        tIcon.BackgroundTransparency=1; tIcon.Text="⌨️"; tIcon.TextSize=16
        tIcon.TextColor3=Theme.Accent; tIcon.Font=Enum.Font.GothamBold; tIcon.ZIndex=5003
        local tLbl = Instance.new("TextLabel", titleBar)
        tLbl.Size = UDim2.new(1,-80,1,0); tLbl.Position = UDim2.new(0,44,0,0)
        tLbl.BackgroundTransparency=1; tLbl.Text="Set Keybind"
        tLbl.TextColor3=Theme.TextPrimary; tLbl.Font=Enum.Font.GothamBold
        tLbl.TextSize=13; tLbl.TextXAlignment=Enum.TextXAlignment.Left; tLbl.ZIndex=5003
        local closeX = Instance.new("TextButton", titleBar)
        closeX.Size=UDim2.new(0,26,0,26); closeX.Position=UDim2.new(1,-34,0.5,-13)
        closeX.BackgroundColor3=Color3.fromRGB(50,30,30); closeX.Text="X"
        closeX.TextColor3=Theme.Red; closeX.Font=Enum.Font.GothamBold; closeX.TextSize=11
        closeX.ZIndex=5003; Instance.new("UICorner",closeX).CornerRadius=UDim.new(1,0)

        local featLbl = Instance.new("TextLabel", popup)
        featLbl.Size=UDim2.new(1,-24,0,18); featLbl.Position=UDim2.new(0,12,0,50)
        featLbl.BackgroundTransparency=1; featLbl.ZIndex=5002
        featLbl.Text="Feature:  "..featureName; featLbl.TextColor3=Theme.TextSecondary
        featLbl.Font=Enum.Font.Gotham; featLbl.TextSize=10
        featLbl.TextXAlignment=Enum.TextXAlignment.Left
        featLbl.TextTruncate=Enum.TextTruncate.AtEnd

        local keyBox = Instance.new("Frame", popup)
        keyBox.Size=UDim2.new(1,-24,0,48); keyBox.Position=UDim2.new(0,12,0,74)
        keyBox.BackgroundColor3=Theme.ContentBg; keyBox.ZIndex=5002
        Instance.new("UICorner",keyBox).CornerRadius=UDim.new(0,10)
        local kbStk = AddStroke(keyBox, Theme.Outline, 1.5)
        local keyLbl = Instance.new("TextLabel", keyBox)
        keyLbl.Size=UDim2.new(1,0,1,0); keyLbl.BackgroundTransparency=1
        keyLbl.Text="Press any key…"; keyLbl.TextColor3=Theme.TextSecondary
        keyLbl.Font=Enum.Font.GothamBold; keyLbl.TextSize=14; keyLbl.ZIndex=5003
        local keyHint = Instance.new("TextLabel", keyBox)
        keyHint.Size=UDim2.new(1,0,0,14); keyHint.Position=UDim2.new(0,0,1,-16)
        keyHint.BackgroundTransparency=1; keyHint.Text="Esc to cancel"
        keyHint.TextColor3=Theme.TextSecondary; keyHint.Font=Enum.Font.Gotham
        keyHint.TextSize=8; keyHint.ZIndex=5003

        local ctrlRow = Instance.new("TextButton", popup)
        ctrlRow.Size=UDim2.new(1,-24,0,32); ctrlRow.Position=UDim2.new(0,12,0,130)
        ctrlRow.BackgroundColor3=Theme.ContentBg; ctrlRow.Text=""; ctrlRow.AutoButtonColor=false
        ctrlRow.ZIndex=5002; Instance.new("UICorner",ctrlRow).CornerRadius=UDim.new(0,8)
        AddStroke(ctrlRow,Theme.Outline,1)
        local ctrlLbl = Instance.new("TextLabel", ctrlRow)
        ctrlLbl.Size=UDim2.new(0.72,0,1,0); ctrlLbl.Position=UDim2.new(0,10,0,0)
        ctrlLbl.BackgroundTransparency=1; ctrlLbl.Text="Require  Ctrl + Key"
        ctrlLbl.TextColor3=Theme.TextPrimary; ctrlLbl.Font=Enum.Font.GothamMedium
        ctrlLbl.TextSize=11; ctrlLbl.TextXAlignment=Enum.TextXAlignment.Left; ctrlLbl.ZIndex=5003
        local swBg = Instance.new("Frame", ctrlRow)
        swBg.Size=UDim2.new(0,36,0,20); swBg.Position=UDim2.new(1,-44,0.5,-10)
        swBg.BackgroundColor3=Color3.fromRGB(45,45,55); swBg.ZIndex=5003
        Instance.new("UICorner",swBg).CornerRadius=UDim.new(1,0)
        local swDot = Instance.new("Frame", swBg)
        swDot.Size=UDim2.new(0,14,0,14); swDot.Position=UDim2.new(0,3,0.5,-7)
        swDot.BackgroundColor3=Color3.fromRGB(160,160,175); swDot.ZIndex=5004
        Instance.new("UICorner",swDot).CornerRadius=UDim.new(1,0)

        local clearBtn = Instance.new("TextButton", popup)
        clearBtn.Size=UDim2.new(0.44,0,0,30); clearBtn.Position=UDim2.new(0,12,1,-40)
        clearBtn.BackgroundColor3=Theme.ContentBg; clearBtn.Text="🗑  Clear"
        clearBtn.TextColor3=Theme.Red; clearBtn.Font=Enum.Font.GothamBold; clearBtn.TextSize=11
        clearBtn.ZIndex=5002; Instance.new("UICorner",clearBtn).CornerRadius=UDim.new(0,8)
        AddStroke(clearBtn,Theme.Red,1)
        local saveBtn = Instance.new("TextButton", popup)
        saveBtn.Size=UDim2.new(0.44,0,0,30); saveBtn.Position=UDim2.new(1,-144,1,-40)
        saveBtn.BackgroundColor3=Theme.Accent; saveBtn.Text="✓  Save"
        saveBtn.TextColor3=Theme.MainBg; saveBtn.Font=Enum.Font.GothamBold; saveBtn.TextSize=11
        saveBtn.ZIndex=5002; Instance.new("UICorner",saveBtn).CornerRadius=UDim.new(0,8)

        local capturedKey = nil
        local ctrlRequired = false
        local existingKb = Settings.Keybinds[featureName]
        if existingKb and existingKb.key then
            capturedKey = existingKb.key
            ctrlRequired = existingKb.ctrl == true
            keyLbl.Text = capturedKey
            keyLbl.TextColor3 = Theme.Accent
            TweenService:Create(kbStk, TweenInfo.new(0.15), {Color = Theme.Accent}):Play()
        end

        local function updateCtrlSw()
            TweenService:Create(swDot, TweenInfo.new(0.18), {
                Position = ctrlRequired and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7),
                BackgroundColor3 = ctrlRequired and Color3.new(1,1,1) or Color3.fromRGB(160,160,175)
            }):Play()
            TweenService:Create(swBg, TweenInfo.new(0.18), {BackgroundColor3 = ctrlRequired and Theme.Accent or Color3.fromRGB(45,45,55)}):Play()
        end
        updateCtrlSw()

        PhSkin.Tap(ctrlRow, function()
            ctrlRequired = not ctrlRequired; updateCtrlSw()
        end)

        TweenService:Create(popup, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5,-150,0.5,-109),
            BackgroundTransparency = 0
        }):Play()

        local pulseRunning = true
        task.spawn(function()
            while pulseRunning and overlay.Parent do
                if capturedKey == nil then
                    TweenService:Create(kbStk, TweenInfo.new(0.5), {Color = Theme.Accent}):Play()
                    task.wait(0.5)
                    if kbStk and capturedKey == nil then
                        TweenService:Create(kbStk, TweenInfo.new(0.5), {Color = Theme.Outline}):Play()
                    end
                    task.wait(0.5)
                else
                    task.wait(0.2)
                end
            end
        end)

        local keyConn
        keyConn = UserInputService.InputBegan:Connect(function(input, gp)
            if gp then return end
            local kc = input.KeyCode

            if kc == Enum.KeyCode.Unknown then return end
            if kc == Enum.KeyCode.Escape then
                pulseRunning = false
                if keyConn then keyConn:Disconnect() end
                TweenService:Create(popup, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Position = UDim2.new(0.5,-150,0.55,-109), BackgroundTransparency = 1
                }):Play()
                task.delay(0.15, function() if overlay.Parent then overlay:Destroy() end end)
                return
            end

            if kc == Enum.KeyCode.LeftControl or kc == Enum.KeyCode.RightControl
            or kc == Enum.KeyCode.LeftShift or kc == Enum.KeyCode.RightShift
            or kc == Enum.KeyCode.LeftAlt or kc == Enum.KeyCode.RightAlt then return end
            local keyName = tostring(kc):gsub("Enum.KeyCode.","")
            keyName = keyName:gsub("^KeypadZero$","KP0"):gsub("^Keypad","KP")
            keyName = keyName:gsub("^LeftBracket$","["):gsub("^RightBracket$","]")
            keyName = keyName:gsub("^Semicolon$",";"):gsub("^Apostrophe$","'")
            if #keyName > 5 then keyName = keyName:sub(1,5) end
            capturedKey = keyName
            keyLbl.Text = keyName; keyLbl.TextColor3 = Theme.Accent
            TweenService:Create(kbStk, TweenInfo.new(0.12), {Color = Theme.Accent}):Play()
        end)

        local function closePopup()
            pulseRunning = false
            if keyConn then keyConn:Disconnect() end
            TweenService:Create(popup, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(0.5,-150,0.55,-109), BackgroundTransparency = 1
            }):Play()
            task.delay(0.15, function() if overlay.Parent then overlay:Destroy() end end)
        end

        PhSkin.Tap(closeX, closePopup)

        popup.Active = true
        overlay.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                local pos = input.Position
                local pPos = popup.AbsolutePosition
                local pSize = popup.AbsoluteSize
                if pos.X < pPos.X or pos.X > pPos.X + pSize.X or pos.Y < pPos.Y or pos.Y > pPos.Y + pSize.Y then
                    closePopup()
                end
            end
        end)

        PhSkin.Tap(clearBtn, function()
            Settings.Keybinds[featureName] = nil
            saveSettings()
            if refreshVisualFn then refreshVisualFn() end
            SendNotification("Keybind cleared", Theme.Yellow)
            closePopup()
        end)

        PhSkin.Tap(saveBtn, function()
            if not capturedKey then
                SendNotification("Press a key first!", Theme.Red)
                TweenService:Create(keyBox, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(60,20,20)}):Play()
                task.delay(0.2, function() TweenService:Create(keyBox, TweenInfo.new(0.15), {BackgroundColor3 = Theme.ContentBg}):Play() end)
                return
            end
            Settings.Keybinds[featureName] = {key = capturedKey, ctrl = ctrlRequired}
            saveSettings()
            if refreshVisualFn then refreshVisualFn() end
            local label = (ctrlRequired and "Ctrl+" or "") .. capturedKey
            SendNotification("Keybind set: " .. label, Theme.Green)
            closePopup()
        end)
    end

    local function BuildAllTabs()

    local GLOBAL_CHAT_API = "https://phantom-chat-c1bec-default-rtdb.firebaseio.com/global_chat.json"
    local chatMenuW = (Settings.ChatMenuSize and Settings.ChatMenuSize.W) or 340
    local chatMenuH = (Settings.ChatMenuSize and Settings.ChatMenuSize.H) or 420

    local ChatMenu = Instance.new("Frame")
    ChatMenu.Name = "ChatMenu"
    ChatMenu.Size = UDim2.new(0, chatMenuW, 0, chatMenuH)
    ChatMenu.Position = UDim2.new(0.5, 60, 0.5, -210)
    ChatMenu.BackgroundColor3 = Theme.MainBg
    ChatMenu.Visible = false
    ChatMenu.ZIndex = 100
    ChatMenu.Parent = ScreenGui
    Instance.new("UICorner", ChatMenu).CornerRadius = UDim.new(0, 12)
    AddStroke(ChatMenu, Theme.Outline, 1.5)

    local ChatTopBar = Instance.new("Frame")
    ChatTopBar.Size = UDim2.new(1, 0, 0, 42)
    ChatTopBar.BackgroundColor3 = Theme.SidebarBg
    ChatTopBar.ZIndex = 101
    ChatTopBar.Parent = ChatMenu
    Instance.new("UICorner", ChatTopBar).CornerRadius = UDim.new(0, 12)
    local chatHdrFix = Instance.new("Frame", ChatTopBar)
    chatHdrFix.Size = UDim2.new(1, 0, 0, 12); chatHdrFix.Position = UDim2.new(0, 0, 1, -12)
    chatHdrFix.BackgroundColor3 = Theme.SidebarBg; chatHdrFix.BorderSizePixel = 0; chatHdrFix.ZIndex = 101

    local chatDot = Instance.new("Frame", ChatTopBar)
    chatDot.Size = UDim2.new(0, 7, 0, 7); chatDot.Position = UDim2.new(0, 14, 0.5, -3)
    chatDot.BackgroundColor3 = Theme.Accent; chatDot.BorderSizePixel = 0; chatDot.ZIndex = 102
    Instance.new("UICorner", chatDot).CornerRadius = UDim.new(1, 0)

    local chatTitleLbl = Instance.new("TextLabel", ChatTopBar)
    chatTitleLbl.Size = UDim2.new(1, -70, 1, 0); chatTitleLbl.Position = UDim2.new(0, 26, 0, 0)
    chatTitleLbl.BackgroundTransparency = 1; chatTitleLbl.Text = "GLOBAL CHAT"
    chatTitleLbl.TextColor3 = Theme.TextPrimary; chatTitleLbl.Font = Enum.Font.GothamBlack
    chatTitleLbl.TextSize = 12; chatTitleLbl.TextXAlignment = Enum.TextXAlignment.Left; chatTitleLbl.ZIndex = 102

    local ChatCloseBtn = Instance.new("TextButton", ChatTopBar)
    ChatCloseBtn.Size = UDim2.new(0, 24, 0, 24); ChatCloseBtn.Position = UDim2.new(1, -34, 0.5, -12)
    ChatCloseBtn.BackgroundColor3 = Color3.fromRGB(50, 30, 30); ChatCloseBtn.Text = "X"
    ChatCloseBtn.TextColor3 = Theme.Red; ChatCloseBtn.Font = Enum.Font.GothamBold; ChatCloseBtn.TextSize = 11; ChatCloseBtn.ZIndex = 102
    Instance.new("UICorner", ChatCloseBtn).CornerRadius = UDim.new(1, 0)
    PhSkin.Tap(ChatCloseBtn, function() ChatMenu.Visible = false end)
    PhSkin.Tap(ChatBtn, function() ChatMenu.Visible = not ChatMenu.Visible end)

    local chatDivider = Instance.new("Frame", ChatMenu)
    chatDivider.Size = UDim2.new(1, -24, 0, 1); chatDivider.Position = UDim2.new(0, 12, 0, 42)
    chatDivider.BackgroundColor3 = Theme.Outline; chatDivider.BorderSizePixel = 0; chatDivider.ZIndex = 101

    local chatDragging, chatDragInput, chatDragStart, chatStartPos
    local function updateChatDrag(input)
        local delta = input.Position - chatDragStart
        ChatMenu.Position = UDim2.new(chatStartPos.X.Scale, chatStartPos.X.Offset + delta.X, chatStartPos.Y.Scale, chatStartPos.Y.Offset + delta.Y)
    end
    ChatTopBar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then chatDragging, chatDragStart, chatStartPos = true, input.Position, ChatMenu.Position; input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then chatDragging = false end end) end end)
    ChatTopBar.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then chatDragInput = input end end)
    AddConnection(UserInputService.InputChanged:Connect(function(input) if input == chatDragInput and chatDragging then updateChatDrag(input) end end))

    local CHAT_MIN_W, CHAT_MIN_H = 260, 300
    local CHAT_MAX_W, CHAT_MAX_H = 700, 700

    local ChatResizeBtn = Instance.new("TextButton")
    ChatResizeBtn.Name = "ResizeHandle"
    ChatResizeBtn.Size = UDim2.new(0, 24, 0, 24)
    ChatResizeBtn.AnchorPoint = Vector2.new(1, 1)
    ChatResizeBtn.Position = UDim2.new(1, 0, 1, 0)
    ChatResizeBtn.BackgroundTransparency = 1
    ChatResizeBtn.Text = ""
    ChatResizeBtn.ZIndex = 115
    ChatResizeBtn.Parent = ChatMenu

    local crArrow1 = Instance.new("TextLabel")
    crArrow1.Size = UDim2.new(0, 14, 0, 14)
    crArrow1.Position = UDim2.new(0, 0, 0, 0)
    crArrow1.BackgroundTransparency = 1
    crArrow1.Text = "↖"
    crArrow1.TextColor3 = Theme.TextSecondary
    crArrow1.Font = Enum.Font.GothamBold
    crArrow1.TextSize = 12
    crArrow1.ZIndex = 116
    crArrow1.Parent = ChatResizeBtn

    local crArrow2 = Instance.new("TextLabel")
    crArrow2.Size = UDim2.new(0, 14, 0, 14)
    crArrow2.AnchorPoint = Vector2.new(1, 1)
    crArrow2.Position = UDim2.new(1, 0, 1, 0)
    crArrow2.BackgroundTransparency = 1
    crArrow2.Text = "↘"
    crArrow2.TextColor3 = Theme.TextSecondary
    crArrow2.Font = Enum.Font.GothamBold
    crArrow2.TextSize = 12
    crArrow2.ZIndex = 116
    crArrow2.Parent = ChatResizeBtn

    ChatResizeBtn.MouseEnter:Connect(function()
        crArrow1.TextColor3 = Theme.Accent
        crArrow2.TextColor3 = Theme.Accent
    end)
    ChatResizeBtn.MouseLeave:Connect(function()
        crArrow1.TextColor3 = Theme.TextSecondary
        crArrow2.TextColor3 = Theme.TextSecondary
    end)

    local chatResizing = false
    local chatResizeDragStart = nil
    local chatResizeStartSize = nil

    ChatResizeBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            chatResizing = true
            chatResizeDragStart = input.Position
            chatResizeStartSize = ChatMenu.AbsoluteSize
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    chatResizing = false
                end
            end)
        end
    end)

    AddConnection(UserInputService.InputChanged:Connect(function(input)
        if chatResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - chatResizeDragStart
            local newW = math.clamp(chatResizeStartSize.X + delta.X, CHAT_MIN_W, CHAT_MAX_W)
            local newH = math.clamp(chatResizeStartSize.Y + delta.Y, CHAT_MIN_H, CHAT_MAX_H)
            ChatMenu.Size = UDim2.new(0, newW, 0, newH)
            Settings.ChatMenuSize = { W = newW, H = newH }
            saveSettings()
        end
    end))

    local ChatScroll = Instance.new("ScrollingFrame")
    ChatScroll.Size = UDim2.new(1, -16, 1, -98); ChatScroll.Position = UDim2.new(0, 8, 0, 48)
    ChatScroll.BackgroundTransparency = 1; ChatScroll.ScrollBarThickness = 3
    ChatScroll.ScrollBarImageColor3 = Theme.Accent; ChatScroll.ZIndex = 101; ChatScroll.Parent = ChatMenu
    local ChatListLayout = Instance.new("UIListLayout")
    ChatListLayout.Parent = ChatScroll; ChatListLayout.SortOrder = Enum.SortOrder.LayoutOrder; ChatListLayout.Padding = UDim.new(0, 6)
    ChatListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() ChatScroll.CanvasSize = UDim2.new(0, 0, 0, ChatListLayout.AbsoluteContentSize.Y + 10); ChatScroll.CanvasPosition = Vector2.new(0, ChatScroll.CanvasSize.Y.Offset) end)

    local chatInputRow = Instance.new("Frame")
    chatInputRow.Size = UDim2.new(1, -16, 0, 36); chatInputRow.Position = UDim2.new(0, 8, 1, -44)
    chatInputRow.BackgroundTransparency = 1; chatInputRow.ZIndex = 101; chatInputRow.Parent = ChatMenu

    local ChatTextBox = Instance.new("TextBox")
    ChatTextBox.Size = UDim2.new(1, -52, 1, 0)
    ChatTextBox.BackgroundColor3 = Theme.ContentBg; ChatTextBox.Text = ""
    ChatTextBox.PlaceholderText = "Send a message..."; ChatTextBox.TextColor3 = Theme.TextPrimary
    ChatTextBox.Font = Enum.Font.Gotham; ChatTextBox.TextSize = 12
    ChatTextBox.TextXAlignment = Enum.TextXAlignment.Left; ChatTextBox.ZIndex = 102; ChatTextBox.Parent = chatInputRow
    Instance.new("UICorner", ChatTextBox).CornerRadius = UDim.new(0, 8)
    AddStroke(ChatTextBox, Theme.Outline, 1)
    Instance.new("UIPadding", ChatTextBox).PaddingLeft = UDim.new(0, 10)

    local ChatSendBtn = Instance.new("TextButton")
    ChatSendBtn.Size = UDim2.new(0, 44, 0, 36); ChatSendBtn.Position = UDim2.new(1, -44, 0, 0)
    ChatSendBtn.BackgroundColor3 = Theme.Accent; ChatSendBtn.Text = "↑"
    ChatSendBtn.TextColor3 = Theme.MainBg; ChatSendBtn.Font = Enum.Font.GothamBlack
    ChatSendBtn.TextSize = 18; ChatSendBtn.ZIndex = 102; ChatSendBtn.Parent = chatInputRow
    Instance.new("UICorner", ChatSendBtn).CornerRadius = UDim.new(0, 8)

    local chatInputDivider = Instance.new("Frame", ChatMenu)
    chatInputDivider.Size = UDim2.new(1, -24, 0, 1); chatInputDivider.Position = UDim2.new(0, 12, 1, -48)
    chatInputDivider.BackgroundColor3 = Theme.Outline; chatInputDivider.BorderSizePixel = 0; chatInputDivider.ZIndex = 101

    local function CreateChatMessage(userId, dispName, usrName, msgText)
        local msgFrame = Instance.new("Frame")
        msgFrame.Size = UDim2.new(1, 0, 0, 50)
        msgFrame.BackgroundColor3 = Theme.ContentBg
        msgFrame.ZIndex = 101
        msgFrame.Parent = ChatScroll
        Instance.new("UICorner", msgFrame).CornerRadius = UDim.new(0, 8)

        local avatar = Instance.new("ImageLabel")
        avatar.Size = UDim2.new(0, 34, 0, 34); avatar.Position = UDim2.new(0, 8, 0.5, -17)
        avatar.BackgroundColor3 = Theme.SidebarBg; avatar.ZIndex = 102; avatar.Parent = msgFrame
        Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
        pcall(function() avatar.Image = game.Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420) end)

        local dNameLbl = Instance.new("TextLabel")
        dNameLbl.Size = UDim2.new(1, -58, 0, 15); dNameLbl.Position = UDim2.new(0, 50, 0, 6)
        dNameLbl.BackgroundTransparency = 1; dNameLbl.Text = dispName
        dNameLbl.TextColor3 = Theme.TextPrimary; dNameLbl.Font = Enum.Font.GothamBold
        dNameLbl.TextSize = 11; dNameLbl.TextXAlignment = Enum.TextXAlignment.Left; dNameLbl.ZIndex = 102; dNameLbl.Parent = msgFrame

        local uNameLbl = Instance.new("TextLabel")
        uNameLbl.Size = UDim2.new(1, -58, 0, 11); uNameLbl.Position = UDim2.new(0, 50, 0, 20)
        uNameLbl.BackgroundTransparency = 1; uNameLbl.Text = "@" .. usrName
        uNameLbl.TextColor3 = Theme.TextSecondary; uNameLbl.Font = Enum.Font.Gotham
        uNameLbl.TextSize = 9; uNameLbl.TextXAlignment = Enum.TextXAlignment.Left; uNameLbl.ZIndex = 102; uNameLbl.Parent = msgFrame

        local msgLbl = Instance.new("TextLabel")
        msgLbl.Size = UDim2.new(1, -58, 0, 0); msgLbl.Position = UDim2.new(0, 50, 0, 32)
        msgLbl.AutomaticSize = Enum.AutomaticSize.Y
        msgLbl.BackgroundTransparency = 1; msgLbl.Text = msgText
        msgLbl.TextColor3 = Theme.TextPrimary; msgLbl.Font = Enum.Font.Gotham
        msgLbl.TextSize = 11; msgLbl.TextXAlignment = Enum.TextXAlignment.Left
        msgLbl.TextWrapped = true; msgLbl.ZIndex = 102; msgLbl.Parent = msgFrame

        task.defer(function()
            msgFrame.Size = UDim2.new(1, 0, 0, math.max(50, 36 + msgLbl.AbsoluteSize.Y + 4))
        end)
    end

    local lastChatTime = 0
    local LoadedFirebaseKeys = {}
    local LocalSentMessages = {}

    local function HandleSendMsg()
        local txt = ChatTextBox.Text
        if txt and txt ~= "" then
            if Player.Name ~= "TheMagge" and tick() - lastChatTime < 3 then
                SendNotification("Chat spam cooldown active! Please wait.", Theme.Red)
                return
            end
            lastChatTime = tick()

            local msgId = HttpService:GenerateGUID(false)
            LocalSentMessages[msgId] = true

            CreateChatMessage(Player.UserId, Player.DisplayName, Player.Name, txt)

            task.spawn(function()
                local httpRequest = getHttpRequest()
                if httpRequest and GLOBAL_CHAT_API ~= "" then
                    pcall(function()
                        local data = { MsgId = msgId, UserId = Player.UserId, DisplayName = Player.DisplayName, UserName = Player.Name, Message = txt }
                        httpRequest({ Url = GLOBAL_CHAT_API, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode(data) })
                    end)
                end
            end)
            ChatTextBox.Text = ""
        end
    end

    PhSkin.Tap(ChatSendBtn, HandleSendMsg)
    ChatTextBox.FocusLost:Connect(function(enter) if enter then HandleSendMsg() end end)

    local lastFetchTime = 0
    local _chatFetchRunning = true
    AddConnection({Connected=true, Disconnect=function() _chatFetchRunning=false end})
    task.spawn(function()
        while _chatFetchRunning do
            task.wait(0.2)
            if not _chatFetchRunning then break end
            if ChatMenu.Visible and GLOBAL_CHAT_API ~= "" then
                if tick() - lastFetchTime >= 1.5 then
                    lastFetchTime = tick()
                    local httpRequest = getHttpRequest()
                    if httpRequest then
                        pcall(function()
                            local fetchUrl = GLOBAL_CHAT_API .. '?orderBy="%24key"&limitToLast=20&nocache=' .. tostring(tick())
                            local response = httpRequest({
                                Url = fetchUrl,
                                Method = "GET",
                                Headers = {
                                    ["Cache-Control"] = "no-cache",
                                    ["Pragma"] = "no-cache"
                                }
                            })

                            if response and response.StatusCode == 200 then
                                local data = HttpService:JSONDecode(response.Body)
                                if data and type(data) == "table" then
                                    local keys = {}
                                    for key, _ in pairs(data) do table.insert(keys, key) end
                                    table.sort(keys)

                                    for _, key in ipairs(keys) do
                                        if not LoadedFirebaseKeys[key] then
                                            LoadedFirebaseKeys[key] = true
                                            local msgData = data[key]

                                            if not msgData.MsgId or not LocalSentMessages[msgData.MsgId] then
                                                CreateChatMessage(msgData.UserId, msgData.DisplayName, msgData.UserName, msgData.Message)
                                            end
                                        end
                                    end
                                end
                            end
                        end)
                    end
                end
            end
        end
    end)

    createToggleSwitch(TagsFrame, "💬 Enable Global Chat", "Enable cross-game chat with other script users.", function(state) ChatBtn.Visible = state; if not state then ChatMenu.Visible = false end end, false, false)

local toggleFling
flinging, Noclipping = false, nil
local function FlingNoclipLoop()
    if not flinging then return end
    local list = V6S.ownParts()
    if list then
        for i = 1, #list do
            local p = list[i]
            if p.CanCollide then p.CanCollide = false end
        end
    end
end

do
toggleFling = function(state)
    flinging = state; local char = Player.Character
    if state then
        if char then
            for _, child in pairs(char:GetDescendants()) do if child:IsA("BasePart") then child.CustomPhysicalProperties, child.CanCollide, child.Massless = PhysicalProperties.new(100, 0.3, 0.5), false, true; pcall(function() child.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end) end end
            if Noclipping then Noclipping:Disconnect() end; Noclipping = AddConnection(RunService.Stepped:Connect(FlingNoclipLoop))
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                local bambam = Instance.new("BodyAngularVelocity")
                bambam.Name, bambam.Parent, bambam.AngularVelocity, bambam.MaxTorque, bambam.P = "Phantom_Fling", root, Vector3.new(0, 99999, 0), Vector3.new(0, 9e9, 0), 9e9
                task.spawn(function() while flinging and root and root.Parent do bambam.AngularVelocity = Vector3.new(0, 99999, 0); task.wait(0.2); bambam.AngularVelocity = Vector3.new(0, 0, 0); task.wait(0.1) end; if bambam then bambam:Destroy() end end)
            end
        end
    else
        if Noclipping then Noclipping:Disconnect(); Noclipping = nil end
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root and root:FindFirstChild("Phantom_Fling") then root.Phantom_Fling:Destroy() end
            if root then pcall(function() root.AssemblyLinearVelocity = Vector3.new(0,0,0); root.AssemblyAngularVelocity = Vector3.new(0,0,0) end) end
            for _, child in pairs(char:GetDescendants()) do if child:IsA("BasePart") then child.CustomPhysicalProperties, child.Massless = nil, false end end
            local hum = char:FindFirstChild("Humanoid"); if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
        end
    end
end

end

    createSectionHeader(CombatFrame, "💊  AUTO HEAL")
    do
        local _healConn = nil
        createToggleSwitch(CombatFrame, "💊 Auto Heal", "Continuously restores your health every 0.5 seconds.", function(state)
            if _healConn then _healConn:Disconnect(); _healConn = nil end
            if state then
                _healConn = AddConnection(RunService.Heartbeat:Connect(function()
                    local char = Player.Character
                    local hum  = char and char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.MaxHealth > 0 and hum.Health < hum.MaxHealth then
                        hum.Health = math.min(hum.Health + 2, hum.MaxHealth)
                    end
                end))
                SendNotification("Auto Heal Enabled!", Theme.Green)
            else
                SendNotification("Auto Heal Disabled!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(CombatFrame, "⚡  GOD MODE")
    do
        local _godConn    = nil
        local _godCharConn = nil

        local function _applyGod(char)
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hum then return end

            hum.MaxHealth = math.huge
            hum.Health    = math.huge
        end

        createToggleSwitch(CombatFrame, "⚡ God Mode (Health Lock)", "Sets your health to infinite so you cannot die.", function(state)
            if _godConn     then _godConn:Disconnect();     _godConn = nil     end
            if _godCharConn then _godCharConn:Disconnect(); _godCharConn = nil end
            if state then
                _applyGod(Player.Character)
                _godConn = AddConnection(RunService.Heartbeat:Connect(function()
                    local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        if hum.MaxHealth ~= math.huge then hum.MaxHealth = math.huge end
                        if hum.Health < 1e10 then hum.Health = math.huge end
                    end
                end))
                _godCharConn = AddConnection(Player.CharacterAdded:Connect(function(c)
                    task.wait(0.3); _applyGod(c)
                end))
                SendNotification("God Mode Enabled! You cannot die.", Theme.Green)
            else
                local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.MaxHealth = 100; hum.Health = math.min(100, hum.MaxHealth) end
                SendNotification("God Mode Disabled!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(CombatFrame, "🗡️  NPC TOOLS")
    createButton(CombatFrame, "🗡️ Kill All NPCs", "Destroy the Humanoid of every NPC in workspace.", Theme.Red, function()
        local count = 0
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Humanoid") then
                local model = v:FindFirstAncestorOfClass("Model")
                if model and not game.Players:GetPlayerFromCharacter(model) then
                    pcall(function() v.Health = 0; count = count + 1 end)
                end
            end
        end
        SendNotification("Killed " .. count .. " NPCs!", Theme.Red)
    end)

    combatSelectedPlayer = nil
    PhSkin.Inspect.bind("combat", function() return combatSelectedPlayer end, function(p) combatSelectedPlayer = p end)

    createSectionHeader(CombatFrame, "🌪️  FLING")
    createButton(CombatFrame, "🌪️ Fling Selected Player", "Teleport to and fling the selected target.", Theme.Red, function()
        local combatSelectedPlayer = PhSkin.Inspect.get("🌪️ Fling Selected Player")
        if combatSelectedPlayer then
            task.spawn(function()
                local char = Player.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local originalPos = root.CFrame; toggleFling(true); SendNotification("Flinging " .. combatSelectedPlayer.Name .. "...", Theme.Accent)
                    local t = 0
                    while t < 1 do if combatSelectedPlayer.Character and combatSelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then root.CFrame = combatSelectedPlayer.Character.HumanoidRootPart.CFrame else break end; task.wait(0.05); t = t + 0.05 end
                    toggleFling(false); pcall(function() root.AssemblyLinearVelocity = Vector3.new(0,0,0) end); root.CFrame = originalPos; SendNotification("Finished Flinging", Theme.Green)
                end
            end)
        else SendNotification("Select a target first!", Theme.Red) end
    end)

    createButton(CombatFrame, "🌪️ Fling All Players", "Teleport to and fling everyone in the server.", Theme.Red, function()
        task.spawn(function()
            local char = Player.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local originalPos = root.CFrame; toggleFling(true); SendNotification("Flinging All Players...", Theme.Accent)
                for _, p in pairs(game.Players:GetPlayers()) do
                    if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local t = 0
                        while t < 0.7 do if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then root.CFrame = p.Character.HumanoidRootPart.CFrame else break end; task.wait(0.05); t = t + 0.05 end
                    end
                end
                toggleFling(false); pcall(function() root.AssemblyLinearVelocity = Vector3.new(0,0,0) end); root.CFrame = originalPos; SendNotification("Finished Flinging Everyone", Theme.Green)
            end
        end)
    end)

    createToggleSwitch(CombatFrame, "🌪️ Fling", "Spin intensely to launch other players.", toggleFling)

    local _sfNoclipConn = nil
    local silentFlinging = false

    createToggleSwitch(CombatFrame, "👻 Silent Fling", "Flings nearby players — no visible spin, noclip enabled, character stays normal.", function(state)
        silentFlinging = state
        if _sfNoclipConn then _sfNoclipConn:Disconnect(); _sfNoclipConn = nil end

        if state then
            _sfNoclipConn = AddConnection(RunService.Stepped:Connect(function()
                local char = Player.Character
                if not char then return end
                local list = V6S.ownParts()
                if list then
                    for i = 1, #list do
                        local part = list[i]
                        if part.CanCollide then part.CanCollide = false end
                    end
                end
            end))

            SendNotification("Silent Fling ON!", Theme.Red)

            task.spawn(function()
                local movel = 0.1
                while silentFlinging do
                    RunService.Heartbeat:Wait()
                    local char = Player.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")

                    if char and char.Parent and root and root.Parent then
                        local vel = root.AssemblyLinearVelocity
                        root.AssemblyLinearVelocity = vel * 10000 + Vector3.new(0, 10000, 0)

                        RunService.RenderStepped:Wait()
                        if char and char.Parent and root and root.Parent then
                            root.AssemblyLinearVelocity = vel
                        end

                        RunService.Stepped:Wait()
                        if char and char.Parent and root and root.Parent then
                            root.AssemblyLinearVelocity = vel + Vector3.new(0, movel, 0)
                            movel = movel * -1
                        end
                    end
                end

                local char = Player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
                    pcall(function() root.AssemblyAngularVelocity = Vector3.new(0, 0, 0) end)
                end
            end)

        else
            local char = Player.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        local isAccessoryHandle = part.Parent and part.Parent:IsA("Accessory")
                        part.CanCollide = not isAccessoryHandle
                    end
                end
            end
            SendNotification("Silent Fling OFF!", Theme.Green)
        end
    end, false, true)

    createSectionHeader(CombatFrame, "🌀  FLING V2 (R6 & R15)")

    do
        local function _SkidFlingV2Impl(TargetPlayer)
            local Character = Player.Character
            local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
            local RootPart = Humanoid and Humanoid.RootPart

            local TCharacter = TargetPlayer.Character
            local THumanoid
            local TRootPart
            local THead
            local Accessory
            local Handle

            if TCharacter:FindFirstChildOfClass("Humanoid") then
                THumanoid = TCharacter:FindFirstChildOfClass("Humanoid")
            end
            if THumanoid and THumanoid.RootPart then
                TRootPart = THumanoid.RootPart
            end
            if TCharacter:FindFirstChild("Head") then
                THead = TCharacter.Head
            end
            if TCharacter:FindFirstChildOfClass("Accessory") then
                Accessory = TCharacter:FindFirstChildOfClass("Accessory")
            end
            if Accessory and Accessory:FindFirstChild("Handle") then
                Handle = Accessory.Handle
            end

            if Character and Humanoid and RootPart then
                if RootPart.Velocity.Magnitude < 50 then
                    getgenv().OldPos = RootPart.CFrame
                end
                if THumanoid and THumanoid.Sit then
                    return SendNotification(TargetPlayer.Name .. " is sitting", Theme.Red)
                end
                if THead then
                    workspace.CurrentCamera.CameraSubject = THead
                elseif not THead and Handle then
                    workspace.CurrentCamera.CameraSubject = Handle
                elseif THumanoid and TRootPart then
                    workspace.CurrentCamera.CameraSubject = THumanoid
                end
                if not TCharacter:FindFirstChildWhichIsA("BasePart") then
                    return
                end

                local FPos = function(BasePart, Pos, Ang)
                    RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
                    RootPart.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
                    RootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
                    pcall(function()
                        RootPart.AssemblyLinearVelocity = Vector3.new(9e7, 9e7 * 10, 9e7)
                        RootPart.AssemblyAngularVelocity = Vector3.new(9e8, 9e8, 9e8)
                    end)
                end

                local SFBasePart = function(BasePart)
                    local TimeToWait = 2
                    local Time = tick()
                    local Angle = 0

                    repeat
                        if RootPart and THumanoid then
                            if BasePart.Velocity.Magnitude < 50 then
                                Angle = Angle + 100

                                FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(2.25, 1.5, -2.25) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(-2.25, -1.5, 2.25) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection,CFrame.Angles(math.rad(Angle), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection,CFrame.Angles(math.rad(Angle), 0, 0))
                                task.wait()
                            else
                                FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, -THumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, 1.5, TRootPart.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, -TRootPart.Velocity.Magnitude / 1.25), CFrame.Angles(0, 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, 1.5, TRootPart.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5 ,0), CFrame.Angles(math.rad(-90), 0, 0))
                                task.wait()

                                FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                                task.wait()
                            end
                        else
                            break
                        end
                    until BasePart.Velocity.Magnitude > 500 or BasePart.Parent ~= TargetPlayer.Character or TargetPlayer.Parent ~= game.Players or not TargetPlayer.Character == TCharacter or (not THumanoid) or THumanoid.Sit or Humanoid.Health <= 0 or tick() > Time + TimeToWait
                end

                local _savedFPDH = workspace.FallenPartsDestroyHeight
                workspace.FallenPartsDestroyHeight = 0/0

                local BV = Instance.new("BodyVelocity")
                BV.Name = "EpixVel"
                BV.Parent = RootPart
                BV.Velocity = Vector3.new(9e8, 9e8, 9e8)
                BV.MaxForce = Vector3.new(1/0, 1/0, 1/0)

                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

                Humanoid:ChangeState(Enum.HumanoidStateType.Physics)

                local _sfOk, _sfErr = pcall(function()
                    if TRootPart and THead then
                        if (TRootPart.CFrame.p - THead.CFrame.p).Magnitude > 5 then
                            SFBasePart(THead)
                        else
                            SFBasePart(TRootPart)
                        end
                    elseif TRootPart and not THead then
                        SFBasePart(TRootPart)
                    elseif not TRootPart and THead then
                        SFBasePart(THead)
                    elseif not TRootPart and not THead and Accessory and Handle then
                        SFBasePart(Handle)
                    else
                        error("Target is missing everything")
                    end
                end)

                pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                pcall(function() BV:Destroy() end)
                pcall(function() Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end)

                if not _sfOk then
                    workspace.FallenPartsDestroyHeight = _savedFPDH
                    workspace.CurrentCamera.CameraSubject = Humanoid
                    return SendNotification(tostring(_sfErr):match("Target is missing everything") and "Target is missing everything" or "Fling V2 error, target skipped", Theme.Red)
                end

                workspace.CurrentCamera.CameraSubject = Humanoid

                local _returnTries = 0
                repeat
                    RootPart.CFrame = getgenv().OldPos * CFrame.new(0, .5, 0)
                    Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, .5, 0))
                    Humanoid:ChangeState("GettingUp")
                    table.foreach(Character:GetChildren(), function(_, x)
                        if x:IsA("BasePart") then
                            x.Velocity, x.RotVelocity = Vector3.new(), Vector3.new()
                        end
                    end)
                    task.wait()
                    _returnTries = _returnTries + 1
                until (RootPart.Position - getgenv().OldPos.p).Magnitude < 25 or _returnTries > 90
                workspace.FallenPartsDestroyHeight = _savedFPDH
            else
                return SendNotification("Random error", Theme.Red)
            end
        end

        local function SkidFlingV2(TargetPlayer)
            _G.Phantom_FlingInProgress = true
            local ok, err = pcall(_SkidFlingV2Impl, TargetPlayer)
            _G.Phantom_FlingInProgress = false
            if not ok then
                warn("[Fling V2] " .. tostring(err))
            end
        end

        createButton(CombatFrame, "🌀 Fling V2 — Selected Player",
            "Original cosmos SkidFling, exact and unmodified. Works on R6 & R15.",
            Theme.Red, function()
                local combatSelectedPlayer = PhSkin.Inspect.get("🌀 Fling V2 — Selected Player")
                if not combatSelectedPlayer then
                    SendNotification("Select a target first!", Theme.Red); return
                end
                task.spawn(function()
                    SendNotification("Fling V2 → " .. combatSelectedPlayer.Name .. "...", Theme.Accent)
                    SkidFlingV2(combatSelectedPlayer)
                    SendNotification("Fling V2 done!", Theme.Green)
                end)
            end)

        createButton(CombatFrame, "🌀 Fling V2 — All Players",
            "Original cosmos SkidFling on every player in the server.",
            Theme.Red, function()
                task.spawn(function()
                    local targets = {}
                    for _, p in pairs(game.Players:GetPlayers()) do
                        if p ~= Player then table.insert(targets, p) end
                    end
                    if #targets == 0 then
                        SendNotification("No other players found!", Theme.Red); return
                    end
                    SendNotification("Fling V2 → All (" .. #targets .. " players)...", Theme.Accent)
                    for _, p in ipairs(targets) do
                        if p and p.Parent then
                            local ok, err = pcall(SkidFlingV2, p)
                            if not ok then
                                warn("[Fling V2] Skipped " .. tostring(p and p.Name) .. ": " .. tostring(err))
                            end
                        end
                    end
                    SendNotification("Fling V2 done!", Theme.Green)
                end)
            end)

        do
            local _v2loopEnabled = false
            local _v2loopToggle  = nil
            _v2loopToggle = createToggleSwitch(CombatFrame, "🔁 Loop Kill V2",
                "Continuously runs the original SkidFling on the selected target.",
                function(state)
                    _v2loopEnabled = state
                    if state then
                        if not PhSkin.Inspect.get("🔁 Loop Kill V2") then
                            SendNotification("Tap the 👤 Select chip on this row first!", Theme.Red)
                            task.defer(function()
                                if _v2loopToggle then _v2loopToggle:SetState(false) end
                            end)
                            return
                        end
                        SendNotification("Loop Kill V2 started!", Theme.Red)
                        task.spawn(function()
                            while _v2loopEnabled do
                                local lkt = PhSkin.Inspect.get("🔁 Loop Kill V2")
                                if lkt and lkt.Parent and lkt.Character then
                                    local ok, err = pcall(SkidFlingV2, lkt)
                                    if not ok then
                                        warn("[Loop Kill V2] " .. tostring(err))
                                        task.wait(0.5)
                                    end
                                else
                                    task.wait(0.5)
                                end
                            end
                        end)
                    else
                        SendNotification("Loop Kill V2 stopped!", Theme.Green)
                    end
                end, false, true)
        end
    end

    killAuraEnabled, killAuraRange = false, 20

createSectionHeader(UtilityFrame, "🛡️  DEFENSE & UTILITY")
    local autoLeaveEnabled, autoLeaveHP = false, 20
    createToggleSwitch(UtilityFrame, "🚪 Auto Leave (Low HP)", "Instantly kicks you to save your bounty/stats if health drops too low.", function(state)
        autoLeaveEnabled = state
        if state then
            task.spawn(function()
                while autoLeaveEnabled do
                    local char = Player.Character
                    local hum = char and char:FindFirstChild("Humanoid")
                    if hum and hum.Health > 0 and hum.Health <= autoLeaveHP then
                        Player:Kick("Phantom Auto Leave: Health dropped below " .. autoLeaveHP)
                    end
                    task.wait(0.2)
                end
            end)
        end
    end, false, true)
    createSlider(UtilityFrame, "🚪 Auto Leave HP", "Health threshold to disconnect at.", 1, 100, 20, function(val) autoLeaveHP = val end)

    createSectionHeader(UtilityFrame, "🛡️  ANTI & PROTECTION")

    antiFlingEnabled = false
    local antiFlingConn = nil
    createToggleSwitch(UtilityFrame, "🛡️ Anti-Fling", "Protects your character by disabling collision on all other players' parts every frame. State saves — auto-enables on re-execute.", function(state)
        antiFlingEnabled = state
        _G.Phantom_AntiFling = state
        if state then
            if antiFlingConn then antiFlingConn:Disconnect(); antiFlingConn = nil end
            antiFlingConn = AddConnection(RunService.Stepped:Connect(V6S.antiFlingStep))
            SendNotification("Anti-Fling Enabled!", Theme.Green)
        else
            if antiFlingConn then antiFlingConn:Disconnect(); antiFlingConn = nil end
            SendNotification("Anti-Fling Disabled!", Theme.Red)
        end
    end, true, false)
    if Settings["🛡️ Anti-Fling"] then
        antiFlingEnabled = true; _G.Phantom_AntiFling = true
        antiFlingConn = AddConnection(RunService.Stepped:Connect(V6S.antiFlingStep))
    end

    antiCFrameEnabled, antiCFrameLastCF = false, nil
    local function startAntiCFrameMonitor()
        local r = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if r then antiCFrameLastCF = r.CFrame end
        AddConnection(Player.CharacterAdded:Connect(function() antiCFrameLastCF = nil end))
        antiCFrameConn = AddConnection(RunService.Heartbeat:Connect(function()
            local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
            if root and antiCFrameEnabled and not _G.Phantom_FlingInProgress and tick() >= (_G.Phantom_TpBypass or 0) then
                if antiCFrameLastCF then
                    local dist = (root.CFrame.Position - antiCFrameLastCF.Position).Magnitude
                    if dist > 50 and dist < 800 then
                        pcall(function() root.CFrame = antiCFrameLastCF end)
                    else
                        antiCFrameLastCF = root.CFrame
                    end
                else
                    antiCFrameLastCF = root.CFrame
                end
            elseif root and antiCFrameEnabled and (_G.Phantom_FlingInProgress or tick() < (_G.Phantom_TpBypass or 0)) then
                antiCFrameLastCF = root.CFrame
            end
        end))
    end
    createToggleSwitch(UtilityFrame, "🔒 Anti-CFrame Teleport", "Prevents the server from forcibly teleporting your character's position.", function(state)
        antiCFrameEnabled = state
        if antiCFrameConn then antiCFrameConn:Disconnect(); antiCFrameConn = nil end
        if state then
            startAntiCFrameMonitor()
            SendNotification("Anti-CFrame Teleport Enabled!", Theme.Green)
        else
            antiCFrameLastCF = nil
            SendNotification("Anti-CFrame Teleport Disabled!", Theme.Red)
        end
    end, true, false)
    if Settings["🔒 Anti-CFrame Teleport"] then
        antiCFrameEnabled = true; startAntiCFrameMonitor()
    end

    createSectionHeader(CombatFrame, "⚔️  AURA & AUTO")
    createToggleSwitch(CombatFrame, "☠️ Kill Aura", "Auto-flings players within a set range.", function(state)
        killAuraEnabled = state
        if state then
            task.spawn(function()
                while killAuraEnabled do
                    local char = Player.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if root then
                        local closest, closestDist = nil, killAuraRange
                        for _, p in pairs(game.Players:GetPlayers()) do
                            if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                                local dist = (root.Position - p.Character.HumanoidRootPart.Position).Magnitude
                                if dist < closestDist then closest, closestDist = p, dist end
                            end
                        end
                        if closest then
                            local origCF = root.CFrame
                            toggleFling(true)
                            for i = 1, 10 do
                                if not killAuraEnabled then break end
                                if closest.Character and closest.Character:FindFirstChild("HumanoidRootPart") then
                                    root.CFrame = closest.Character.HumanoidRootPart.CFrame
                                end
                                task.wait(0.05)
                            end
                            toggleFling(false)
                            pcall(function() root.CFrame = origCF end)
                        end
                    end
                    task.wait(0.5)
                end
            end)
            SendNotification("Kill Aura Enabled! Range: " .. killAuraRange, Theme.Red)
        else
            toggleFling(false)
            SendNotification("Kill Aura Disabled!", Theme.Green)
        end
    end, false, true)
    createSlider(CombatFrame, "📡 Kill Aura Range", "Distance for Kill Aura detection (studs).", 5, 100, 20, function(val) killAuraRange = val end)

    loopKillEnabled = false
    createToggleSwitch(CombatFrame, "🔁 Loop Kill", "Continuously flings the selected target.", function(state)
        loopKillEnabled = state
        if state then
            task.spawn(function()
                while loopKillEnabled do
                    local lkt = PhSkin.Inspect.get("🔁 Loop Kill")
                    if lkt and lkt.Character and lkt.Character:FindFirstChild("HumanoidRootPart") then
                        local char = Player.Character
                        local root = char and char:FindFirstChild("HumanoidRootPart")
                        if root then
                            local origCF = root.CFrame
                            toggleFling(true)
                            for i = 1, 10 do
                                if not loopKillEnabled then break end
                                lkt = PhSkin.Inspect.get("🔁 Loop Kill")
                                if lkt and lkt.Character and lkt.Character:FindFirstChild("HumanoidRootPart") then
                                    root.CFrame = lkt.Character.HumanoidRootPart.CFrame
                                end
                                task.wait(0.05)
                            end
                            toggleFling(false)
                            pcall(function() root.CFrame = origCF end)
                        end
                        task.wait(0.3)
                    else
                        task.wait(0.5)
                    end
                end
            end)
            SendNotification("Loop Kill Started!", Theme.Red)
        else
            toggleFling(false)
            SendNotification("Loop Kill Stopped!", Theme.Green)
        end
    end, false, true)

    autoClickEnabled = false
    createToggleSwitch(CombatFrame, "🖱️ Auto Clicker", "Rapidly activates your equipped tool.", function(state)
        autoClickEnabled = state
        if state then
            task.spawn(function()
                while autoClickEnabled do
                    pcall(function()
                        local char = Player.Character
                        local tool = char and char:FindFirstChildOfClass("Tool")
                        if tool then tool:Activate() end
                    end)
                    task.wait(0.07)
                end
            end)
            SendNotification("Auto Clicker Enabled!", Theme.Red)
        else
            SendNotification("Auto Clicker Disabled!", Theme.Green)
        end
    end, false, true)

    antiRagdollEnabled, antiRagdollConn = false, nil
    createToggleSwitch(UtilityFrame, "🛡️ Anti-Ragdoll", "Prevents your character from ragdolling.", function(state)
        antiRagdollEnabled = state
        if antiRagdollConn then antiRagdollConn:Disconnect(); antiRagdollConn = nil end
        if state then
            local function applyAntiRagdoll(char)
                if not char then return end
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint") then
                        pcall(function() v.Enabled = false end)
                    end
                end
                local hum = char:FindFirstChild("Humanoid")
                if hum then hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
            end
            if Player.Character then applyAntiRagdoll(Player.Character) end
            antiRagdollConn = AddConnection(Player.CharacterAdded:Connect(function(c) task.wait(0.1); applyAntiRagdoll(c) end))
            SendNotification("Anti-Ragdoll Enabled!", Theme.Green)
        else
            SendNotification("Anti-Ragdoll Disabled!", Theme.Red)
        end
    end, false, true)

    do
        local _reachVal = 0
        local _reachGen = _infoGeneration
        task.spawn(function()
            while _reachGen == _infoGeneration do
                if _reachVal > 0 then
                    pcall(function()
                        local char = Player.Character
                        local tool = char and char:FindFirstChildOfClass("Tool")
                        if tool then
                            local handle = tool:FindFirstChild("Handle")
                            if handle then
                                local s = _reachVal / 50 + 1
                                handle.Size = Vector3.new(s, s, s)
                            end
                        end
                    end)
                end
                task.wait(0.2)
            end
        end)
        createSlider(CombatFrame, "📏 Reach Extender", "Extend your tool's activation range.", 0, 500, 0, function(val)
            _reachVal = val
        end)
    end

    hitboxEnabled, hitboxSize, hitboxTransparency, cachedHitboxSize, hitboxRunning = false, 10, 0.5, Vector3.new(10, 10, 10), true
    AddConnection({ Connected = true, Disconnect = function() hitboxRunning = false end })

    local _hbGen = _infoGeneration
    task.spawn(function()
        while hitboxRunning and _hbGen == _infoGeneration do
            if hitboxEnabled then for _, v in pairs(game.Players:GetPlayers()) do if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then local hrp = v.Character.HumanoidRootPart; if hrp.Size ~= cachedHitboxSize then hrp.Size, hrp.Transparency, hrp.CanCollide = cachedHitboxSize, hitboxTransparency, false end end end end
            task.wait(1)
        end
    end)

    createSectionHeader(CombatFrame, "📦  HITBOX & REACH")
    createToggleSwitch(CombatFrame, "🎯 Enable Hitbox Expander", "Enlarges player hitboxes for easier aiming.", function(state) hitboxEnabled = state; if not state then for _, v in pairs(game.Players:GetPlayers()) do if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then local hrp = v.Character.HumanoidRootPart; hrp.Size, hrp.Transparency, hrp.CanCollide = Vector3.new(2, 2, 1), 1, true end end end end)
    createSlider(CombatFrame, "📏 Hitbox Size", "Adjust the radius of the hitbox expansion.", 2, 50, 10, function(val) hitboxSize = val; cachedHitboxSize = Vector3.new(val, val, val) end)
    createSlider(CombatFrame, "👻 Transparency (Div 10)", "Adjust visual transparency of hitboxes.", 0, 10, 5, function(val) hitboxTransparency = val / 10 end)
    local visualizeHitbox = false
    createToggleSwitch(CombatFrame, "📦 Visualize Hitboxes", "Draws a visible selection box around expanded hitboxes.", function(state)
        visualizeHitbox = state
        if not state then
            for _, v in pairs(game.Players:GetPlayers()) do
                if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                    local box = v.Character.HumanoidRootPart:FindFirstChild("Phantom_Hitbox_Vis")
                    if box then box:Destroy() end
                end
            end
        end
        task.spawn(function()
            while visualizeHitbox do
                for _, v in pairs(game.Players:GetPlayers()) do
                    if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                        local hrp = v.Character.HumanoidRootPart
                        local box = hrp:FindFirstChild("Phantom_Hitbox_Vis")
                        if not box then
                            box = Instance.new("SelectionBox")
                            box.Name = "Phantom_Hitbox_Vis"
                            box.Adornee = hrp
                            box.Color3 = Theme.Red
                            box.LineThickness = 0.05
                            box.Transparency = 0.5
                            box.Parent = hrp
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end, false, true)

    local antiStunEnabled = false
    local antiStunConn = nil
    createToggleSwitch(UtilityFrame, "🛡️ Anti-Stun / Anti-Slow", "Prevents the game from freezing or slowing your walkspeed.", function(state)
        antiStunEnabled = state
        if antiStunConn then antiStunConn:Disconnect(); antiStunConn = nil end
        if state then
            antiStunConn = AddConnection(RunService.Heartbeat:Connect(function()
                local hum = Player.Character and Player.Character:FindFirstChild("Humanoid")
                if hum then
                    if hum.WalkSpeed < 16 then hum.WalkSpeed = currentSpeed or 16 end
                    if hum.PlatformStand then hum.PlatformStand = false end
                end
            end))
        end
    end, false, true)

    local desyncEnabled = false
    local desyncConn = nil
    createToggleSwitch(CombatFrame, "🌀 Desync / Anti-Aim", "Glitches your hitbox locally making it hard for others to hit you.", function(state)
        desyncEnabled = state
        if desyncConn then desyncConn:Disconnect(); desyncConn = nil end
        if state then
            desyncConn = AddConnection(RunService.Heartbeat:Connect(function()
                local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    local origVel = root.AssemblyLinearVelocity
                    root.AssemblyLinearVelocity = Vector3.new(math.random(-500,500), math.random(-500,500), math.random(-500,500))
                    RunService.RenderStepped:Wait()
                    root.AssemblyLinearVelocity = origVel
                end
            end))
            SendNotification("Desync Enabled!", Theme.Red)
        else
            SendNotification("Desync Disabled!", Theme.Green)
        end
    end, false, true)

    createSectionHeader(CombatFrame, "🎯  AIMLOCK")
    createToggleSwitch(CombatFrame, "🎯 Aimlock", "Locks your camera onto the selected combat target.", function(state)
        V6S.aimlockEnabled = state
        if V6S.aimlockConn then V6S.aimlockConn:Disconnect(); V6S.aimlockConn = nil end
        if state then
            V6S.aimlockConn = AddConnection(RunService.RenderStepped:Connect(function()
                if not V6S.aimlockEnabled then return end
                local target = PhSkin.Inspect.get("🎯 Aimlock")
                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and target.Character:FindFirstChild("Humanoid") and target.Character.Humanoid.Health > 0 then
                    local cam = workspace.CurrentCamera
                    local targetPos = target.Character.HumanoidRootPart.Position
                    local camPos = cam.CFrame.Position
                    cam.CFrame = CFrame.new(camPos, targetPos)
                end
            end))
            SendNotification("Aimlock ON — tap the 👤 Select chip on this row to choose a target", Theme.Accent)
        else
            SendNotification("Aimlock Disabled!", Theme.Red)
        end
    end, false, true)

    createSectionHeader(CombatFrame, "🔙  STEALTH TP")
    createButton(CombatFrame, "🔙 Teleport Behind Player", "Silently teleport directly behind the selected target.", Theme.Red, function() local combatSelectedPlayer = PhSkin.Inspect.get("🔙 Teleport Behind Player"); if combatSelectedPlayer and combatSelectedPlayer.Character and combatSelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then _G.Phantom_TpBypass=tick()+0.75; local behindCF=combatSelectedPlayer.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,3.5); local myChar=Player.Character; if myChar then pcall(function()myChar:SetPrimaryPartCFrame(behindCF)end); SendNotification("Teleported behind "..combatSelectedPlayer.Name,Theme.Green) end else SendNotification("Select a target first!",Theme.Red) end end)

    createSectionHeader(CombatFrame, "🔒  FREEZE")
    createToggleSwitch(CombatFrame, "🔒 Freeze All Players (Client)", "Freeze all other players' characters locally.", function(state) V6S.freezeAllEnabled=state; for _,p in pairs(game.Players:GetPlayers()) do if p~=Player and p.Character then for _,part in pairs(p.Character:GetDescendants()) do if part:IsA("BasePart") then pcall(function()part.Anchored=state end) end end end end; SendNotification(state and "All Players Frozen (Client)!" or "Players Unfrozen!",state and Theme.Red or Theme.Green) end, false, true)

    flyEnabled, flySpeed, flyBodyGyro, flyBodyVel, MenuFlySwitch = false, Settings.FlightSpeed or 3

    local function stopFly()
        if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
        if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
        if Player.Character then
            local root = Player.Character:FindFirstChild("HumanoidRootPart"); if root then if root:FindFirstChild("Phantom_BodyGyro") then root.Phantom_BodyGyro:Destroy() end; if root:FindFirstChild("Phantom_BodyVel") then root.Phantom_BodyVel:Destroy() end end
            local hum = Player.Character:FindFirstChild("Humanoid"); if hum then hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
        end
    end

    local function startFly()
        stopFly()
        local char = Player.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChild("Humanoid")
        if not root or not hum then return end
        hum.PlatformStand = true
        flyBodyGyro = Instance.new("BodyGyro"); flyBodyGyro.Name, flyBodyGyro.P, flyBodyGyro.maxTorque, flyBodyGyro.CFrame, flyBodyGyro.Parent = "Phantom_BodyGyro", 9e4, Vector3.new(9e9, 9e9, 9e9), root.CFrame, root
        flyBodyVel = Instance.new("BodyVelocity"); flyBodyVel.Name, flyBodyVel.Velocity, flyBodyVel.MaxForce, flyBodyVel.Parent = "Phantom_BodyVel", Vector3.new(0, 0, 0), Vector3.new(9e9, 9e9, 9e9), root
        task.spawn(function()
            while flyEnabled and char and hum.Parent and hum.Health > 0 do
                local cam = workspace.CurrentCamera; local moveDir = hum.MoveDirection; flyBodyGyro.CFrame = cam.CFrame
                if moveDir.Magnitude > 0 then local camCFrame = cam.CFrame; local moveRel = camCFrame:VectorToObjectSpace(moveDir); local newVel = (camCFrame.LookVector * -moveRel.Z) + (camCFrame.RightVector * moveRel.X); if newVel.Magnitude > 0 then newVel = newVel.Unit end; flyBodyVel.Velocity = newVel * flySpeed * 50 else flyBodyVel.Velocity = Vector3.new(0, 0, 0) end
                task.wait()
            end; stopFly()
        end)
    end

    local function toggleFlyFunc(state) flyEnabled = state; local targetColor = state and Theme.Green or Theme.Accent; QuickFlyBtn.TextColor3, QuickFlyStroke.Color = targetColor, targetColor; if MenuFlySwitch then MenuFlySwitch:SetState(state) end; if state then startFly() else stopFly() end end
    PhSkin.Tap(QuickFlyBtn, function() toggleFlyFunc(not flyEnabled) end)
    local function onCharacterAdded(char) local humanoid = char:WaitForChild("Humanoid"); AddConnection(humanoid.Died:Connect(function() if flyEnabled then toggleFlyFunc(false) end end)) end
    if Player.Character then onCharacterAdded(Player.Character) end; AddConnection(Player.CharacterAdded:Connect(onCharacterAdded))

    createSectionHeader(MovementFrame, "✈️  FLIGHT")
    MenuFlySwitch = createToggleSwitch(MovementFrame, "🛸 Enable Fly", "Toggle flight mode to move freely in the air.", function(state) if state ~= flyEnabled then toggleFlyFunc(state) end end, true, false)
    createSlider(MovementFrame, "⚡ Flight Speed", "Control how fast you fly.", 1, 50, 3, function(val) flySpeed, Settings.FlightSpeed = val, val end)
    createToggleSwitch(MovementFrame, "🔲 Show Quick Fly Button", "Toggle the visibility of the HUD fly button.", function(state) QuickFlyBtn.Visible = state end)

    vflyEnabled, vflySpeed, vflyBodyGyro, vflyBodyVel, MenuVFlySwitch, vflyInputBegan, vflyInputEnded = false, Settings.VFlightSpeed or 3

    local function stopVFly()
        if vflyBodyGyro then vflyBodyGyro:Destroy(); vflyBodyGyro = nil end
        if vflyBodyVel then vflyBodyVel:Destroy(); vflyBodyVel = nil end
        if vflyInputBegan then vflyInputBegan:Disconnect(); vflyInputBegan = nil end
        if vflyInputEnded then vflyInputEnded:Disconnect(); vflyInputEnded = nil end
        if Player.Character and Player.Character:FindFirstChild("Humanoid") then local hum = Player.Character.Humanoid; if hum.SeatPart then local vehicle = hum.SeatPart:FindFirstAncestorWhichIsA("Model"); local target = vehicle and vehicle.PrimaryPart or hum.SeatPart; if target:FindFirstChild("Phantom_VBodyGyro") then target.Phantom_VBodyGyro:Destroy() end; if target:FindFirstChild("Phantom_VBodyVel") then target.Phantom_VBodyVel:Destroy() end end end
    end

    local function startVFly()
        stopVFly(); local char = Player.Character; local hum = char and char:FindFirstChild("Humanoid")
        if not hum or not hum.SeatPart then SendNotification("🚫 You must sit in a vehicle to use VFly!", Theme.Red); vflyEnabled = false; if MenuVFlySwitch then MenuVFlySwitch:SetState(false) end; QuickVFlyBtn.TextColor3, QuickVFlyStroke.Color = Theme.Accent, Theme.Accent; return end
        local targetPart = hum.SeatPart:FindFirstAncestorWhichIsA("Model") and hum.SeatPart:FindFirstAncestorWhichIsA("Model").PrimaryPart or hum.SeatPart
        vflyBodyGyro = Instance.new("BodyGyro"); vflyBodyGyro.Name, vflyBodyGyro.P, vflyBodyGyro.maxTorque, vflyBodyGyro.CFrame, vflyBodyGyro.Parent = "Phantom_VBodyGyro", 9e4, Vector3.new(9e9, 9e9, 9e9), targetPart.CFrame, targetPart
        vflyBodyVel = Instance.new("BodyVelocity"); vflyBodyVel.Name, vflyBodyVel.Velocity, vflyBodyVel.MaxForce, vflyBodyVel.Parent = "Phantom_VBodyVel", Vector3.new(0, 0, 0), Vector3.new(9e9, 9e9, 9e9), targetPart
        task.spawn(function()
            while vflyEnabled and char and hum.Parent and hum.Health > 0 do
                if not hum.SeatPart then SendNotification("Exited vehicle. VFly automatically disabled.", Theme.Yellow); vflyEnabled = false; if MenuVFlySwitch then MenuVFlySwitch:SetState(false) end; QuickVFlyBtn.TextColor3, QuickVFlyStroke.Color = Theme.Accent, Theme.Accent; stopVFly(); break end
                local cam = workspace.CurrentCamera; vflyBodyGyro.CFrame = cam.CFrame; local moveDir = hum.MoveDirection
                if moveDir.Magnitude > 0 then local camCFrame = cam.CFrame; local moveRel = camCFrame:VectorToObjectSpace(moveDir); local newVel = (camCFrame.LookVector * -moveRel.Z) + (camCFrame.RightVector * moveRel.X); if newVel.Magnitude > 0 then newVel = newVel.Unit end; vflyBodyVel.Velocity = newVel * (vflySpeed * 50) else vflyBodyVel.Velocity = Vector3.new(0, 0, 0) end
                task.wait()
            end; stopVFly()
        end)
    end

    local function toggleVFlyFunc(state) vflyEnabled = state; local targetColor = state and Theme.Green or Theme.Accent; QuickVFlyBtn.TextColor3, QuickVFlyStroke.Color = targetColor, targetColor; if MenuVFlySwitch then MenuVFlySwitch:SetState(state) end; if state then startVFly() else stopVFly() end end
    PhSkin.Tap(QuickVFlyBtn, function() toggleVFlyFunc(not vflyEnabled) end)
    MenuVFlySwitch = createToggleSwitch(MovementFrame, "🚁 Enable Vehicle Fly", "Toggle flight mode while seated in a vehicle.", function(state) if state ~= vflyEnabled then toggleVFlyFunc(state) end end, true, false)
    createSlider(MovementFrame, "🏎️ VFly Speed", "Control how fast your vehicle flies.", 1, 50, 3, function(val) vflySpeed, Settings.VFlightSpeed = val, val end)
    createToggleSwitch(MovementFrame, "🔲 Show Quick VFly Button", "Toggle the visibility of the HUD VFly button.", function(state) QuickVFlyBtn.Visible = state end)

    dashPower = Settings.DashPower or 100

    local function performDash()
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local camDir = workspace.CurrentCamera.CFrame.LookVector
            pcall(function() root.AssemblyLinearVelocity = camDir * dashPower end)
        end
    end

    PhSkin.Tap(QuickDashBtn, performDash)

    AddConnection(UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == Enum.KeyCode.Q then
            performDash()
        end
    end))

    createSlider(MovementFrame, "⚡ Dash Power", "How far you get launched when dashing.", 50, 500, dashPower, function(val)
        dashPower = val
        Settings.DashPower = val
        saveSettings()
    end)

    createToggleSwitch(MovementFrame, "🔲 Show Quick Dash Button", "Toggle the visibility of the HUD dash button.", function(state)
        QuickDashBtn.Visible = state
    end)

    createButton(MovementFrame, "💨 Dash Forward (Press Q)", "Instantly launches your character forward.", Theme.Accent, function()
        performDash()
    end)

    speedEnabled, jumpEnabled, currentSpeed, currentJump = false, false, Settings["💨 Speed Value"] or 16, Settings["⏫ Jump Value"] or 20
    local function UpdateMovement() if Player.Character and Player.Character:FindFirstChild("Humanoid") then local hum = Player.Character.Humanoid; if speedEnabled then hum.WalkSpeed = currentSpeed else hum.WalkSpeed = _G.DefaultWalkSpeed or 16 end; if jumpEnabled then hum.UseJumpPower, hum.JumpPower = true, currentJump * 5 else hum.JumpPower = _G.DefaultJumpPower or 50 end end end
    createSectionHeader(MovementFrame, "🏃  GROUND MOVEMENT")
    createToggleSwitch(MovementFrame, "💨 Speed Boost", "Enable faster walking speed.", function(state) speedEnabled = state; UpdateMovement() end)
    createSlider(MovementFrame, "💨 Speed Value", "Adjust your walking speed multiplier.", 16, 250, 16, function(val) currentSpeed = val; UpdateMovement() end)

    do
        local _swimSpeed = 16
        local _swimRunning = true
        AddConnection({Connected=true, Disconnect=function() _swimRunning=false end})
        task.spawn(function()
            while _swimRunning do
                pcall(function()
                    local char = Player.Character
                    local hum = char and char:FindFirstChild("Humanoid")
                    if hum and hum:GetState() == Enum.HumanoidStateType.Swimming then
                        hum.WalkSpeed = _swimSpeed
                    end
                end)
                task.wait(0.1)
            end
        end)
        createSlider(MovementFrame, "🏊 Swim Speed", "Adjust movement speed while swimming.", 1, 100, 16, function(val)
            _swimSpeed = val
        end)
    end

    createToggleSwitch(MovementFrame, "🦗 Jump Boost", "Enable higher jumping power.", function(state) jumpEnabled = state; UpdateMovement() end)
    createSlider(MovementFrame, "⏫ Jump Value", "Adjust your jump height multiplier.", 16, 250, 20, function(val) currentJump = val; UpdateMovement() end)
    AddConnection(Player.CharacterAdded:Connect(function() task.wait(0.5); UpdateMovement() end))

    gravityEnabled, currentGravity = false, math.floor(_G.OriginalGravity or 196.2)
    createSectionHeader(MovementFrame, "🌍  GRAVITY & PHYSICS")
    createToggleSwitch(MovementFrame, "🌌 Custom Gravity", "Enable to override the game's default gravity.", function(state) gravityEnabled = state; workspace.Gravity = state and currentGravity or (_G.OriginalGravity or 196.2) end)
    createSlider(MovementFrame, "📉 Gravity Value", "Adjust the world gravity.", 0, 500, math.floor(_G.OriginalGravity or 196.2), function(val) currentGravity = val; if gravityEnabled then workspace.Gravity = val end end)

    noclipEnabled, MenuNoclipSwitch, NoclipConnection = false, nil, nil
    local function NoclipLoop() if Player.Character then for _, child in pairs(Player.Character:GetDescendants()) do if child:IsA("BasePart") and child.CanCollide == true then child.CanCollide = false end end end end
    local function toggleNoclipFunc(state) noclipEnabled = state; local targetColor = state and Theme.Green or Theme.Accent; QuickNoclipBtn.TextColor3, QuickNoclipStroke.Color = targetColor, targetColor; if MenuNoclipSwitch then MenuNoclipSwitch:SetState(state) end; if state then NoclipConnection = AddConnection(RunService.Stepped:Connect(NoclipLoop)) else if NoclipConnection then NoclipConnection:Disconnect(); NoclipConnection = nil end; if Player.Character then local hum = Player.Character:FindFirstChild("Humanoid"); if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end end end end
    PhSkin.Tap(QuickNoclipBtn, function() toggleNoclipFunc(not noclipEnabled) end)
    createSectionHeader(MovementFrame, "🔮  ADVANCED MOVEMENT")

    do
        local ladderSpeed = 50
        local fastLadderConn = nil
        createToggleSwitch(MovementFrame, "🧗 Fast Ladder", "Climb ladders extremely fast.", function(state)
            if fastLadderConn then fastLadderConn:Disconnect(); fastLadderConn = nil end
            if state then
                fastLadderConn = AddConnection(RunService.Heartbeat:Connect(function(dt)
                    local char = Player.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if not hum or not root or hum:GetState() ~= Enum.HumanoidStateType.Climbing then return end
                    dt = math.min(dt, 0.05)

                    local nativeY = root.AssemblyLinearVelocity.Y
                    local dirSign = 0
                    if math.abs(nativeY) > 1.5 then
                        dirSign = nativeY > 0 and 1 or -1
                    else
                        local move = hum.MoveDirection
                        if move.Magnitude > 0.1 then
                            local look = root.CFrame.LookVector
                            local toward = move:Dot(Vector3.new(look.X, 0, look.Z))
                            if toward > 0.2 then dirSign = 1 elseif toward < -0.2 then dirSign = -1 end
                        end
                    end
                    if dirSign == 0 then return end

                    local extra = math.max(0, ladderSpeed - math.abs(nativeY))
                    if extra <= 0 then return end
                    root.CFrame = root.CFrame + Vector3.new(0, dirSign * extra * dt, 0)
                end))
            end
        end, false, true)
        createSlider(MovementFrame, "⚡ Ladder Speed", "Adjust climbing speed.", 20, 200, 50, function(val) ladderSpeed = val end)
    end

    do
        local VS_HARD_CAP = 450
        local vSpeedMultiplier = 2
        local vSpeedConn = nil
        local vsSeat, vsRoots, vsNextRefresh = nil, {}, 0

        local function vsRefresh(seat)
            local mainRoot = seat.AssemblyRootPart or seat
            local roots, seen = { mainRoot }, { [mainRoot] = true }
            local ok, parts = pcall(seat.GetConnectedParts, seat, true)
            if ok and type(parts) == "table" then
                for _, p in ipairs(parts) do
                    if #roots >= 60 then break end
                    if not p.Anchored then
                        local r = p.AssemblyRootPart or p
                        if not seen[r] and not r.Anchored then
                            seen[r] = true
                            roots[#roots + 1] = r
                        end
                    end
                end
            end
            vsRoots = roots
        end

        createToggleSwitch(MovementFrame, "🏎️ Vehicle Speed Modifier", "Boost the speed of the vehicle you are driving.", function(state)
            if vSpeedConn then vSpeedConn:Disconnect(); vSpeedConn = nil end
            vsSeat, vsRoots, vsNextRefresh = nil, {}, 0
            if not state then return end
            vSpeedConn = AddConnection(RunService.Heartbeat:Connect(function(dt)
                local char = Player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local seat = hum and hum.SeatPart
                if not seat or not (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then vsSeat = nil; return end

                local now = os.clock()
                if seat ~= vsSeat or now >= vsNextRefresh then
                    vsSeat, vsNextRefresh = seat, now + 1
                    vsRefresh(seat)
                end
                local mainRoot = vsRoots[1]
                if not mainRoot or not mainRoot.Parent or mainRoot.Anchored then return end

                dt = math.min(dt, 0.1)
                local vel = mainRoot.AssemblyLinearVelocity
                local speed = vel.Magnitude

                local function applyFactor(f)
                    for i = #vsRoots, 1, -1 do
                        local r = vsRoots[i]
                        if r.Parent and not r.Anchored then
                            r.AssemblyLinearVelocity = r.AssemblyLinearVelocity * f
                        else
                            table.remove(vsRoots, i)
                        end
                    end
                end

                if speed > VS_HARD_CAP * 1.1 then applyFactor(VS_HARD_CAP / speed); return end

                local throttle = 0
                if seat:IsA("VehicleSeat") then
                    throttle = seat.ThrottleFloat
                elseif not UserInputService:GetFocusedTextBox() then
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then throttle = throttle + 1 end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then throttle = throttle - 1 end
                end
                if math.abs(throttle) < 0.05 then return end
                if speed < 1 then return end

                local baseTop = math.max(seat:IsA("VehicleSeat") and seat.MaxSpeed or 40, 20)
                local topSpeed = math.min(baseTop * vSpeedMultiplier, VS_HARD_CAP)

                local along = vel:Dot(seat.CFrame.LookVector) / speed
                local pushing = throttle * along
                local newSpeed
                if pushing > 0.35 then

                    if speed >= topSpeed then return end
                    newSpeed = math.min(topSpeed, speed + topSpeed * 0.5 * math.abs(throttle) * dt)
                elseif pushing < -0.35 then

                    newSpeed = math.max(0, speed - topSpeed * 1.2 * dt)
                else
                    return
                end
                applyFactor(newSpeed / speed)
            end))
        end, false, true)
        createSlider(MovementFrame, "🏎️ Vehicle Speed Multiplier", "Adjust how much faster the car goes.", 1, 10, 2, function(val) vSpeedMultiplier = val end)
    end

    instantInteractEnabled = false
    local _iiOrigDurations = {}
    local _iiDescConn = nil
    local function applyInstantInteract()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                pcall(function()
                    if _iiOrigDurations[v] == nil then
                        _iiOrigDurations[v] = v.HoldDuration
                    end
                    v.HoldDuration = 0
                end)
            end
        end
    end
    local function restoreInstantInteract()
        for v, dur in pairs(_iiOrigDurations) do
            pcall(function()
                if v and v.Parent then
                    v.HoldDuration = dur
                end
            end)
        end
        table.clear(_iiOrigDurations)
    end
    local function _startIIDescListener()
        if _iiDescConn then _iiDescConn:Disconnect() end
        _iiDescConn = AddConnection(workspace.DescendantAdded:Connect(function(v)
            if instantInteractEnabled and v:IsA("ProximityPrompt") then
                pcall(function()
                    if _iiOrigDurations[v] == nil then
                        _iiOrigDurations[v] = v.HoldDuration
                    end
                    v.HoldDuration = 0
                end)
            end
        end))
    end
    createToggleSwitch(UtilityFrame, "🖐️ Instant Interact", "Removes hold delay from all ProximityPrompts — interact with anything instantly.", function(state)
        instantInteractEnabled = state
        if state then
            applyInstantInteract()
            _startIIDescListener()
            SendNotification("Instant Interact Enabled!", Theme.Green)
        else
            if _iiDescConn then _iiDescConn:Disconnect(); _iiDescConn = nil end
            restoreInstantInteract()
            SendNotification("Instant Interact Disabled!", Theme.Red)
        end
    end, true, false)
    if Settings["🖐️ Instant Interact"] then
        instantInteractEnabled = true; applyInstantInteract(); _startIIDescListener()
    end

    MenuNoclipSwitch = createToggleSwitch(MovementFrame, "👻 Noclip (Ghost Mode)", "Walk through walls and obstacles.", function(state) if state ~= noclipEnabled then toggleNoclipFunc(state) end end, true, false)
    createToggleSwitch(MovementFrame, "🔲 Show Quick Noclip", "Toggle HUD noclip button visibility.", function(state) QuickNoclipBtn.Visible = state end)
    createToggleSwitch(MovementFrame, "🔲 Show Quick Sit Button", "Toggle HUD sit button visibility.", function(state) QuickSitBtn.Visible = state end)
    createToggleSwitch(MovementFrame, "♾️ Infinite Jump", "Jump indefinitely in mid-air.", function(state) _G.InfJump = state end)
    freezeEnabled, MenuFreezeSwitch = false, nil
    local function toggleFreezeFunc(state)
        freezeEnabled = state
        local targetColor = state and Theme.Green or Theme.Accent
        QuickFreezeBtn.TextColor3, QuickFreezeStroke.Color = targetColor, targetColor
        if MenuFreezeSwitch then MenuFreezeSwitch:SetState(state) end

        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            root.Anchored = state
        end
    end

    PhSkin.Tap(QuickFreezeBtn, function() toggleFreezeFunc(not freezeEnabled) end)

    MenuFreezeSwitch = createToggleSwitch(MovementFrame, "🧊 Freeze Position", "Locks your character in place safely.", function(state)
        if state ~= freezeEnabled then toggleFreezeFunc(state) end
    end, true, false)

    createToggleSwitch(MovementFrame, "🔲 Show Quick Freeze Button", "Toggle HUD freeze button visibility.", function(state)
        QuickFreezeBtn.Visible = state
    end)
    local function onFreezeCharacterAdded(char)
        local humanoid = char:WaitForChild("Humanoid")
        AddConnection(humanoid.Died:Connect(function()
            if freezeEnabled then
                toggleFreezeFunc(false)
            end
        end))
    end

    if Player.Character then onFreezeCharacterAdded(Player.Character) end
    AddConnection(Player.CharacterAdded:Connect(onFreezeCharacterAdded))

    do
        local _ragdollOn = false
        local _ragdollConn = nil
        local function _applyRagdoll(char)
            if not char then return end
            local hum = char:FindFirstChild("Humanoid")
            if hum then hum.PlatformStand = _ragdollOn end
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint") then
                    pcall(function() v.Enabled = _ragdollOn end)
                end
            end
        end
        createToggleSwitch(MovementFrame, "🪆 Ragdoll Mode", "Toggle ragdoll physics. Persists on respawn.", function(state)
            _ragdollOn = state
            if _ragdollConn then _ragdollConn:Disconnect(); _ragdollConn = nil end
            _applyRagdoll(Player.Character)
            if state then
                _ragdollConn = AddConnection(Player.CharacterAdded:Connect(function(c) task.wait(0.3); _applyRagdoll(c) end))
                SendNotification("Ragdoll Mode Enabled!", Theme.Red)
            else
                SendNotification("Ragdoll Mode Disabled!", Theme.Green)
            end
        end, false, true)
    end

    createSectionHeader(MovementFrame, "🛠️  TOOLS")
local skywalkEnabled, skywalkPart = false, nil
    createToggleSwitch(MovementFrame, "☁️ Walk on Air (Skywalk)", "Creates an invisible platform under your feet.", function(state)
        skywalkEnabled = state
        if state then
            skywalkPart = Instance.new("Part")
            skywalkPart.Size = Vector3.new(10, 1, 10)
            skywalkPart.Transparency = 0.5
            skywalkPart.Material = Enum.Material.Glass
            skywalkPart.Color = Theme.Accent
            skywalkPart.Anchored = true
            skywalkPart.CanQuery = false
            skywalkPart.CastShadow = false
            skywalkPart.Parent = workspace
            task.spawn(function()
                while skywalkEnabled and skywalkPart do
                    local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        skywalkPart.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 3.5, 0))
                    end
                    task.wait()
                end
            end)
        else
            if skywalkPart then skywalkPart:Destroy(); skywalkPart = nil end
        end
    end, false, true)

    createSectionHeader(UtilityFrame, "🛡️  MOVEMENT PROTECTION")
    local antiVoidConn = nil
    local _avLastSave  = 0
    local _avVoidY     = -500

    pcall(function() _avVoidY = workspace.FallenPartsDestroyHeight end)

    local function _avRefreshVoidY()
        pcall(function() _avVoidY = workspace.FallenPartsDestroyHeight end)
    end

    local function _avFindSafeCFrame(hrp, char)
        local rcParams = RaycastParams.new()
        rcParams.FilterDescendantsInstances = {char}
        rcParams.FilterType = Enum.RaycastFilterType.Exclude

        local hit = workspace:Raycast(
            Vector3.new(hrp.Position.X, 2000, hrp.Position.Z),
            Vector3.new(0, -2500, 0),
            rcParams
        )
        if hit and hit.Position.Y > _avVoidY + 20 then
            return CFrame.new(hit.Position + Vector3.new(0, 5, 0))
        end

        local bestSpawn, bestDist = nil, math.huge
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("SpawnLocation") then
                local d = (v.Position - hrp.Position).Magnitude
                if d < bestDist then bestSpawn, bestDist = v, d end
            end
        end
        if bestSpawn then
            return CFrame.new(bestSpawn.Position + Vector3.new(0, 5, 0))
        end

        return CFrame.new(hrp.Position.X, 50, hrp.Position.Z)
    end

    createToggleSwitch(UtilityFrame, "🛡️ Anti-Void", "Reads the workspace void boundary automatically and saves you before you reach it.", function(state)
        if antiVoidConn then antiVoidConn:Disconnect(); antiVoidConn = nil end
        if state then
            _avRefreshVoidY()
            local triggerY = _avVoidY + 100
            antiVoidConn = AddConnection(RunService.Heartbeat:Connect(function()
                local char = Player.Character
                local hrp  = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                if hrp.Position.Y >= triggerY then return end
                local now = tick()
                if now - _avLastSave < 2 then return end
                _avLastSave = now
                local safeCF = _avFindSafeCFrame(hrp, char)
                pcall(function() hrp.CFrame = safeCF end)
                pcall(function() hrp.AssemblyLinearVelocity  = Vector3.new(0,0,0) end)
                pcall(function() hrp.AssemblyAngularVelocity = Vector3.new(0,0,0) end)
                SendNotification("Anti-Void: Saved from the void!", Theme.Green)
            end))
        end
    end, false, false)

    local noSitEnabled, noSitConn = false, nil
    createToggleSwitch(UtilityFrame, "🪑 No Sit", "Prevents your character from being forced into seats.", function(state)
        noSitEnabled = state
        if noSitConn then noSitConn:Disconnect(); noSitConn = nil end
        if state then
            noSitConn = AddConnection(RunService.Heartbeat:Connect(function()
                local hum = Player.Character and Player.Character:FindFirstChild("Humanoid")
                if hum and hum.Sit then hum.Sit = false; hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end))
        end
    end, false, true)

    createSectionHeader(UtilityFrame, "🔧  TOOLS")
    createButton(UtilityFrame, "🔨 Get Btools (Local)", "Gives you classic building tools (Clone, Delete, Move).", Theme.Accent, function()
        local bp = Player:FindFirstChildOfClass("Backpack")
        if bp then
            for i = 1, 4 do
                local t = Instance.new("HopperBin")
                t.BinType = i
                t.Parent = bp
            end
            SendNotification("Btools added to inventory!", Theme.Green)
        end
    end)

    createButton(UtilityFrame, "🗑️ Click Delete Tool", "Gives a tool to instantly delete clicked parts locally.", Theme.Red, function()
        local bp = Player:FindFirstChildOfClass("Backpack")
        if bp then
            local delTool = Instance.new("Tool")
            delTool.Name = "Delete Tool"
            delTool.RequiresHandle = false
            delTool.Parent = bp
            delTool.Activated:Connect(function()
                local mouse = Player:GetMouse()
                if mouse.Target then mouse.Target:Destroy() end
            end)
            SendNotification("Delete Tool added to inventory!", Theme.Green)
        end
    end)

    createButton(UtilityFrame, "🪄 TP Tool", "Equips a tool to teleport where you click.", Color3.fromRGB(150, 50, 255), function()
        local toolName, backpack, char = "Teleport Tool", Player:FindFirstChildOfClass("Backpack"), Player.Character
        if (backpack and backpack:FindFirstChild(toolName)) or (char and char:FindFirstChild(toolName)) then SendNotification("You already have the TP Tool!", Theme.Red) return end
        local tool = Instance.new("Tool"); tool.Name, tool.RequiresHandle, tool.Parent = toolName, false, backpack
        tool.Activated:Connect(function() local r, m = char and char:FindFirstChild("HumanoidRootPart"), Player:GetMouse(); if r and m and m.Hit then _G.Phantom_TpBypass=tick()+0.75; r.CFrame = CFrame.new(m.Hit.X, m.Hit.Y + 3, m.Hit.Z, select(4, r.CFrame:components())); local V3 = Vector3.new(0, 0, 0); pcall(function() for _, v in ipairs(char:GetDescendants()) do if v:IsA("BasePart") then v.AssemblyLinearVelocity, v.AssemblyAngularVelocity = V3, V3 end end end) end end)
        SendNotification("TP Tool Added!", Theme.Green)
    end)

    AddConnection(UserInputService.JumpRequest:Connect(function() if _G.InfJump and Player.Character then local _hum = Player.Character:FindFirstChildOfClass('Humanoid'); if _hum then _hum:ChangeState(Enum.HumanoidStateType.Jumping) end end end))

    createButton(MovementFrame, "🌕 Moon Gravity", "Sets gravity to moon-like low value instantly.", Color3.fromRGB(150, 50, 255), function()
        workspace.Gravity = 30
        SendNotification("Moon Gravity Applied! (30)", Theme.Green)
    end)
    createButton(MovementFrame, "🌍 Reset Gravity", "Restores gravity to default (196.2).", Theme.Yellow, function()
        workspace.Gravity = _G.OriginalGravity or 196.2
        SendNotification("Gravity Restored!", Theme.Green)
    end)

    selectedPos = nil
    createSectionHeader(PositionsFrame, "📍  SAVE POSITIONS")
    local posNameBox = createTextBox(PositionsFrame, "Position Name...", "Enter a name for the current location.", function() end)
    local posDropdownFrame = Instance.new("ScrollingFrame")
    local posLabel = Instance.new("TextLabel")

    local function getGamePositions()
        local gid = tostring(game.PlaceId)
        if not PositionsData[gid] then PositionsData[gid] = {} end
        return PositionsData[gid]
    end

    local function doRefreshPositionList()
        posDropdownFrame:ClearAllChildren()
        createLayout(posDropdownFrame)
        for _, pos in ipairs(getGamePositions()) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 25)
            btn.Text = pos.Name
            btn.BackgroundColor3 = Theme.ItemHover
            btn.TextColor3 = Theme.TextPrimary
            btn.Parent = posDropdownFrame
            PhSkin.Tap(btn, function()
                selectedPos = pos
                posLabel.Text = "Selected: " .. pos.Name
                posDropdownFrame.Visible = false
            end)
        end
    end

    refreshPositionList = doRefreshPositionList

    PhSkin.Positions = {
        names = function(q)
            q = string.lower(tostring(q or ""))
            local out = {}
            for _, pos in ipairs(getGamePositions()) do
                local nm = tostring(pos.Name)
                if q == "" or string.find(string.lower(nm), q, 1, true) then out[#out + 1] = nm end
            end
            return out
        end,
        select = function(q)
            q = string.lower(tostring(q or ""))
            local list = getGamePositions()
            if #list == 0 then return nil, "No saved positions in this game.  Save one:  savepos home" end
            local exact, prefix, partial
            for _, pos in ipairs(list) do
                local nm = string.lower(tostring(pos.Name))
                if nm == q then exact = pos; break end
                if not prefix and string.sub(nm, 1, #q) == q then prefix = pos end
                if not partial and string.find(nm, q, 1, true) then partial = pos end
            end
            local hit = exact or prefix or partial
            if not hit then
                local names = {}
                for i, pos in ipairs(list) do if i <= 8 then names[#names + 1] = tostring(pos.Name) end end
                return nil, "No saved position called '" .. q .. "'.  You have:  " .. table.concat(names, ", ")
            end
            selectedPos = hit
            posLabel.Text = "Selected: " .. tostring(hit.Name)
            return hit
        end,
    }

    createButton(PositionsFrame, "💾 Save Current Position", "Save your current coordinates to the list.", Theme.Green, function()
        if posNameBox.Text ~= "" then
            local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local positions = getGamePositions()
                local wanted, updated = string.gsub(posNameBox.Text, "^%s*(.-)%s*$", "%1"), false
                for _, pos in ipairs(positions) do
                    if string.lower(tostring(pos.Name)) == string.lower(wanted) then
                        pos.X, pos.Y, pos.Z = root.Position.X, root.Position.Y, root.Position.Z
                        updated = true
                        break
                    end
                end
                if not updated then
                    table.insert(positions, { Name = wanted, X = root.Position.X, Y = root.Position.Y, Z = root.Position.Z })
                end
                PositionsData[tostring(game.PlaceId)] = positions
                savePositions()
                posNameBox.Text = ""
                doRefreshPositionList()
                SendNotification(updated and ("Position Updated: " .. wanted) or ("Position Saved: " .. wanted), Theme.Green)
            end
        else SendNotification("Enter a name first!", Theme.Red) end
    end)

    local posDropdownBtn = createButton(PositionsFrame, "👇 Select Position", "Open the list of saved positions.", Theme.Accent, function()
        doRefreshPositionList()
        posDropdownFrame.Visible = not posDropdownFrame.Visible
    end)
    posDropdownFrame.Size = UDim2.new(0.96, 0, 0, 150)
    posDropdownFrame.Visible = false
    posDropdownFrame.Parent = PositionsFrame
    createLayout(posDropdownFrame)
    posLabel.Text = "Selected: None"
    posLabel.Size = UDim2.new(0.96, 0, 0, 30)
    posLabel.BackgroundColor3 = Theme.ContentBg
    posLabel.TextColor3 = Theme.Accent
    posLabel.Parent = PositionsFrame
    Instance.new("UICorner", posLabel).CornerRadius = UDim.new(0, 6)
    AddStroke(posLabel, Theme.Outline, 1)

    createSectionHeader(PositionsFrame, "🚀  NAVIGATE")
    createButton(PositionsFrame, "🌀 Teleport to Position", "Instantly teleport to the selected location.", Theme.Accent, function() if selectedPos and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then _G.Phantom_TpBypass=tick()+0.75; Player.Character:SetPrimaryPartCFrame(CFrame.new(selectedPos.X, selectedPos.Y, selectedPos.Z)) else SendNotification("Select a position first!", Theme.Red) end end)
    createButton(PositionsFrame, "🦅 Tween to Position", "Fly smoothly to the selected location.", Theme.Yellow, function() if selectedPos and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then local root = Player.Character.HumanoidRootPart; local tween = TweenService:Create(root, TweenInfo.new((root.Position - CFrame.new(selectedPos.X, selectedPos.Y, selectedPos.Z).Position).Magnitude / ((Settings.FlightSpeed or 3) * 50), Enum.EasingStyle.Linear), {CFrame = CFrame.new(selectedPos.X, selectedPos.Y, selectedPos.Z)}); local oldGrav = workspace.Gravity; workspace.Gravity = 0; tween:Play(); tween.Completed:Connect(function() workspace.Gravity = oldGrav end)
                local _gravCharConn; _gravCharConn = Player.CharacterAdded:Connect(function() workspace.Gravity = oldGrav; _gravCharConn:Disconnect() end) else SendNotification("Select a position first!", Theme.Red) end end)
    createButton(PositionsFrame, "🚶 Walk to Position", "Pathfind/Walk to the selected location.", Color3.fromRGB(150, 50, 255), function() if selectedPos and Player.Character and Player.Character:FindFirstChild("Humanoid") then Player.Character.Humanoid:MoveTo(Vector3.new(selectedPos.X, selectedPos.Y, selectedPos.Z)) else SendNotification("Select a position first!", Theme.Red) end end)
    createButton(PositionsFrame, "🗑️ Delete Position", "Remove the selected position from the list.", Theme.Red, function()
        if selectedPos then
            local positions = getGamePositions()
            for i, pos in ipairs(positions) do
                if pos == selectedPos then table.remove(positions, i) break end
            end
            PositionsData[tostring(game.PlaceId)] = positions
            savePositions()
            selectedPos = nil
            posLabel.Text = "Selected: None"
            doRefreshPositionList()
            SendNotification("Position Deleted!", Theme.Red)
        else
            SendNotification("Select a position first!", Theme.Red)
        end
    end)

    local ESPSettings = { Enabled = false, Boxes = false, ShowName = false, ShowDistance = false, ShowHealth = false, HealthBar = false, ShowTool = false, EnableHighlight = false, SeeThrough = false, Skeleton = false, TeamCheck = false, Color = Color3.fromRGB(V6S.espColorR,V6S.espColorG,V6S.espColorB) }
    local R15Bones = {{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"}, {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"}, {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"}, {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}, {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"}}
    local R6Bones = {{"Head", "Torso"}, {"Torso", "Right Arm"}, {"Torso", "Left Arm"}, {"Torso", "Right Leg"}, {"Torso", "Left Leg"}}

    local function updateAdvancedESP()
        if not ESPSettings.Enabled then return end
        for _, player in pairs(game.Players:GetPlayers()) do
            if player ~= Player then
                local folderName = player.Name .. "_AdvESP"; local folder = ScreenGui:FindFirstChild(folderName)
                if not ESPSettings.Enabled or (ESPSettings.TeamCheck and player.Team == Player.Team and player.Team ~= nil) then if folder then folder:Destroy() end else
                if not folder then folder = Instance.new("Folder"); folder.Name, folder.Parent = folderName, ScreenGui end
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                    local root, hum = char.HumanoidRootPart, char.Humanoid
                    local hl = folder:FindFirstChild("Highlight")
                    if ESPSettings.EnableHighlight or ESPSettings.SeeThrough then
                        if not hl then hl = Instance.new("Highlight"); hl.Name, hl.Adornee, hl.Parent = "Highlight", char, folder end
                        hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.DepthMode = ESPSettings.Color, Color3.new(1,1,1), ESPSettings.EnableHighlight and 0.5 or 0.8, ESPSettings.SeeThrough and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
                    else if hl then hl:Destroy() end end

                    local boxBill = folder:FindFirstChild("BoxGui")
                    if ESPSettings.Boxes or ESPSettings.HealthBar then
                        if not boxBill then
                            boxBill = Instance.new("BillboardGui"); boxBill.Name, boxBill.AlwaysOnTop, boxBill.Size, boxBill.StudsOffset, boxBill.Adornee, boxBill.Parent = "BoxGui", true, UDim2.new(4.5, 0, 5.5, 0), Vector3.new(0, 0, 0), root, folder
                            local box = Instance.new("Frame", boxBill); box.Name, box.Size, box.Position, box.BackgroundTransparency = "Box", UDim2.new(0.85, 0, 1, 0), UDim2.new(0.15, 0, 0, 0), 1
                            local _bs=Instance.new("UIStroke",box); _bs.Name="Stroke"; _bs.Thickness=1.5
                            local hbBg = Instance.new("Frame", boxBill); hbBg.Name, hbBg.Size, hbBg.Position, hbBg.BackgroundColor3, hbBg.BorderSizePixel = "HealthBarBg", UDim2.new(0, 4, 1, 0), UDim2.new(0, 0, 0, 0), Color3.new(0, 0, 0), 0
                            local hbFill = Instance.new("Frame", hbBg); hbFill.Name, hbFill.Size, hbFill.AnchorPoint, hbFill.Position, hbFill.BackgroundColor3, hbFill.BorderSizePixel = "Fill", UDim2.new(1, 0, 1, 0), Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), Color3.new(0, 1, 0), 0
                        end
                        boxBill.Box.Visible = ESPSettings.Boxes; local _sc=boxBill.Box:FindFirstChild("Stroke"); if _sc then _sc.Color=ESPSettings.Color end
                        boxBill.HealthBarBg.Visible = ESPSettings.HealthBar; local healthPct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        boxBill.HealthBarBg.Fill.Size, boxBill.HealthBarBg.Fill.BackgroundColor3 = UDim2.new(1, 0, healthPct, 0), Color3.new(1 - healthPct, healthPct, 0)
                    else if boxBill then boxBill:Destroy() end end

                    local textBill = folder:FindFirstChild("TextGui")
                    if ESPSettings.ShowName or ESPSettings.ShowDistance or ESPSettings.ShowHealth or ESPSettings.ShowTool then
                        if not textBill then
                            textBill = Instance.new("BillboardGui"); textBill.Name, textBill.AlwaysOnTop, textBill.Size, textBill.StudsOffset, textBill.Adornee, textBill.Parent = "TextGui", true, UDim2.new(0, 200, 0, 50), Vector3.new(0, 3.5, 0), root, folder
                            local txt = Instance.new("TextLabel", textBill); txt.Name, txt.Size, txt.BackgroundTransparency, txt.Font, txt.TextSize, txt.TextStrokeTransparency, txt.TextColor3, txt.TextYAlignment = "InfoText", UDim2.new(1, 0, 1, 0), 1, Enum.Font.GothamBold, 12, 0.2, Theme.TextPrimary, Enum.TextYAlignment.Bottom
                        end
                        local dist = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and math.floor((Player.Character.HumanoidRootPart.Position - root.Position).Magnitude) or 0
                        local tStr = (ESPSettings.ShowName and player.Name .. "\n" or "") .. (ESPSettings.ShowDistance and "[" .. dist .. "m] " or "") .. (ESPSettings.ShowHealth and "HP: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth) .. " " or "")
                        if ESPSettings.ShowTool and char:FindFirstChildOfClass("Tool") then tStr = tStr .. "\n[" .. char:FindFirstChildOfClass("Tool").Name .. "]" end
                        textBill.InfoText.Text, textBill.InfoText.TextColor3 = tStr, ESPSettings.Color
                    else if textBill then textBill:Destroy() end end

                    local skeletonFolder = folder:FindFirstChild("SkeletonLines")
                    if ESPSettings.Skeleton then
                        if not skeletonFolder then skeletonFolder = Instance.new("Folder", folder); skeletonFolder.Name = "SkeletonLines" end
                        for i, bonePair in ipairs(hum.RigType == Enum.HumanoidRigType.R15 and R15Bones or R6Bones) do
                            local part1, part2 = char:FindFirstChild(bonePair[1]), char:FindFirstChild(bonePair[2])
                            local lineName = "Bone_" .. i; local line = skeletonFolder:FindFirstChild(lineName)
                            if not line then line = Instance.new("Frame"); line.Name, line.AnchorPoint, line.BorderSizePixel, line.Parent = lineName, Vector2.new(0.5, 0.5), 0, skeletonFolder end
                            if part1 and part2 then
                                local p1, vis1 = workspace.CurrentCamera:WorldToViewportPoint(part1.Position); local p2, vis2 = workspace.CurrentCamera:WorldToViewportPoint(part2.Position)
                                if vis1 and vis2 then line.Size, line.Position, line.Rotation, line.BackgroundColor3, line.Visible = UDim2.new(0, (Vector2.new(p1.X, p1.Y) - Vector2.new(p2.X, p2.Y)).Magnitude, 0, 1.5), UDim2.new(0, (p1.X + p2.X) / 2, 0, (p1.Y + p2.Y) / 2), math.deg(math.atan2(p2.Y - p1.Y, p2.X - p1.X)), ESPSettings.Color, true else line.Visible = false end
                            else line.Visible = false end
                        end
                    else if skeletonFolder then skeletonFolder:Destroy() end end
                else if folder then folder:Destroy() end end
            end
            end
        end
    end

    espLoopRunning = true; AddConnection({ Connected = true, Disconnect = function() espLoopRunning = false end })
    local _espGen = _infoGeneration
    task.spawn(function() while espLoopRunning and _espGen == _infoGeneration do if ESPSettings.Enabled then updateAdvancedESP() end; task.wait(0.1) end end)
    AddConnection(game.Players.PlayerRemoving:Connect(function(player) local folder = ScreenGui:FindFirstChild(player.Name .. "_AdvESP"); if folder then folder:Destroy() end end))

    createSectionHeader(ESPFrame, "⚙️  MASTER CONTROL")
    createToggleSwitch(ESPFrame, "👁️ Enable Master ESP", "Turn the entire ESP system on or off.", function(state) ESPSettings.Enabled = state; if not state then for _, child in pairs(ScreenGui:GetChildren()) do if child:IsA("Folder") and string.find(child.Name, "_AdvESP") then child:Destroy() end end end end)
    createSectionHeader(ESPFrame, "📊  DISPLAY OPTIONS")
    createToggleSwitch(ESPFrame, "📦 Show Boxes", "Draws a 2D box around the player.", function(state) ESPSettings.Boxes = state end)
    createToggleSwitch(ESPFrame, "🧱 See Through Walls", "See players clearly through any object.", function(state) ESPSettings.SeeThrough = state end)
    createToggleSwitch(ESPFrame, "💀 Show Skeleton", "Draws a stickman skeleton over players.", function(state) ESPSettings.Skeleton = state end)
    createToggleSwitch(ESPFrame, "🩸 Show Health Bar", "Display a dynamic health bar beside player.", function(state) ESPSettings.HealthBar = state end)
    createToggleSwitch(ESPFrame, "👤 Show Names", "Display player usernames above them.", function(state) ESPSettings.ShowName = state end)
    createToggleSwitch(ESPFrame, "📏 Show Distance", "Display distance in meters.", function(state) ESPSettings.ShowDistance = state end)
    createToggleSwitch(ESPFrame, "❤️ Show Health Text", "Display player current health.", function(state) ESPSettings.ShowHealth = state end)
    createToggleSwitch(ESPFrame, "🔫 Show Equipped Tool", "Show the item the player is holding.", function(state) ESPSettings.ShowTool = state end)
    createToggleSwitch(ESPFrame, "✨ Enable Highlights", "Show 3D body highlights.", function(state) ESPSettings.EnableHighlight = state end)
    createToggleSwitch(ESPFrame, "🛡️ Team Check", "Hide ESP for players on the same team.", function(state) ESPSettings.TeamCheck = state end)

    createSectionHeader(VisualsFrame, "🔦  FLASHLIGHT")
    do
        local _flashOn   = false
        local _flashPart = nil
        createToggleSwitch(VisualsFrame, "🔦 Flashlight Mode", "Attaches a bright SpotLight to your camera view direction.", function(state)
            _flashOn = state
            if _flashPart and _flashPart.Parent then _flashPart:Destroy(); _flashPart = nil end
            if state then
                _flashPart = Instance.new("SpotLight")
                _flashPart.Brightness = 10; _flashPart.Range = 60; _flashPart.Angle = 50
                _flashPart.Color = Color3.new(1, 1, 1)
                _flashPart.Face = Enum.NormalId.Front
                _flashPart.Parent = workspace.CurrentCamera
                SendNotification("Flashlight Mode ON!", Theme.Green)
            else
                SendNotification("Flashlight Mode OFF!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(VisualsFrame, "🎭  DISCO MODE")
    do
        local _discoConn = nil
        local _discoHue  = 0
        createToggleSwitch(VisualsFrame, "🎭 Disco Mode", "Flashes your character through rainbow colors rapidly.", function(state)
            if _discoConn then _discoConn:Disconnect(); _discoConn = nil end
            if state then
                _discoConn = AddConnection(RunService.Heartbeat:Connect(function(dt)
                    _discoHue = (_discoHue + 2.4 * dt) % 1
                    V6S._discoAcc = (V6S._discoAcc or 0) + dt
                    if V6S._discoAcc < 0.05 then return end
                    V6S._discoAcc = 0
                    local char = Player.Character
                    if char then
                        local col = Color3.fromHSV(_discoHue, 1, 1)
                        local parts = V6S.ownParts()
                        if parts then
                            for i = 1, #parts do
                                local p = parts[i]
                                if p.Name ~= "HumanoidRootPart" then p.Color = col end
                            end
                        end
                        local root2 = char:FindFirstChild("HumanoidRootPart")
                        if root2 then
                            local lt = root2:FindFirstChild("Phantom_Disco") or Instance.new("PointLight", root2)
                            lt.Name = "Phantom_Disco"; lt.Brightness = 8; lt.Range = 20; lt.Color = col
                        end
                    end
                end))
                SendNotification("Disco Mode ON! 🎉", Theme.Green)
            else
                local root3 = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                if root3 then local dl = root3:FindFirstChild("Phantom_Disco"); if dl then dl:Destroy() end end
                SendNotification("Disco Mode OFF!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(VisualsFrame, "🎩  ACCESSORIES")
    do
        local _hideAccOn = false
        local _hideAccConn = nil
        local function _applyHideAcc(char, st)
            if not char then return end
            for _, v in pairs(char:GetChildren()) do
                if v:IsA("Accessory") then
                    local h = v:FindFirstChild("Handle")
                    if h then pcall(function() h.Transparency = st and 1 or 0 end) end
                end
            end
        end
        createToggleSwitch(VisualsFrame, "🎩 Hide Accessories", "Makes all your character accessories (hats/gear) invisible.", function(state)
            _hideAccOn = state
            if _hideAccConn then _hideAccConn:Disconnect(); _hideAccConn = nil end
            pcall(_applyHideAcc, Player.Character, state)
            if state then
                _hideAccConn = AddConnection(Player.CharacterAdded:Connect(function(c) task.wait(0.5); pcall(_applyHideAcc, c, _hideAccOn) end))
                SendNotification("Accessories Hidden!", Theme.Green)
            else
                SendNotification("Accessories Restored!", Theme.Red)
            end
        end, false, true)
    end

    noFogEnabled, noFogConn = false, nil
    createSectionHeader(VisualsFrame, "🌿  ENVIRONMENT")
local xrayEnabled = false
    local originalTransparencies = {}
    createToggleSwitch(VisualsFrame, "🩻 X-Ray Vision", "Makes all map walls semi-transparent so you can see through.", function(state)
        xrayEnabled = state
        if state then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") and not v.Parent:FindFirstChild("Humanoid") and not v:IsA("Terrain") then
                    if not originalTransparencies[v] then originalTransparencies[v] = v.Transparency end
                    v.Transparency = 0.6
                end
            end
            AddConnection(workspace.DescendantAdded:Connect(function(v)
                if xrayEnabled and v:IsA("BasePart") and not v:IsA("Terrain") and not v.Parent:FindFirstChild("Humanoid") then
                    if not originalTransparencies[v] then originalTransparencies[v] = v.Transparency end
                    pcall(function() v.Transparency = 0.6 end)
                end
            end))
            SendNotification("X-Ray Vision Enabled!", Theme.Green)
        else
            for part, trans in pairs(originalTransparencies) do
                if part and part.Parent then part.Transparency = trans end
            end
            table.clear(originalTransparencies)
            SendNotification("X-Ray Vision Disabled!", Theme.Red)
        end
    end, false, true)

    local dayNightLoop = false
    createToggleSwitch(VisualsFrame, "🔄 Day/Night Loop", "Rapidly cycles the game time.", function(state)
        dayNightLoop = state
        if state then
            task.spawn(function()
                while dayNightLoop do
                    Lighting.ClockTime = Lighting.ClockTime + 0.1
                    task.wait()
                end
            end)
        else
            Lighting.ClockTime = _G.OriginalClockTime or 14
        end
    end, false, true)

    createToggleSwitch(VisualsFrame, "🌫️ No Fog", "Removes fog and clouds for clear vision.", function(state)
        noFogEnabled = state
        if state then Lighting.FogStart, Lighting.FogEnd = 1e6, 1e6; for _, v in pairs(Lighting:GetChildren()) do if v:IsA("Atmosphere") or v:IsA("Clouds") then v:Destroy() end end; noFogConn = AddConnection(Lighting.ChildAdded:Connect(function(v) if noFogEnabled and (v:IsA("Atmosphere") or v:IsA("Clouds")) then task.wait(); v:Destroy() end end)) else Lighting.FogStart, Lighting.FogEnd = _G.OriginalFogStart or 0, _G.OriginalFogEnd or 8000; if noFogConn then noFogConn:Disconnect(); noFogConn = nil end end
    end, nil, true)

    fullbrightEnabled = false
    createToggleSwitch(VisualsFrame, "☀️ Fullbright (Light)", "Max out brightness to see in the dark.", function(state) fullbrightEnabled = state; if state then Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = Color3.new(1, 1, 1), 2, 14 else Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = _G.OriginalAmbient, _G.OriginalBrightness, _G.OriginalClockTime end end, nil, true)

    invisRunning, InvisibleCharacter, invisFix, invisDied, realChar = false, nil, nil, nil, nil
    local function RespawnReal() if realChar then realChar.Parent = workspace; local hum = realChar:FindFirstChild("Humanoid"); if hum then hum:ChangeState(Enum.HumanoidStateType.Dead) end; realChar:BreakJoints() end end
    local function TurnVisible()
        if not invisRunning then return end
        pcall(function()
            if invisFix then invisFix:Disconnect() invisFix = nil end; if invisDied then invisDied:Disconnect() invisDied = nil end
            local currentCam, storedCF = workspace.CurrentCamera, nil
            if InvisibleCharacter and InvisibleCharacter.Parent then local root = InvisibleCharacter:FindFirstChild("HumanoidRootPart"); if root then storedCF = root.CFrame end; InvisibleCharacter:Destroy(); InvisibleCharacter = nil end
            if realChar and realChar.Parent then Player.Character = realChar; realChar.Parent = workspace; local root = realChar:FindFirstChild("HumanoidRootPart"); if root then root.CFrame = storedCF or root.CFrame; pcall(function() root.AssemblyLinearVelocity = Vector3.new(0,0,0) end) end; local hum = realChar:FindFirstChild("Humanoid"); if hum then currentCam.CameraSubject = hum end; local animate = realChar:FindFirstChild("Animate"); if animate then animate.Disabled = true task.wait() animate.Disabled = false end end
        end)
        invisRunning, realChar = false, nil
    end

    local function TurnInvisible()
        if invisRunning then return end
        realChar = Player.Character; if not realChar then return end
        local realRoot, realHum = realChar:FindFirstChild("HumanoidRootPart"), realChar:FindFirstChild("Humanoid"); if not realRoot or not realHum then return end
        invisRunning, realChar.Archivable = true, true; InvisibleCharacter = realChar:Clone(); InvisibleCharacter.Name, InvisibleCharacter.Parent = "Ghost_"..Player.Name, Lighting
        for _, v in pairs(InvisibleCharacter:GetDescendants()) do if v:IsA("BasePart") then v.Transparency = v.Name == "HumanoidRootPart" and 1 or 0.5 end end
        local cf = realRoot.CFrame; realRoot.CFrame, InvisibleCharacter.Parent, InvisibleCharacter:FindFirstChild("HumanoidRootPart").CFrame, Player.Character = CFrame.new(0, 100000, 0), workspace, cf, InvisibleCharacter
        workspace.CurrentCamera.CameraSubject = InvisibleCharacter:FindFirstChild("Humanoid")
        local animate = InvisibleCharacter:FindFirstChild("Animate"); if animate then animate.Disabled = true task.wait() animate.Disabled = false end
        invisFix = AddConnection(RunService.Stepped:Connect(function() pcall(function() if realChar and realChar.Parent and realRoot then realRoot.CFrame = CFrame.new(0, 100000, 0); realRoot.AssemblyLinearVelocity = Vector3.new(0,0,0) end end) end))
        if InvisibleCharacter:FindFirstChild("Humanoid") then invisDied = InvisibleCharacter:FindFirstChild("Humanoid").Died:Connect(function() TurnVisible(); RespawnReal() end) end
    end

    createSectionHeader(VisualsFrame, "🧍  CHARACTER")
    createToggleSwitch(VisualsFrame, "👻 Invisible Mode (FE)", "Makes your character invisible to others.", function(state) if state then TurnInvisible() else TurnVisible() end end, nil, true)
    createSectionHeader(VisualsFrame, "📷  CAMERA")
    createSlider(VisualsFrame, "🔭 Field Of View (FOV)", "Adjust the camera field of view.", 70, 120, 70, function(val) workspace.CurrentCamera.FieldOfView = val end, true)
    zoomToggleState, customZoomValue = false, 128
    createToggleSwitch(VisualsFrame, "🔭 Enable Custom Zoom", "Override the maximum camera zoom distance.", function(state) zoomToggleState = state; Player.CameraMaxZoomDistance = state and customZoomValue or defaultMaxZoom end)
    createSlider(VisualsFrame, "📏 Zoom Distance Value", "Set the max distance for custom zoom.", 50, 10000, 128, function(val) customZoomValue = val; if zoomToggleState then Player.CameraMaxZoomDistance = val end end)
    createButton(VisualsFrame, "♾️ Unlimited Zoom", "Allows the camera to zoom out infinitely.", Theme.Accent, function() Player.CameraMaxZoomDistance = 9e9; SendNotification("Max Zoom set to Unlimited!", Theme.Green) end)

    cameraOcclusionEnabled = false
    createToggleSwitch(VisualsFrame, "👁️ Camera Noclip", "Allows your camera to see through walls (changes occlusion mode to Invisicam).", function(state)
        cameraOcclusionEnabled = state
        Player.DevCameraOcclusionMode = state and Enum.DevCameraOcclusionMode.Invisicam or Enum.DevCameraOcclusionMode.Zoom
        SendNotification(state and "Camera Noclip Enabled!" or "Camera Noclip Disabled!", state and Theme.Green or Theme.Red)
    end, true, false)
    if Settings["👁️ Camera Noclip"] then
        cameraOcclusionEnabled = true
        Player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    end

    showInvisEnabled, showInvisWalls = false, {}
    local function applyShowInvis()
        showInvisWalls = {}
        for _, part in pairs(workspace:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency == 1 and part.Name ~= "HumanoidRootPart" then
                showInvisWalls[part] = true
                pcall(function() part.Transparency = 0.5 end)
            end
        end
    end
    createToggleSwitch(VisualsFrame, "🧱 Show Invisible Walls", "Reveals all hidden (Transparency=1) parts in the workspace. Toggle off to re-hide them.", function(state)
        showInvisEnabled = state
        if state then
            applyShowInvis()
            SendNotification("Invisible Walls Revealed!", Theme.Green)
        else
            for part in pairs(showInvisWalls) do
                pcall(function() if part and part.Parent then part.Transparency = 1 end end)
            end
            showInvisWalls = {}
            SendNotification("Invisible Walls Hidden!", Theme.Red)
        end
    end, true, false)
    if Settings["🧱 Show Invisible Walls"] then
        showInvisEnabled = true; applyShowInvis()
    end

    rainbowCharEnabled, rainbowHue, rainbowConn = false, 0, nil
    createToggleSwitch(VisualsFrame, "🌈 Rainbow Character", "Cycles your character through rainbow colors.", function(state)
        rainbowCharEnabled = state
        if rainbowConn then rainbowConn:Disconnect(); rainbowConn = nil end
        if state then
            rainbowConn = AddConnection(RunService.Heartbeat:Connect(function(dt)
                rainbowHue = (rainbowHue + 0.12 * dt) % 1
                V6S._rbAcc = (V6S._rbAcc or 0) + dt
                if V6S._rbAcc < 0.1 then return end
                V6S._rbAcc = 0
                local parts = V6S.ownParts()
                if parts then
                    local col = Color3.fromHSV(rainbowHue, 1, 1)
                    for i = 1, #parts do
                        local part = parts[i]
                        if part.Name ~= "HumanoidRootPart" then part.Color = col end
                    end
                end
            end))
            SendNotification("Rainbow Character Enabled!", Theme.Green)
        else
            if rainbowConn then rainbowConn:Disconnect(); rainbowConn = nil end
            SendNotification("Rainbow Character Disabled!", Theme.Red)
        end
    end, false, true)

    do
        local _headlessOn = false
        local _headlessConn = nil
        local function _applyHeadless(char)
            if not char or not _headlessOn then return end
            task.wait(0.3)
            local head = char:FindFirstChild("Head")
            if head then
                pcall(function() head.Transparency = 1 end)
                for _, d in pairs(head:GetChildren()) do
                    if d:IsA("Decal") then pcall(function() d.Transparency = 1 end) end
                end
            end
            for _, acc in pairs(char:GetChildren()) do
                if acc:IsA("Accessory") then
                    local handle = acc:FindFirstChild("Handle")
                    if handle then pcall(function() handle.Transparency = 1 end) end
                end
            end
        end
        createToggleSwitch(VisualsFrame, "💀 Headless (Local)", "Makes your head invisible. Persists on respawn.", function(state)
            _headlessOn = state
            if _headlessConn then _headlessConn:Disconnect(); _headlessConn = nil end
            if state then
                _applyHeadless(Player.Character)
                _headlessConn = AddConnection(Player.CharacterAdded:Connect(_applyHeadless))
                SendNotification("Headless Mode ON!", Theme.Red)
            else
                local char = Player.Character
                if char then
                    local head = char:FindFirstChild("Head")
                    if head then
                        pcall(function() head.Transparency = 0 end)
                        for _, d in pairs(head:GetChildren()) do
                            if d:IsA("Decal") then pcall(function() d.Transparency = 0 end) end
                        end
                    end
                    for _, acc in pairs(char:GetChildren()) do
                        if acc:IsA("Accessory") then
                            local handle = acc:FindFirstChild("Handle")
                            if handle then pcall(function() handle.Transparency = 0 end) end
                        end
                    end
                end
                SendNotification("Headless Mode OFF!", Theme.Green)
            end
        end, false, true)
    end

    createSectionHeader(VisualsFrame, "💡  LIGHTING")
    createSlider(VisualsFrame, "🕐 Time of Day", "Control the in-game clock time (0-24h).", 0, 24, math.floor(Lighting.ClockTime), function(val)
        Lighting.ClockTime = val
    end, true)

    createSlider(VisualsFrame, "🌓 Ambient Darkness", "Adjust ambient darkness level (0=dark, 100=bright).", 0, 100, 50, function(val)
        local v = val / 100
        Lighting.Ambient = Color3.fromRGB(v*255, v*255, v*255)
    end, true)

    createSectionHeader(VisualsFrame, "🌅  SHADERS & FILTERS")

    local selectedShader = "Default"
    local shaderDropdownBtn = createButton(VisualsFrame, "🌈 Shader: " .. selectedShader, "Select a visual shader preset.", Theme.Accent, function() end)

    local shaderFrame = Instance.new("ScrollingFrame")
    shaderFrame.Size, shaderFrame.Visible, shaderFrame.Parent, shaderFrame.ScrollBarThickness = UDim2.new(0.96, 0, 0, 150), false, VisualsFrame, 4
    createLayout(shaderFrame)

    local shaderPresets = {
        "Default", "Realistic", "Ultra Realistic", "Night", "Horror",
        "Morning", "Cyberpunk", "Anime Vibrant", "Black & White", "Cinematic", "Dreamy",
        "HDR", "Warm Glow", "Sunset", "Misty Forest", "Retro", "Underwater"
    }

    PhSkin.Tap(shaderDropdownBtn, function()
        shaderFrame.Visible = not shaderFrame.Visible
        if shaderFrame.Visible then
            shaderFrame:ClearAllChildren(); createLayout(shaderFrame)
            for _, sName in ipairs(shaderPresets) do
                local btn = Instance.new("TextButton")
                btn.Size, btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.Parent = UDim2.new(1, 0, 0, 30), Theme.ItemHover, sName, Theme.TextPrimary, shaderFrame
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

                PhSkin.Tap(btn, function()
                    selectedShader = sName
                    for _, child in pairs(shaderDropdownBtn:GetChildren()) do
                        if child:IsA("TextLabel") and string.find(child.Text, "Shader:") then
                            child.Text = "🌈 Shader: " .. sName
                        end
                    end
                    shaderFrame.Visible = false
                end)
            end
        end
    end)

    if _G.OriginalOutdoorAmbient == nil then
        _G.OriginalOutdoorAmbient = Lighting.OutdoorAmbient
        _G.OriginalEnvDiffuse = Lighting.EnvironmentDiffuseScale
        _G.OriginalEnvSpecular = Lighting.EnvironmentSpecularScale
        _G.OriginalShadows = Lighting.GlobalShadows
        _G.OriginalFogColor = Lighting.FogColor
    end

    local function applyLightingShader(preset)
        pcall(function()
            for _, v in pairs(Lighting:GetChildren()) do
                if v.Name == "PhantomShaderEffect" then
                    v:Destroy()
                end
            end
        end)

        pcall(function() Lighting.Ambient = _G.OriginalAmbient or Color3.fromRGB(128, 128, 128) end)
        pcall(function() Lighting.OutdoorAmbient = _G.OriginalOutdoorAmbient or Color3.fromRGB(128, 128, 128) end)
        pcall(function() Lighting.Brightness = _G.OriginalBrightness or 1 end)
        pcall(function() Lighting.ClockTime = _G.OriginalClockTime or 14 end)
        pcall(function() Lighting.FogStart = _G.OriginalFogStart or 0 end)
        pcall(function() Lighting.FogEnd = _G.OriginalFogEnd or 100000 end)
        pcall(function() Lighting.FogColor = _G.OriginalFogColor or Color3.fromRGB(192, 192, 192) end)
        pcall(function() Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0) end)
        pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0) end)
        pcall(function() Lighting.EnvironmentDiffuseScale = _G.OriginalEnvDiffuse or 0 end)
        pcall(function() Lighting.EnvironmentSpecularScale = _G.OriginalEnvSpecular or 0 end)
        pcall(function() Lighting.GlobalShadows = _G.OriginalShadows ~= nil and _G.OriginalShadows or true end)
        pcall(function() Lighting.ExposureCompensation = 0 end)

        pcall(function()
            if preset == "Realistic" or preset == "Ultra Realistic" or preset == "Cinematic" or preset == "HDR" then
                if sethiddenproperty then sethiddenproperty(Lighting, "Technology", Enum.Technology.Future) end
            end
        end)

        if preset == "Default" then return end

        local function addEffect(className, props)
            local ok, effect = pcall(function() return Instance.new(className) end)
            if not ok then return end
            effect.Name = "PhantomShaderEffect"
            for k, v2 in pairs(props) do pcall(function() effect[k] = v2 end) end
            pcall(function() effect.Parent = Lighting end)
        end

        if preset == "Realistic" then
            Lighting.GlobalShadows = true
            Lighting.EnvironmentDiffuseScale = 1
            Lighting.EnvironmentSpecularScale = 1
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(118, 120, 125)
            Lighting.OutdoorAmbient = Color3.fromRGB(138, 140, 148)
            Lighting.ExposureCompensation = 0.1
            Lighting.ColorShift_Top = Color3.fromRGB(255, 248, 235)
            Lighting.ColorShift_Bottom = Color3.fromRGB(225, 238, 255)
            addEffect("ColorCorrectionEffect", {Contrast = 0.15, Saturation = 0.12, TintColor = Color3.fromRGB(255, 252, 246)})
            addEffect("BloomEffect", {Intensity = 0.04, Size = 16, Threshold = 2.8})
            addEffect("SunRaysEffect", {Intensity = 0.07, Spread = 0.07})

        elseif preset == "Ultra Realistic" then
            Lighting.GlobalShadows = true
            Lighting.EnvironmentDiffuseScale = 1
            Lighting.EnvironmentSpecularScale = 1
            Lighting.Brightness = 2.2
            Lighting.Ambient = Color3.fromRGB(100, 105, 112)
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 132, 140)
            Lighting.ExposureCompensation = 0.15
            Lighting.ColorShift_Top = Color3.fromRGB(255, 242, 215)
            Lighting.ColorShift_Bottom = Color3.fromRGB(215, 232, 255)
            addEffect("ColorCorrectionEffect", {Contrast = 0.22, Saturation = 0.18, TintColor = Color3.fromRGB(255, 250, 242)})
            addEffect("BloomEffect", {Intensity = 0.06, Size = 22, Threshold = 2.2})
            addEffect("SunRaysEffect", {Intensity = 0.14, Spread = 0.10})
            addEffect("DepthOfFieldEffect", {FarIntensity = 0.08, FocusDistance = 55, InFocusRadius = 65, NearIntensity = 0.04})

        elseif preset == "Night" then
            Lighting.ClockTime = 0
            Lighting.Brightness = 2.5
            Lighting.Ambient = Color3.fromRGB(185, 188, 225)
            Lighting.OutdoorAmbient = Color3.fromRGB(148, 152, 200)
            Lighting.EnvironmentDiffuseScale = 0.6
            Lighting.EnvironmentSpecularScale = 0.7
            Lighting.ColorShift_Top = Color3.fromRGB(180, 195, 255)
            addEffect("ColorCorrectionEffect", {Contrast = 0.2, Saturation = -0.3, TintColor = Color3.fromRGB(170, 185, 255)})
            addEffect("BloomEffect", {Intensity = 0.25, Size = 22, Threshold = 1.8})
            addEffect("SunRaysEffect", {Intensity = 0.05, Spread = 0.08})

        elseif preset == "Horror" then
            Lighting.ClockTime = 0
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(165, 112, 112)
            Lighting.OutdoorAmbient = Color3.fromRGB(132, 82, 82)
            Lighting.EnvironmentDiffuseScale = 0.3
            Lighting.EnvironmentSpecularScale = 0.3
            Lighting.FogEnd = 220
            Lighting.FogColor = Color3.fromRGB(25, 8, 8)
            addEffect("ColorCorrectionEffect", {Contrast = 0.5, Saturation = -0.5, TintColor = Color3.fromRGB(255, 145, 145)})
            addEffect("BloomEffect", {Intensity = 0.12, Size = 18, Threshold = 2.2})
            addEffect("DepthOfFieldEffect", {FarIntensity = 0.35, FocusDistance = 28, InFocusRadius = 18, NearIntensity = 0.1})

        elseif preset == "Morning" then
            Lighting.ClockTime = 6.5
            Lighting.Brightness = 2.5
            Lighting.Ambient = Color3.fromRGB(195, 168, 132)
            Lighting.OutdoorAmbient = Color3.fromRGB(220, 185, 148)
            Lighting.EnvironmentDiffuseScale = 1
            Lighting.EnvironmentSpecularScale = 0.6
            Lighting.ExposureCompensation = 0.1
            Lighting.ColorShift_Top = Color3.fromRGB(255, 220, 160)
            addEffect("ColorCorrectionEffect", {Contrast = 0.18, Saturation = 0.45, TintColor = Color3.fromRGB(255, 240, 210)})
            addEffect("SunRaysEffect", {Intensity = 0.35, Spread = 0.6})
            addEffect("BloomEffect", {Intensity = 0.08, Size = 24, Threshold = 2.5})

        elseif preset == "Cyberpunk" then
            Lighting.ClockTime = 2
            Lighting.Brightness = 2.5
            Lighting.Ambient = Color3.fromRGB(130, 85, 170)
            Lighting.OutdoorAmbient = Color3.fromRGB(100, 55, 130)
            Lighting.EnvironmentDiffuseScale = 0.4
            Lighting.EnvironmentSpecularScale = 1
            Lighting.FogEnd = 600
            Lighting.FogColor = Color3.fromRGB(40, 10, 60)
            addEffect("ColorCorrectionEffect", {Contrast = 0.4, Saturation = 0.8, TintColor = Color3.fromRGB(255, 140, 255)})
            addEffect("BloomEffect", {Intensity = 1.0, Size = 44, Threshold = 0.3})
            addEffect("SunRaysEffect", {Intensity = 0.08, Spread = 0.08})

        elseif preset == "Anime Vibrant" then
            Lighting.Brightness = 2.5
            Lighting.Ambient = Color3.fromRGB(195, 195, 200)
            Lighting.OutdoorAmbient = Color3.fromRGB(230, 230, 235)
            Lighting.EnvironmentDiffuseScale = 1
            Lighting.EnvironmentSpecularScale = 0.5
            Lighting.ExposureCompensation = 0.1
            addEffect("ColorCorrectionEffect", {Contrast = 0.25, Saturation = 1.4, TintColor = Color3.fromRGB(255, 255, 255)})
            addEffect("BloomEffect", {Intensity = 0.25, Size = 22, Threshold = 1.2})

        elseif preset == "Black & White" then
            Lighting.Brightness = 2
            Lighting.EnvironmentDiffuseScale = 0.8
            Lighting.EnvironmentSpecularScale = 0.5
            Lighting.ExposureCompensation = 0.05
            addEffect("ColorCorrectionEffect", {Contrast = 0.35, Saturation = -1, Brightness = 0.02})
            addEffect("BloomEffect", {Intensity = 0.04, Size = 18, Threshold = 2.5})

        elseif preset == "Cinematic" then
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(110, 112, 118)
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 130, 138)
            Lighting.EnvironmentDiffuseScale = 1
            Lighting.EnvironmentSpecularScale = 0.7
            Lighting.ExposureCompensation = 0.05
            addEffect("ColorCorrectionEffect", {Contrast = 0.45, Saturation = -0.12, TintColor = Color3.fromRGB(248, 245, 235)})
            addEffect("BloomEffect", {Intensity = 0.08, Size = 28, Threshold = 2})
            addEffect("DepthOfFieldEffect", {FarIntensity = 0.18, FocusDistance = 42, InFocusRadius = 38, NearIntensity = 0.05})

        elseif preset == "Dreamy" then
            pcall(function() Lighting.Brightness = 2.8 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(200, 185, 215) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(220, 205, 235) end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0.6 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0.3 end)
            pcall(function() Lighting.ExposureCompensation = 0.15 end)
            pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(255, 220, 255) end)
            addEffect("ColorCorrectionEffect", {Contrast = -0.1, Saturation = 0.5, TintColor = Color3.fromRGB(255, 228, 255)})
            addEffect("BloomEffect", {Intensity = 0.7, Size = 52, Threshold = 0.4})
            addEffect("DepthOfFieldEffect", {FarIntensity = 0.12, FocusDistance = 22, InFocusRadius = 28, NearIntensity = 0.06})

        elseif preset == "HDR" then
            pcall(function() Lighting.GlobalShadows = true end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 1 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 1 end)
            pcall(function() Lighting.Brightness = 2.5 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(95, 98, 108) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(120, 124, 138) end)
            pcall(function() Lighting.ExposureCompensation = 0.2 end)
            pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(255, 245, 220) end)
            pcall(function() Lighting.ColorShift_Bottom = Color3.fromRGB(210, 228, 255) end)
            addEffect("ColorCorrectionEffect", {Contrast = 0.55, Saturation = 0.35, TintColor = Color3.fromRGB(255, 253, 248)})
            addEffect("BloomEffect", {Intensity = 0.18, Size = 30, Threshold = 1.8})
            addEffect("SunRaysEffect", {Intensity = 0.18, Spread = 0.12})

        elseif preset == "Warm Glow" then
            pcall(function() Lighting.Brightness = 2.2 end)
            pcall(function() Lighting.ClockTime = 15 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(210, 175, 120) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(235, 195, 140) end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0.8 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0.5 end)
            pcall(function() Lighting.ExposureCompensation = 0.1 end)
            pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(255, 210, 145) end)
            pcall(function() Lighting.ColorShift_Bottom = Color3.fromRGB(255, 190, 100) end)
            addEffect("ColorCorrectionEffect", {Contrast = 0.12, Saturation = 0.55, TintColor = Color3.fromRGB(255, 235, 195)})
            addEffect("BloomEffect", {Intensity = 0.45, Size = 36, Threshold = 1.0})
            addEffect("SunRaysEffect", {Intensity = 0.22, Spread = 0.45})

        elseif preset == "Sunset" then
            pcall(function() Lighting.ClockTime = 18.5 end)
            pcall(function() Lighting.Brightness = 2.2 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(215, 130, 80) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(240, 148, 90) end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 1 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0.7 end)
            pcall(function() Lighting.ExposureCompensation = 0.05 end)
            pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(255, 165, 60) end)
            pcall(function() Lighting.ColorShift_Bottom = Color3.fromRGB(255, 90, 40) end)
            addEffect("ColorCorrectionEffect", {Contrast = 0.28, Saturation = 0.75, TintColor = Color3.fromRGB(255, 218, 168)})
            addEffect("BloomEffect", {Intensity = 0.55, Size = 42, Threshold = 0.8})
            addEffect("SunRaysEffect", {Intensity = 0.55, Spread = 0.8})

        elseif preset == "Misty Forest" then
            pcall(function() Lighting.ClockTime = 7 end)
            pcall(function() Lighting.Brightness = 1.6 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(160, 185, 168) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(175, 200, 182) end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0.5 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0.2 end)
            pcall(function() Lighting.FogEnd = 280 end)
            pcall(function() Lighting.FogColor = Color3.fromRGB(195, 215, 200) end)
            addEffect("ColorCorrectionEffect", {Contrast = 0.08, Saturation = 0.2, TintColor = Color3.fromRGB(210, 230, 215)})
            addEffect("BloomEffect", {Intensity = 0.2, Size = 28, Threshold = 1.6})

        elseif preset == "Retro" then
            pcall(function() Lighting.Brightness = 1.8 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(168, 145, 105) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(182, 158, 118) end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0.5 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0.2 end)
            pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(220, 195, 145) end)
            pcall(function() Lighting.ColorShift_Bottom = Color3.fromRGB(195, 165, 110) end)
            addEffect("ColorCorrectionEffect", {Contrast = 0.5, Saturation = -0.55, TintColor = Color3.fromRGB(255, 235, 185), Brightness = -0.04})
            addEffect("BloomEffect", {Intensity = 0.06, Size = 16, Threshold = 2.8})

        elseif preset == "Underwater" then
            pcall(function() Lighting.Brightness = 1.4 end)
            pcall(function() Lighting.Ambient = Color3.fromRGB(55, 110, 165) end)
            pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(40, 95, 148) end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0.4 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0.6 end)
            pcall(function() Lighting.FogEnd = 180 end)
            pcall(function() Lighting.FogColor = Color3.fromRGB(30, 80, 140) end)
            pcall(function() Lighting.ColorShift_Top = Color3.fromRGB(60, 140, 220) end)
            pcall(function() Lighting.ColorShift_Bottom = Color3.fromRGB(20, 80, 145) end)
            addEffect("ColorCorrectionEffect", {Contrast = 0.18, Saturation = 0.45, TintColor = Color3.fromRGB(160, 205, 255)})
            addEffect("BloomEffect", {Intensity = 0.3, Size = 28, Threshold = 1.5})
            addEffect("DepthOfFieldEffect", {FarIntensity = 0.22, FocusDistance = 30, InFocusRadius = 35, NearIntensity = 0.08})
        end
    end

    createButton(VisualsFrame, "✅ Apply Shader", "Applies the currently selected shader.", Theme.Green, function()
        applyLightingShader(selectedShader)
        SendNotification("✅ Shader Applied: " .. selectedShader, Theme.Green)
    end)

    createButton(VisualsFrame, "↩️ Reset Shader", "Removes all shader effects and restores original lighting.", Theme.Red, function()
        applyLightingShader("Default")
        selectedShader = "Default"
        for _, child in pairs(shaderDropdownBtn:GetChildren()) do
            if child:IsA("TextLabel") and string.find(child.Text, "Shader:") then
                child.Text = "🌈 Shader: Default"
            end
        end
        SendNotification("Shader Reset to Default!", Theme.Yellow)
    end)

    selectedPlayer, mimicEnabled, mimicConnection = nil, false, nil
    createSectionHeader(PlayersFrame, "🔍  INSPECT")
    createButton(PlayersFrame, "🔍 Inspect Player", "Search any player by name or UserId and see their details.", Theme.Accent, function()
        PhSkin.Inspect.open("inspect")
    end)

    local function updateMimic()
        if mimicConnection then mimicConnection:Disconnect() end
        local mt = PhSkin.Inspect.get("🦜 Chat Mimic")
        if mimicEnabled and mt then
            mimicConnection = AddConnection(mt.Chatted:Connect(function(msg)
                task.wait(0.1); local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                if events and events:FindFirstChild("SayMessageRequest") then events.SayMessageRequest:FireServer(msg, "All") else local tcs = game:GetService("TextChatService"); if tcs and tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral") then tcs.TextChannels.RBXGeneral:SendAsync(msg) end end
            end))
        end
    end

    PhSkin.Inspect.bind("player", function() return selectedPlayer end, function(p) selectedPlayer = p end)
    PhSkin.Inspect.onChange["🦜 Chat Mimic"] = function() updateMimic() end

    local cachedOutfitModel = nil
    local outfitRespawnConn = nil

    local function copyAvatarToLocal(targetChar)
        local localChar = Player.Character
        if not localChar or not targetChar then return false end

        local success, err = pcall(function()
            local localHum = localChar:FindFirstChildOfClass("Humanoid")
            local targetHum = targetChar:FindFirstChildOfClass("Humanoid")

            for _, v in pairs(localChar:GetChildren()) do
                if v:IsA("Accessory") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("ShirtGraphic") or v:IsA("BodyColors") or v:IsA("CharacterMesh") then
                    v:Destroy()
                end
            end

            for _, v in pairs(targetChar:GetChildren()) do
                if v:IsA("Shirt") or v:IsA("Pants") or v:IsA("ShirtGraphic") or v:IsA("BodyColors") or v:IsA("CharacterMesh") then
                    v:Clone().Parent = localChar
                elseif v:IsA("Accessory") then
                    local clonedAcc = v:Clone()
                    local handle = clonedAcc:FindFirstChild("Handle")

                    if handle then
                        handle.Anchored = false
                        handle.CanCollide = false

                        if localChar:FindFirstChild("Head") then
                            handle.CFrame = localChar.Head.CFrame
                        end

                        for _, desc in pairs(clonedAcc:GetDescendants()) do
                            if desc:IsA("JointInstance") then
                                desc:Destroy()
                            end
                        end

                        local accAttachment = handle:FindFirstChildOfClass("Attachment")
                        local charAttachment = nil

                        if accAttachment then
                            for _, part in pairs(localChar:GetChildren()) do
                                if part:IsA("BasePart") then
                                    local found = part:FindFirstChild(accAttachment.Name)
                                    if found and found:IsA("Attachment") then
                                        charAttachment = found
                                        break
                                    end
                                end
                            end
                        end

                        if charAttachment then
                            clonedAcc.Parent = localChar
                            handle.CFrame = charAttachment.Parent.CFrame * charAttachment.CFrame * accAttachment.CFrame:Inverse()

                            local weld = Instance.new("Weld")
                            weld.Name = "PhantomAccessoryWeld"
                            weld.Part0 = charAttachment.Parent
                            weld.Part1 = handle
                            weld.C0 = charAttachment.CFrame
                            weld.C1 = accAttachment.CFrame
                            weld.Parent = handle
                        else
                            if localHum then localHum:AddAccessory(clonedAcc) else clonedAcc.Parent = localChar end
                        end
                    else
                        if localHum then localHum:AddAccessory(clonedAcc) else clonedAcc.Parent = localChar end
                    end
                end
            end

            for _, targetPart in pairs(targetChar:GetChildren()) do
                if targetPart:IsA("BasePart") then
                    local localPart = localChar:FindFirstChild(targetPart.Name)
                    if localPart and localPart:IsA("BasePart") then
                        localPart.Color = targetPart.Color

                        local targetMesh = targetPart:FindFirstChildOfClass("SpecialMesh")
                        local localMesh = localPart:FindFirstChildOfClass("SpecialMesh")

                        if targetMesh then
                            if localMesh then
                                localMesh.MeshId = targetMesh.MeshId
                                localMesh.TextureId = targetMesh.TextureId
                                localMesh.Scale = targetMesh.Scale
                                localMesh.MeshType = targetMesh.MeshType
                            else
                                targetMesh:Clone().Parent = localPart
                            end
                        elseif localMesh then
                            localMesh:Destroy()
                        end

                        if targetPart.Name == "Head" then
                            local targetFace = targetPart:FindFirstChild("face") or targetPart:FindFirstChildOfClass("Decal")
                            local localFace = localPart:FindFirstChild("face") or localPart:FindFirstChildOfClass("Decal")

                            if targetFace then
                                if localFace then
                                    localFace.Texture = targetFace.Texture
                                else
                                    targetFace:Clone().Parent = localPart
                                end
                            elseif localFace then
                                localFace:Destroy()
                            end
                        end
                    end
                end
            end

            if localHum and targetHum then
                for _, scale in pairs(targetHum:GetChildren()) do
                    if scale:IsA("NumberValue") then
                        local localScale = localHum:FindFirstChild(scale.Name)
                        if localScale and localScale:IsA("NumberValue") then
                            localScale.Value = scale.Value
                        end
                    end
                end
            end
        end)

        if not success then warn("Outfit Copy Error: ", err) end
        return success
    end

    createSectionHeader(PlayersFrame, "🎭  APPEARANCE")
    createButton(PlayersFrame, "👗 Copy Outfit (Visual)", "Copy the selected player's avatar outfit locally.", Color3.fromRGB(150, 50, 255), function()
        local selectedPlayer = PhSkin.Inspect.get("👗 Copy Outfit (Visual)")
        if not selectedPlayer or not selectedPlayer.Character then
            SendNotification("Select a target player first!", Theme.Red)
            return
        end

        selectedPlayer.Character.Archivable = true
        if cachedOutfitModel then
            cachedOutfitModel:Destroy()
        end
        cachedOutfitModel = selectedPlayer.Character:Clone()

        if copyAvatarToLocal(cachedOutfitModel) then
            SendNotification("Copied " .. selectedPlayer.Name .. "'s Outfit A to Z!", Theme.Green)
        else
            SendNotification("Error cloning outfit.", Theme.Red)
        end

        if not outfitRespawnConn then
            outfitRespawnConn = AddConnection(Player.CharacterAdded:Connect(function(char)
                if cachedOutfitModel then
                    task.spawn(function()
                        task.wait(1.5)
                        if Player.Character then
                            copyAvatarToLocal(cachedOutfitModel)
                        end
                    end)
                end
            end))
        end
    end)

    createButton(PlayersFrame, "🔄 Reset Outfit", "Revert back to your original avatar.", Theme.Yellow, function()
        if cachedOutfitModel then
            cachedOutfitModel:Destroy()
            cachedOutfitModel = nil
        end
        if outfitRespawnConn then
            outfitRespawnConn:Disconnect()
            outfitRespawnConn = nil
        end

        if Player.Character then
            Player.Character:BreakJoints()
            SendNotification("Outfit Reset! Respawning...", Theme.Green)
        end
    end)

    createSectionHeader(PlayersFrame, "💬  SOCIAL")
    createToggleSwitch(PlayersFrame, "🦜 Chat Mimic", "Repeat whatever the selected player types.", function(state) mimicEnabled = state; updateMimic() end)
    createSectionHeader(PlayersFrame, "⚡  ACTIONS")
    createButton(PlayersFrame, "🌀 Teleport to Player", "Instantly teleport to the selected player.", Theme.Accent, function() local selectedPlayer = PhSkin.Inspect.get("🌀 Teleport to Player"); if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then _G.Phantom_TpBypass=tick()+0.75; Player.Character:SetPrimaryPartCFrame(selectedPlayer.Character.HumanoidRootPart.CFrame) end end)
    createButton(PlayersFrame, "🧲 Bring Player (Client)", "Visually bring the player to you (Local Only).", Theme.Green, function() local selectedPlayer = PhSkin.Inspect.get("🧲 Bring Player (Client)"); if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then selectedPlayer.Character.HumanoidRootPart.CFrame = Player.Character.HumanoidRootPart.CFrame end end)

do
    local _h = Instance.new("TextLabel")
    _h.Text = "🏷️  YOUR NAME TAG"
    _h.Size = UDim2.new(0.96, 0, 0, 24)
    _h.BackgroundTransparency = 1
    _h.TextColor3 = Theme.Accent
    _h.Font = Enum.Font.GothamBold
    _h.TextSize = 11
    _h.TextXAlignment = Enum.TextXAlignment.Left
    _h.Parent = TagsFrame
end

local tagTitle = Instance.new("TextLabel")
tagTitle.Text = "💎 Global Name Tag"
tagTitle.Size = UDim2.new(0.96, 0, 0, 30)
tagTitle.BackgroundTransparency = 1
tagTitle.TextColor3 = Theme.Accent
tagTitle.Font = Enum.Font.GothamBold
tagTitle.TextSize = 16
tagTitle.Parent = TagsFrame

local tagTextBox = createTextBox(TagsFrame, "Type your custom tag...", "Set a global tag for everyone to see.", function() end)

local tagAnimDropdownBtn = createButton(TagsFrame, "✨ Tag Anim: " .. CurrentTagAnimation, "Choose the animation for your tag.", Theme.Accent, function() end)
local tagAnimFrame = Instance.new("ScrollingFrame")
tagAnimFrame.Size, tagAnimFrame.Visible, tagAnimFrame.Parent, tagAnimFrame.ScrollBarThickness = UDim2.new(0.96, 0, 0, 130), false, TagsFrame, 4
createLayout(tagAnimFrame)

local tagAnims = {"None", "Falling Stars", "Bubbles", "Snow"}

PhSkin.Tap(tagAnimDropdownBtn, function()
    tagAnimFrame.Visible = not tagAnimFrame.Visible
    if tagAnimFrame.Visible then
        tagAnimFrame:ClearAllChildren(); createLayout(tagAnimFrame)
        for _, animName in ipairs(tagAnims) do
            local btn = Instance.new("TextButton")
            btn.Size, btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.Parent = UDim2.new(1, 0, 0, 30), Theme.ItemHover, animName, Theme.TextPrimary, tagAnimFrame
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

            PhSkin.Tap(btn, function()
                CurrentTagAnimation = animName
                for _, child in pairs(tagAnimDropdownBtn:GetChildren()) do
                    if child:IsA("TextLabel") and string.find(child.Text, "Tag Anim:") then
                        child.Text = "✨ Tag Anim: " .. animName
                    end
                end
                tagAnimFrame.Visible = false

                if Player.Character and Player.Character:FindFirstChild("Head") and Player.Character.Head:FindFirstChild("PhantomPremiumTag") then
                    local txt = tagTextBox.Text ~= "" and tagTextBox.Text or "Phantom User"
                    CreatePremiumTag(Player.Character, txt, Player.Name)
                end
            end)
        end
    end
end)

local tagStyleDropdownBtn = createButton(TagsFrame, "🎨 Tag Style: " .. CurrentTagStyle, "Choose the box design for your tag.", Theme.Accent, function() end)
local tagStyleFrame = Instance.new("ScrollingFrame")
tagStyleFrame.Size, tagStyleFrame.Visible, tagStyleFrame.Parent, tagStyleFrame.ScrollBarThickness = UDim2.new(0.96, 0, 0, 130), false, TagsFrame, 4
createLayout(tagStyleFrame)

local tagStyles = {"Dark Premium", "Glassmorphism", "Cyberpunk", "Crimson Void", "Neon Toxic", "Royal Gold", "Holographic"}

PhSkin.Tap(tagStyleDropdownBtn, function()
    tagStyleFrame.Visible = not tagStyleFrame.Visible
    if tagStyleFrame.Visible then
        tagStyleFrame:ClearAllChildren(); createLayout(tagStyleFrame)
        for _, styleName in ipairs(tagStyles) do
            local btn = Instance.new("TextButton")
            btn.Size, btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.Parent = UDim2.new(1, 0, 0, 30), Theme.ItemHover, styleName, Theme.TextPrimary, tagStyleFrame
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

            PhSkin.Tap(btn, function()
                CurrentTagStyle = styleName
                for _, child in pairs(tagStyleDropdownBtn:GetChildren()) do
                    if child:IsA("TextLabel") and string.find(child.Text, "Tag Style:") then
                        child.Text = "🎨 Tag Style: " .. styleName
                    end
                end
                tagStyleFrame.Visible = false

                if Player.Character and Player.Character:FindFirstChild("Head") then
                    local txt = tagTextBox.Text ~= "" and tagTextBox.Text or "Phantom User"
                    CreatePremiumTag(Player.Character, txt, Player.Name)
                end
            end)
        end
    end
end)

local function attachTagOnSpawn(plr)
    plr.CharacterAdded:Connect(function(char)
        char:WaitForChild("Head", 10)
        task.wait(0.5)
        if GlobalTagsEnabled and CachedTags[tostring(plr.UserId)] then
            local tagInfo = CachedTags[tostring(plr.UserId)]
            if tagInfo and tagInfo.TagText and tagInfo.TagText ~= "" then
                CreatePremiumTag(char, tagInfo.TagText, plr.Name, tagInfo.TagAnim, tagInfo.TagStyle)
            end
        end
    end)
end

for _, p in pairs(game.Players:GetPlayers()) do attachTagOnSpawn(p) end
AddConnection(game.Players.PlayerAdded:Connect(attachTagOnSpawn))

local MyTagRespawnConnection = nil

local _myPremiumTagToggle
_myPremiumTagToggle = createToggleSwitch(TagsFrame, "🏷️ Enable My Premium Tag", "Turn your custom tag ON or OFF globally.", function(state)
    if state and (tagTextBox.Text == nil or tagTextBox.Text == "") then
        SendNotification("Please enter a tag first!", Theme.Red)
        task.defer(function() if _myPremiumTagToggle then _myPremiumTagToggle:SetState(false) end end)
        return
    end
    local httpRequest = getHttpRequest()
    if httpRequest then
        pcall(function()
            local text = state and tagTextBox.Text or ""

            local data = { TagText = text, DisplayName = Player.DisplayName, TagAnim = CurrentTagAnimation, TagStyle = CurrentTagStyle }
            httpRequest({
                Url = GLOBAL_TAGS_API .. "/" .. tostring(Player.UserId) .. ".json",
                Method = "PUT",
                Headers = {["Content-Type"] = "application/json"},
                Body = game:GetService("HttpService"):JSONEncode(data)
            })

            if state then
                SendNotification("Global Tag Enabled!", Theme.Green)
                if Player.Character then CreatePremiumTag(Player.Character, text, Player.Name) end

                if MyTagRespawnConnection then MyTagRespawnConnection:Disconnect() end
                MyTagRespawnConnection = AddConnection(Player.CharacterAdded:Connect(function(char)
                    task.wait(1)
                    if tagTextBox.Text ~= "" then
                        CreatePremiumTag(char, tagTextBox.Text, Player.Name, CurrentTagAnimation, CurrentTagStyle)
                    end
                end))
            else
                SendNotification("Global Tag Disabled!", Theme.Yellow)
                if MyTagRespawnConnection then MyTagRespawnConnection:Disconnect(); MyTagRespawnConnection = nil end
                if Player.Character and Player.Character:FindFirstChild("Head") then
                    local existing = Player.Character.Head:FindFirstChild("PhantomPremiumTag")
                    if existing then existing:Destroy() end
                end
            end
        end)
    end
end, false, true)

local function SyncGlobalTags()
    task.spawn(function()
        while GlobalTagsEnabled do
            local httpRequest = getHttpRequest()
            if httpRequest then
                pcall(function()
                    local response = httpRequest({
                        Url = GLOBAL_TAGS_API .. ".json?nocache=" .. tostring(tick()),
                        Method = "GET",
                        Headers = {
                            ["Cache-Control"] = "no-cache",
                            ["Pragma"] = "no-cache"
                        }
                    })

                    if response and response.StatusCode == 200 then
                        local data = game:GetService("HttpService"):JSONDecode(response.Body)
                        if data and type(data) == "table" then
                            CachedTags = data
                            for _, p in ipairs(game.Players:GetPlayers()) do
                                local tagInfo = CachedTags[tostring(p.UserId)]
                                if tagInfo and tagInfo.TagText and tagInfo.TagText ~= "" then
                                    CreatePremiumTag(p.Character, tagInfo.TagText, p.Name, tagInfo.TagAnim, tagInfo.TagStyle)
                                else
                                    if p.Character and p.Character:FindFirstChild("Head") then
                                        local existing = p.Character.Head:FindFirstChild("PhantomPremiumTag")
                                        if existing then existing:Destroy() end
                                    end
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(4)
        end

        for _, p in ipairs(game.Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("Head") then
                local existing = p.Character.Head:FindFirstChild("PhantomPremiumTag")
                if existing then existing:Destroy() end
            end
        end
    end)
end

do
    local _h2 = Instance.new("TextLabel")
    _h2.Text = "🌐  COMMUNITY"
    _h2.Size = UDim2.new(0.96, 0, 0, 24)
    _h2.BackgroundTransparency = 1
    _h2.TextColor3 = Theme.Accent
    _h2.Font = Enum.Font.GothamBold
    _h2.TextSize = 11
    _h2.TextXAlignment = Enum.TextXAlignment.Left
    _h2.Parent = TagsFrame
end
createToggleSwitch(TagsFrame, "👁️ Show Others' Tags", "See custom tags of other Phantom users.", function(state)
    GlobalTagsEnabled = state
    if state then
        SyncGlobalTags()
    end
end, false, false)

    createSectionHeader(PlayersFrame, "👁️  OBSERVE")
    spectating = false
    createToggleSwitch(PlayersFrame, "👀 Spectate Player", "Watch the selected player's perspective.", function(state) spectating = state; local cam = workspace.CurrentCamera; if state then task.spawn(function() while spectating and PhSkin.Inspect.get("👀 Spectate Player") do local st = PhSkin.Inspect.get("👀 Spectate Player"); if st and st.Character and st.Character:FindFirstChild("Humanoid") then cam.CameraSubject = st.Character.Humanoid end; task.wait(0.5) end end) else if Player.Character and Player.Character:FindFirstChild("Humanoid") then cam.CameraSubject = Player.Character.Humanoid end end end)

    followEnabled, followConn = false, nil
    do
        local _followToggle = nil
        _followToggle = createToggleSwitch(PlayersFrame, "🏃 Follow Player", "Continuously follow the selected player.", function(state)
            if state and not PhSkin.Inspect.get("🏃 Follow Player") then
                SendNotification("Tap the 👤 Select chip on this row first!", Theme.Red)
                task.defer(function() if _followToggle then _followToggle:SetState(false) end end)
                return
            end
            followEnabled = state
            if followConn then followConn:Disconnect(); followConn = nil end
            if state then
                followConn = AddConnection(RunService.Heartbeat:Connect(function()
                    if not followEnabled then return end
                    local ft = PhSkin.Inspect.get("🏃 Follow Player")
                    if ft and ft.Parent and ft.Character
                       and ft.Character:FindFirstChild("HumanoidRootPart") then
                        local char = Player.Character
                        local hum = char and char:FindFirstChild("Humanoid")
                        if hum then
                            hum:MoveTo(ft.Character.HumanoidRootPart.Position + Vector3.new(3, 0, 3))
                        end
                    elseif not ft or not ft:IsDescendantOf(game.Players) then
                        followEnabled = false
                        if followConn then followConn:Disconnect(); followConn = nil end
                        if _followToggle then _followToggle:SetState(false) end
                    end
                end))
                SendNotification("Following " .. PhSkin.Inspect.get("🏃 Follow Player").Name .. "!", Theme.Green)
            end
        end, false, true)
    end

    createButton(PlayersFrame, "🌐 View Profile (Copy URL)", "Copy the selected player's Roblox profile link.", Theme.Accent, function()
        local selectedPlayer = PhSkin.Inspect.get("🌐 View Profile (Copy URL)")
        if selectedPlayer then
            local url = "https://www.roblox.com/users/" .. selectedPlayer.UserId .. "/profile"
            if setclipboard then
                setclipboard(url)
                SendNotification("Profile URL Copied: " .. selectedPlayer.Name, Theme.Green)
            else
                SendNotification("Executor doesn't support clipboard!", Theme.Red)
            end
        else
            SendNotification("Select a player first!", Theme.Red)
        end
    end)

    createButton(PlayersFrame, "📋 Get Player Info", "Show display name, ID, team of selected player.", Theme.Yellow, function()
        local selectedPlayer = PhSkin.Inspect.get("📋 Get Player Info")
        if selectedPlayer then
            local teamName = "No Team"
            pcall(function() teamName = selectedPlayer.Team and selectedPlayer.Team.Name or "No Team" end)
            local info = string.format("%s | ID: %d | Team: %s", selectedPlayer.Name, selectedPlayer.UserId, teamName)
            SendNotification(info, Theme.Accent)
            if setclipboard then setclipboard(tostring(selectedPlayer.UserId)) end
        else
            SendNotification("Select a player first!", Theme.Red)
        end
    end)

    createSectionHeader(AFKFrame, "🛡️  AFK PROTECTION")

    afkScreenToggleBtn = createToggleSwitch(AFKFrame, "🌑 AFK Screen Mode", "Turns the screen black to save resources.", function(state) BlackScreen.Visible = state end)
    BlackScreen.ZIndex, CloseX.ZIndex = 5000, 5001; PhSkin.Tap(CloseX, function() if afkScreenToggleBtn then afkScreenToggleBtn:SetState(false) end; if render3DToggleBtn then render3DToggleBtn:SetState(false) end end)

    autoReconnectEnabled = false
    createToggleSwitch(AFKFrame, "🔄 Auto Reconnect", "Automatically rejoins if you get disconnected.", function(state) autoReconnectEnabled = state end)
    AddConnection(GuiService.ErrorMessageChanged:Connect(function() if autoReconnectEnabled then task.wait(5); TeleportService:Teleport(game.PlaceId, Player) end end))

    antiAfkOn = false
    createToggleSwitch(AFKFrame, "🛡️ Anti-Kick (20m)", "Prevents Roblox from kicking you for inactivity.", function(state) antiAfkOn = state; pcall(function() if getconnections then for _, c in pairs(getconnections(Player.Idled)) do if state then c:Disable() else c:Enable() end end end end) end)
    AddConnection(Player.Idled:Connect(function() if antiAfkOn then pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end) end end))

    spinOn, spinVelocity = false, nil
    createToggleSwitch(AFKFrame, "😵 Spin Bot (Anti-Kick)", "Spins your character to prevent AFK kicks.", function(state) spinOn = state; if state then local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if root then spinVelocity = Instance.new("BodyAngularVelocity"); spinVelocity.Name, spinVelocity.MaxTorque, spinVelocity.AngularVelocity, spinVelocity.Parent = "Phantom_Spin", Vector3.new(0, 9e9, 0), Vector3.new(0, 50, 0), root end else if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character.HumanoidRootPart:FindFirstChild("Phantom_Spin") then Player.Character.HumanoidRootPart.Phantom_Spin:Destroy() end end end)

    createSectionHeader(AFKFrame, "🤖  AUTOMATION")
    autoJumpOn = false
    createToggleSwitch(AFKFrame, "🐇 Auto Jump", "Automatically makes your character jump.", function(state) autoJumpOn = state; task.spawn(function() while autoJumpOn do if Player.Character and Player.Character:FindFirstChild("Humanoid") then Player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end; task.wait(2) end end) end)

    bunnyHopConn = nil
    createToggleSwitch(AFKFrame, "🐰 Bunny Hop", "Auto-jumps on landing for continuous movement.", function(state)
        if bunnyHopConn then bunnyHopConn:Disconnect(); bunnyHopConn = nil end
        if state then
            local _lastHop = 0
            bunnyHopConn = AddConnection(RunService.Heartbeat:Connect(function()
                local now = tick()
                if now - _lastHop < 0.3 then return end
                local char = Player.Character
                local hum = char and char:FindFirstChild("Humanoid")
                if hum and hum.FloorMaterial ~= Enum.Material.Air then
                    _lastHop = now
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end))
            SendNotification("Bunny Hop Enabled!", Theme.Green)
        else
            SendNotification("Bunny Hop Disabled!", Theme.Red)
        end
    end, false, true)

    autoWalkEnabled, autoWalkConn = false, nil
    createToggleSwitch(AFKFrame, "🚶 Auto Walk (AFK)", "Walks your character forward to avoid idle kicks.", function(state)
        autoWalkEnabled = state
        if autoWalkConn then autoWalkConn:Disconnect(); autoWalkConn = nil end
        if state then
            autoWalkConn = AddConnection(RunService.Heartbeat:Connect(function()
                if autoWalkEnabled then
                    local char = Player.Character
                    local hum = char and char:FindFirstChild("Humanoid")
                    if hum then hum:Move(Vector3.new(0, 0, -1), false) end
                end
            end))
            SendNotification("Auto Walk Enabled!", Theme.Green)
        else
            SendNotification("Auto Walk Disabled!", Theme.Red)
        end
    end, false, true)

    autoRejoinOnDeath, deathConn = false, nil
    do
        local _charWatchConn = nil
        createToggleSwitch(AFKFrame, "💀 Auto Rejoin on Death", "Automatically rejoins the server when you die.", function(state)
            autoRejoinOnDeath = state
            if deathConn then deathConn:Disconnect(); deathConn = nil end
            if _charWatchConn then _charWatchConn:Disconnect(); _charWatchConn = nil end
            if state then
                local function watchDeath(char)
                    if deathConn then deathConn:Disconnect(); deathConn = nil end
                    local hum = char:FindFirstChild("Humanoid") or char:WaitForChild("Humanoid", 5)
                    if hum then
                        deathConn = AddConnection(hum.Died:Connect(function()
                            if autoRejoinOnDeath then
                                task.wait(3)
                                saveSettings()
                                TeleportService:Teleport(game.PlaceId, Player)
                            end
                        end))
                    end
                end
                if Player.Character then watchDeath(Player.Character) end
                _charWatchConn = AddConnection(Player.CharacterAdded:Connect(watchDeath))
                SendNotification("Auto Rejoin on Death Enabled!", Theme.Green)
            else
                SendNotification("Auto Rejoin on Death Disabled!", Theme.Red)
            end
        end, false, true)
    end

    wanderEnabled, wanderConn = false, nil
    createToggleSwitch(AFKFrame, "🤖 Wander Bot (AFK)", "Randomly wanders around to simulate activity.", function(state)
        wanderEnabled = state
        if state then
            task.spawn(function()
                while wanderEnabled do
                    local char = Player.Character
                    local hum = char and char:FindFirstChild("Humanoid")
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if hum and root then
                        local angle = math.random() * 2 * math.pi
                        local dist = math.random(10, 30)
                        local target = root.Position + Vector3.new(math.cos(angle) * dist, 0, math.sin(angle) * dist)
                        hum:MoveTo(target)
                        local moved = false
                        local _mc = hum.MoveToFinished:Connect(function() moved = true end)
                        local _t0 = tick()
                        repeat task.wait(0.1) until moved or tick() - _t0 > 5 or not wanderEnabled
                        _mc:Disconnect()
                    end
                    task.wait(math.random(1, 3))
                end
            end)
            SendNotification("Wander Bot Enabled!", Theme.Green)
        else
            SendNotification("Wander Bot Disabled!", Theme.Red)
        end
    end, false, true)

    createSectionHeader(AFKFrame, "🌙  ANTI-AFK V2")
    createButton(AFKFrame, "🌙 Anti-AFK (Virtual Input)", "Simulates real mouse movement to bypass strict AFK detectors.", Theme.Accent, function() task.spawn(function() for i=1,5 do VirtualUser:Button1Down(Vector2.new(math.random(300,700),math.random(200,500)),workspace.CurrentCamera.CFrame); task.wait(0.05); VirtualUser:Button1Up(Vector2.new(math.random(300,700),math.random(200,500)),workspace.CurrentCamera.CFrame); task.wait(0.1) end end); SendNotification("Virtual Input Sent! (Anti-AFK)",Theme.Green) end)

    createSectionHeader(ServerFrame, "🔄  QUICK ACTIONS")
    createButton(ServerFrame, "🔁 Rejoin Server", "Reconnect to the same server instantly.", Theme.Yellow, function() saveSettings(); TeleportService:Teleport(game.PlaceId, Player) end)
    createButton(ServerFrame, "⏭️ Server Hop (Low Pop)", "Join a different server with fewer players.", Theme.Green, function() saveSettings(); local Http, TPS, _servers = game:GetService("HttpService"), game:GetService("TeleportService"), "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"; local function ListServers(cursor) return Http:JSONDecode(game:HttpGet(_servers .. ((cursor and "&cursor="..cursor) or ""))) end; local Server, Next; repeat local Servers = ListServers(Next); Server, Next = Servers.data[1], Servers.nextPageCursor until Server; if Server.playing < Server.maxPlayers then TPS:TeleportToPlaceInstance(game.PlaceId, Server.id, Player) else TPS:Teleport(game.PlaceId, Player) end end)
    createButton(ServerFrame, "📶 Server Hop (Low Ping)", "Join a server with the lowest ping available.", Theme.Accent, function() SendNotification("Searching for low ping server...", Theme.Accent); task.spawn(function() local Http = game:GetService("HttpService"); local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"; local success, result = pcall(function() return Http:JSONDecode(game:HttpGet(url)) end); if success and result and result.data then local best, lowest = nil, math.huge; for _, s in ipairs(result.data) do if s.id ~= game.JobId and s.playing < s.maxPlayers then local p = s.ping or math.huge; if p < lowest then lowest = p; best = s end end end; if best then SendNotification("Joining Best Ping Server!", Theme.Green); game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, best.id, Player) else SendNotification("No better server found.", Theme.Red) end end end) end)
    createButton(ServerFrame, "🔥 Server Hop (High Pop)", "Join a server that is almost full.", Theme.Red, function() SendNotification("Searching for high pop server...", Theme.Accent); task.spawn(function() local Http = game:GetService("HttpService"); local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Desc&limit=100"; local success, result = pcall(function() return Http:JSONDecode(game:HttpGet(url)) end); if success and result and result.data then for _, s in ipairs(result.data) do if s.id ~= game.JobId and s.playing < s.maxPlayers and s.playing > 0 then SendNotification("Joining High Population Server!", Theme.Green); game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, Player); return end end; SendNotification("No server found.", Theme.Red) end end) end)
    createButton(ServerFrame, "🎲 Server Hop (Random)", "Join a completely random active server.", Theme.Yellow, function() SendNotification("Finding random server...", Theme.Accent); task.spawn(function() local Http = game:GetService("HttpService"); local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"; local success, result = pcall(function() return Http:JSONDecode(game:HttpGet(url)) end); if success and result and result.data then local valid = {}; for _, s in ipairs(result.data) do if s.id ~= game.JobId and s.playing < s.maxPlayers then table.insert(valid, s) end end; if #valid > 0 then SendNotification("Joining Random Server!", Theme.Green); game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, valid[math.random(1, #valid)].id, Player) else SendNotification("No server found.", Theme.Red) end end end) end)

    createButton(ServerFrame, "🕰️ Server Hop (Oldest)", "Join the oldest running server by crawling all pages.", Color3.fromRGB(180, 130, 255), function()
        SendNotification("Crawling all server pages for oldest...", Theme.Accent)
        task.spawn(function()
            local Http = game:GetService("HttpService")
            local baseUrl = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
            local success, allServers = pcall(function()
                local servers = {}
                local cursor = nil
                local pages = 0
                repeat
                    local url = baseUrl .. (cursor and ("&cursor=" .. cursor) or "")
                    local ok, data = pcall(function() return Http:JSONDecode(game:HttpGet(url)) end)
                    if not ok or not data or not data.data then break end
                    for _, s in ipairs(data.data) do
                        if s.id ~= game.JobId and s.playing < s.maxPlayers then
                            table.insert(servers, s)
                        end
                    end
                    cursor = data.nextPageCursor
                    pages = pages + 1
                    if cursor then task.wait(0.35) end
                until not cursor or pages >= 6
                return servers
            end)
            if success and allServers and #allServers > 0 then
                local oldest = allServers[#allServers]
                SendNotification("Joining Oldest Server! (" .. (oldest.playing or 0) .. " players, " .. #allServers .. " scanned)", Theme.Green)
                TeleportService:TeleportToPlaceInstance(game.PlaceId, oldest.id, Player)
            else
                SendNotification("Could not find an older server.", Theme.Red)
            end
        end)
    end)

    createButton(ServerFrame, "🔗 Copy Game Link", "Copy the direct web link of this game.", Theme.Accent, function() if setclipboard then setclipboard("https://www.roblox.com/games/" .. tostring(game.PlaceId)); SendNotification("Game Link Copied!", Theme.Green) else SendNotification("Clipboard not supported!", Theme.Red) end end)

    local function createInfoLabel(parent, title, value)
        local container = Instance.new("Frame"); container.Size, container.BackgroundColor3, container.Parent = UDim2.new(0.96, 0, 0, 36), Theme.ContentBg, parent; Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6); AddStroke(container, Theme.Outline, 1)
        local titleLbl = Instance.new("TextLabel"); titleLbl.Size, titleLbl.Position, titleLbl.Text, titleLbl.TextColor3, titleLbl.TextXAlignment, titleLbl.Font, titleLbl.TextSize, titleLbl.BackgroundTransparency, titleLbl.Parent = UDim2.new(0.4, 0, 1, 0), UDim2.new(0.05, 0, 0, 0), title, Theme.TextSecondary, Enum.TextXAlignment.Left, Enum.Font.GothamMedium, 12, 1, container
        local valueLbl = Instance.new("TextLabel"); valueLbl.Size, valueLbl.Position, valueLbl.Text, valueLbl.TextColor3, valueLbl.TextXAlignment, valueLbl.Font, valueLbl.TextSize, valueLbl.BackgroundTransparency, valueLbl.Parent = UDim2.new(0.5, 0, 1, 0), UDim2.new(0.45, 0, 0, 0), value, Theme.TextPrimary, Enum.TextXAlignment.Right, Enum.Font.GothamBold, 12, 1, container; return valueLbl
    end

    createSectionHeader(InfoFrame, "📊  GAME STATS")
    gameNameLbl, runTimeLbl, playerCountLbl, userIdLbl, globalExecLbl = createInfoLabel(InfoFrame, "🎮 Game", "Loading..."), createInfoLabel(InfoFrame, "⏱️ Uptime", "00:00:00"), createInfoLabel(InfoFrame, "👥 Players", "0 / 0"), createInfoLabel(InfoFrame, "🆔 User ID", tostring(Player.UserId)), createInfoLabel(InfoFrame, "🌍 Global Executes", "Wait...")

    local userCount = getUserExecutionCount()
    sendWebhook(userCount)
    getGlobalExecutionsAsync(function(globalCount)
        if globalExecLbl and globalExecLbl.Parent then
            globalExecLbl.Text = globalCount
        end
    end)
    gameIdLbl, placeIdLbl = createInfoLabel(InfoFrame, "🆔 Game ID", tostring(game.GameId)), createInfoLabel(InfoFrame, "📍 Place ID", tostring(game.PlaceId))

    local myGen = _infoGeneration
    task.spawn(function()
        local gameName = "Unknown Game"
        pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)
        if myGen == _infoGeneration and gameNameLbl and gameNameLbl.Parent then
            gameNameLbl.Text = gameName
        end

        while infoLoopRunning and myGen == _infoGeneration and ScreenGui and ScreenGui.Parent do
            local elapsed = tick() - scriptStartTime
            local h = math.floor(elapsed / 3600)
            local m = math.floor((elapsed % 3600) / 60)
            local s = math.floor(elapsed % 60)
            if runTimeLbl and runTimeLbl.Parent then
                runTimeLbl.Text = string.format("%02d:%02d:%02d", h, m, s)
            end
            if playerCountLbl and playerCountLbl.Parent then
                pcall(function()
                    local cur = #game.Players:GetPlayers()
                    local mx  = game.Players.MaxPlayers
                    playerCountLbl.Text = tostring(cur) .. " / " .. tostring(mx)
                end)
            end
            task.wait(1)
        end
    end)

    createSectionHeader(InfoFrame, "🔴  CRASH LOG")

    _crashLogLabel = Instance.new("TextLabel")
    _crashLogLabel.Size               = UDim2.new(0.96, 0, 0, 22)
    _crashLogLabel.BackgroundTransparency = 1
    _crashLogLabel.TextColor3         = (_crashCount > 0) and Theme.Red or Theme.Green
    _crashLogLabel.Font               = Enum.Font.GothamBold
    _crashLogLabel.TextSize           = 12
    _crashLogLabel.TextXAlignment     = Enum.TextXAlignment.Left
    _crashLogLabel.Text               = (_crashCount > 0)
        and ("⚠️ " .. _crashCount .. " crash(es) recorded (all-time)")
        or  "✅ No crashes recorded"
    _crashLogLabel.Parent = InfoFrame

    local function refreshCrashLabels()
        for _, child in ipairs(InfoFrame:GetChildren()) do
            if child.Name == "PhCrashEntry" then child:Destroy() end
        end
        local total = #_crashHistory
        local start = math.max(1, total - 2)
        for i = total, start, -1 do
            local e = _crashHistory[i]
            local lbl = Instance.new("TextLabel")
            lbl.Name                   = "PhCrashEntry"
            lbl.Size                   = UDim2.new(0.96, 0, 0, 36)
            lbl.BackgroundColor3       = Theme.ContentBg
            lbl.BackgroundTransparency = 0
            lbl.TextColor3             = Theme.TextSecondary
            lbl.Font                   = Enum.Font.Gotham
            lbl.TextSize               = 10
            lbl.TextWrapped            = true
            lbl.TextXAlignment         = Enum.TextXAlignment.Left
            lbl.RichText               = false
            lbl.Text                   = string.format(
                "#%d  [%s]  %s\n%s",
                e.n or i, e.ts or "?", e.sr or "?",
                string.sub(e.er or "", 1, 80)
            )
            Instance.new("UIPadding", lbl).PaddingLeft = UDim.new(0, 6)
            Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)
            lbl.Parent = InfoFrame
        end
        if total == 0 then
            local nolbl = Instance.new("TextLabel")
            nolbl.Name                   = "PhCrashEntry"
            nolbl.Size                   = UDim2.new(0.96, 0, 0, 22)
            nolbl.BackgroundTransparency = 1
            nolbl.TextColor3             = Theme.TextSecondary
            nolbl.Font                   = Enum.Font.Gotham
            nolbl.TextSize               = 11
            nolbl.Text                   = "No crash history found."
            nolbl.Parent                 = InfoFrame
        end
    end
    refreshCrashLabels()

    local _resendLastTime = 0
    local RESEND_COOLDOWN = 60
    createButton(InfoFrame, "📤 Report Last Crash to Discord", "Manually re-send the most recent crash report to your webhook. (60s cooldown)", Theme.Red, function()
        if #_crashHistory == 0 then
            SendNotification("No crashes to report!", Theme.Yellow)
            return
        end
        local now = os.clock()
        local elapsed = now - _resendLastTime
        if elapsed < RESEND_COOLDOWN then
            local remaining = math.ceil(RESEND_COOLDOWN - elapsed)
            SendNotification("⏳ Cooldown! Wait " .. remaining .. "s before re-sending.", Theme.Yellow)
            return
        end
        _resendLastTime = now
        local e = _crashHistory[#_crashHistory]
        sendCrashReport(e.er, e.sr .. " (manual re-send)", e.cx)
        SendNotification("📤 Crash report sent to Discord!", Theme.Accent)
    end)

    createButton(InfoFrame, "🗑️ Clear Crash Log", "Delete the local crash history file.", Theme.Yellow, function()
        createConfirmation(InfoFrame, "⚠️ Delete all saved crash logs?", function()
            _crashHistory = {}
            _crashCount   = 0
            pcall(function() if isfile(_crashLogFile) then delfile(_crashLogFile) end end)
            if _crashLogLabel and _crashLogLabel.Parent then
                _crashLogLabel.Text      = "✅ No crashes recorded"
                _crashLogLabel.TextColor3 = Theme.Green
            end
            refreshCrashLabels()
            SendNotification("🗑️ Crash log cleared!", Theme.Green)
        end)
    end)

    createSectionHeader(SettingsFrame, "💡  FEEDBACK")
    feedbackLabel = Instance.new("TextLabel"); feedbackLabel.Text, feedbackLabel.Size, feedbackLabel.BackgroundTransparency, feedbackLabel.TextColor3, feedbackLabel.Font, feedbackLabel.TextSize, feedbackLabel.Parent = "💡 Suggestions / Feedback", UDim2.new(0.96, 0, 0, 20), 1, Theme.Accent, Enum.Font.GothamBold, 12, SettingsFrame
    feedbackBox = createTextBox(SettingsFrame, "✍️ Write idea here...", "Send your suggestions to the dev.", function() end)
    createButton(SettingsFrame, "📨 Send Feedback", "Submit the written feedback.", Theme.Green, function() if feedbackBox.Text ~= "" then sendFeedback(feedbackBox.Text); feedbackBox.Text = ""; SendNotification("Feedback Sent!", Theme.Green) else SendNotification("Cannot send empty feedback!", Theme.Red) end end)
    createSectionHeader(ServerFrame, "🔑  JOIN BY JOB ID")
    createButton(ServerFrame, "📋 Copy Job ID", "Copy server Job ID to clipboard.", Theme.Accent, function() if setclipboard then setclipboard(game.JobId); SendNotification("Job ID Copied!", Theme.Green) else SendNotification("Clipboard not supported!", Theme.Red) end end)
    jobIdBox = createTextBox(ServerFrame, "🎫 Enter Job ID to Join...", "Paste Job ID here to join server.", function() end)
    createButton(ServerFrame, "🚀 Join by Job ID", "Teleport to the specified server.", Theme.Green, function() local jId = jobIdBox.Text; if jId and jId ~= "" then TeleportService:TeleportToPlaceInstance(game.PlaceId, jId, Player) end end)

    createSectionHeader(ServerFrame, "🌐  SERVER BROWSER")
    local browserBtn = createButton(ServerFrame, "🌐 Browse Servers", "Find and join a specific public server.", Theme.Accent, function() end)

    local browserArrow = nil

    for _, child in pairs(browserBtn:GetChildren()) do
        if child:IsA("TextLabel") and child.Text == "›" then
            browserArrow = child
            browserArrow.Text = "▼"
        end
    end

    local browserListContainer = Instance.new("Frame")
    browserListContainer.Size = UDim2.new(1, 0, 0, 0)
    browserListContainer.BackgroundTransparency = 1
    browserListContainer.Visible = false
    browserListContainer.Parent = ServerFrame
    browserListContainer.ClipsDescendants = true

    local refreshBtn = createButton(browserListContainer, "🔄 Refresh Server List", "Reload the public servers with live data.", Theme.Yellow, function() end)

    refreshBtn.Parent.Position = UDim2.new(0.02, 0, 0, 0)

    local browserListFrame = Instance.new("ScrollingFrame")
    browserListFrame.Size = UDim2.new(0.96, 0, 0, 0)
    browserListFrame.Position = UDim2.new(0.02, 0, 0, 58)
    browserListFrame.Parent = browserListContainer
    browserListFrame.BackgroundTransparency = 1
    browserListFrame.ScrollBarThickness = 4
    browserListFrame.ScrollBarImageColor3 = Theme.Accent

    local browserLayout = Instance.new("UIListLayout", browserListFrame)
    browserLayout.SortOrder = Enum.SortOrder.LayoutOrder
    browserLayout.Padding = UDim.new(0, 6)

    browserLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        local contentHeight = browserLayout.AbsoluteContentSize.Y
        local frameHeight = math.clamp(contentHeight, 0, 260)
        browserListFrame.CanvasSize = UDim2.new(0, 0, 0, contentHeight)
        browserListFrame.Size = UDim2.new(0.96, 0, 0, frameHeight)
        browserListContainer.Size = UDim2.new(1, 0, 0, frameHeight + 64)
    end)

    local function fetchAndDisplayServers()
        for _, child in pairs(browserListFrame:GetChildren()) do
            if not child:IsA("UIListLayout") then child:Destroy() end
        end

        local loadingLbl = Instance.new("TextLabel")
        loadingLbl.Size = UDim2.new(1, 0, 0, 30)
        loadingLbl.BackgroundTransparency = 1
        loadingLbl.Text = "⏳ Fetching Server List..."
        loadingLbl.TextColor3 = Theme.TextSecondary
        loadingLbl.Font = Enum.Font.GothamMedium
        loadingLbl.TextSize = 11
        loadingLbl.Parent = browserListFrame

        task.spawn(function()
            local Http = game:GetService("HttpService")
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"

            local success, result = pcall(function()
                return Http:JSONDecode(game:HttpGet(url))
            end)

            if loadingLbl and loadingLbl.Parent then loadingLbl:Destroy() end

            if success and result and result.data then
                local serverCount = 0
                for _, server in ipairs(result.data) do
                    if server.id ~= game.JobId and server.playing < server.maxPlayers then
                        serverCount = serverCount + 1
                        local sBtn = Instance.new("TextButton")
                        sBtn.Size = UDim2.new(1, 0, 0, 48)
                        sBtn.BackgroundColor3 = Theme.ItemHover
                        sBtn.Text = ""
                        sBtn.AutoButtonColor = false
                        sBtn.Parent = browserListFrame
                        Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 6)
                        AddStroke(sBtn, Theme.Outline, 1)

                        local pCountLbl = Instance.new("TextLabel", sBtn)
                        pCountLbl.Size = UDim2.new(1, -60, 0, 20)
                        pCountLbl.Position = UDim2.new(0, 10, 0, 6)
                        pCountLbl.BackgroundTransparency = 1
                        pCountLbl.Text = "👥 Players: " .. tostring(server.playing) .. " / " .. tostring(server.maxPlayers)
                        pCountLbl.TextColor3 = Theme.TextPrimary
                        pCountLbl.Font = Enum.Font.GothamBold
                        pCountLbl.TextSize = 12
                        pCountLbl.TextXAlignment = Enum.TextXAlignment.Left

                        local sInfoLbl = Instance.new("TextLabel", sBtn)
                        sInfoLbl.Size = UDim2.new(1, -60, 0, 15)
                        sInfoLbl.Position = UDim2.new(0, 10, 0, 26)
                        sInfoLbl.BackgroundTransparency = 1
                        sInfoLbl.Text = "📶 Ping: " .. tostring(server.ping or "N/A") .. "ms  |  🎯 FPS: " .. tostring(server.fps or "N/A")
                        sInfoLbl.TextColor3 = Theme.TextSecondary
                        sInfoLbl.Font = Enum.Font.Gotham
                        sInfoLbl.TextSize = 10
                        sInfoLbl.TextXAlignment = Enum.TextXAlignment.Left

                        local joinBtn = Instance.new("TextButton", sBtn)
                        joinBtn.Size = UDim2.new(0, 50, 0, 28)
                        joinBtn.Position = UDim2.new(1, -58, 0.5, -14)
                        joinBtn.BackgroundColor3 = Theme.SidebarBg
                        joinBtn.Text = "JOIN"
                        joinBtn.TextColor3 = Theme.Green
                        joinBtn.Font = Enum.Font.GothamBold
                        joinBtn.TextSize = 10
                        Instance.new("UICorner", joinBtn).CornerRadius = UDim.new(0, 6)
                        AddStroke(joinBtn, Theme.Green, 1)

                        PhSkin.Tap(joinBtn, function()
                            SendNotification("Teleporting to server...", Theme.Accent)
                            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, server.id, Player)
                        end)

                        sBtn.MouseEnter:Connect(function()
                            game:GetService("TweenService"):Create(sBtn, TweenInfo.new(0.15), {BackgroundColor3 = Theme.SidebarBg}):Play()
                        end)
                        sBtn.MouseLeave:Connect(function()
                            game:GetService("TweenService"):Create(sBtn, TweenInfo.new(0.15), {BackgroundColor3 = Theme.ItemHover}):Play()
                        end)
                    end
                end

                if serverCount == 0 then
                    local emptyLbl = Instance.new("TextLabel")
                    emptyLbl.Size = UDim2.new(1, 0, 0, 30)
                    emptyLbl.BackgroundTransparency = 1
                    emptyLbl.Text = "🚫 No available servers found."
                    emptyLbl.TextColor3 = Theme.Yellow
                    emptyLbl.Font = Enum.Font.GothamMedium
                    emptyLbl.TextSize = 11
                    emptyLbl.Parent = browserListFrame
                end
            else
                local errLbl = Instance.new("TextLabel")
                errLbl.Size = UDim2.new(1, 0, 0, 30)
                errLbl.BackgroundTransparency = 1
                errLbl.Text = "❌ Failed to load servers."
                errLbl.TextColor3 = Theme.Red
                errLbl.Font = Enum.Font.GothamMedium
                errLbl.TextSize = 11
                errLbl.Parent = browserListFrame
            end
        end)
    end

    PhSkin.Tap(refreshBtn, function()
        SendNotification("Refreshing server list...", Theme.Accent)
        fetchAndDisplayServers()
    end)

    PhSkin.Tap(browserBtn, function()
        browserListContainer.Visible = not browserListContainer.Visible
        if browserListContainer.Visible then
            if browserArrow then browserArrow.Text = "▲" end
            fetchAndDisplayServers()
        else
            if browserArrow then browserArrow.Text = "▼" end
        end
    end)

    createSectionHeader(SettingsFrame, "🖱️  INTERFACE")
    createToggleSwitch(SettingsFrame, "🔒 Lock GUI Drag", "Prevent the HUD buttons from moving.", function(state) ToggleBtn.Draggable, QuickFlyBtn.Draggable, QuickNoclipBtn.Draggable, QuickSitBtn.Draggable, QuickVFlyBtn.Draggable, ChatBtn.Draggable, QuickDashBtn.Draggable, QuickFreezeBtn.Draggable = not state, not state, not state, not state, not state, not state, not state, not state end)

    createSectionHeader(SettingsFrame, "🔔  NOTIFICATIONS")
    do local _cnb=createTextBox(SettingsFrame,"✍️ Notification text...","Type a message and press the button below.",function()end); createButton(SettingsFrame,"🏷️ Custom Notification","Send yourself a custom toast notification.",Theme.Accent,function() if _cnb.Text~="" then SendNotification(_cnb.Text,Theme.Accent) else SendNotification("Type something first!",Theme.Red) end end) end

    createSectionHeader(SettingsFrame, "⚙️  SCRIPT CONTROL")
    createButton(SettingsFrame, "🔄 Reload Script", "Restart the script fresh.", Theme.Yellow, function() Cleanup(); task.wait(0.1); BuildInterface(true) end)
    createButton(SettingsFrame, "💀 Unload Script", "Remove the script UI entirely.", Theme.Red, Cleanup)
    createButton(SettingsFrame, "🗑️ Reset Config", "Delete saved settings and reset.", Theme.Red, function() createConfirmation(SettingsFrame, "⚠️ Are you sure? This will delete 'Settings.json' from 'Phantom' folder.", function() if isfile(FULL_PATH) then delfile(FULL_PATH) end; Settings.UIStyle = nil; Settings.CurrentTheme = "Phantom Ultimate 8.8"; Cleanup(); task.wait(0.1); BuildInterface(); SendNotification("Config Reset Successfully", Theme.Red) end) end)

    createSectionHeader(SettingsFrame, "⌨️  KEYBIND")
    local keyLabel = Instance.new("TextLabel"); keyLabel.Text, keyLabel.Size, keyLabel.TextColor3, keyLabel.BackgroundTransparency, keyLabel.Parent = "⌨️ Key: " .. Settings.MenuKey, UDim2.new(0.96, 0, 0, 30), Theme.TextPrimary, 1, SettingsFrame
    createButton(SettingsFrame, "⌨️ Change Keybind", "Cycle through available menu keys.", Theme.Accent, function() local keys = {"RightControl", "RightShift", "Insert", "F1"}; local current = table.find(keys, Settings.MenuKey) or 1; local nextKey = keys[current + 1] or keys[1]; Settings.MenuKey, keyLabel.Text = nextKey, "⌨️ Key: " .. nextKey; saveSettings() end)
    AddConnection(UserInputService.InputBegan:Connect(function(input, gpe) local _ok,_mk=pcall(function()return Enum.KeyCode[Settings.MenuKey]end); if not gpe and _ok and _mk and input.KeyCode == _mk then MainFrame.Visible = not MainFrame.Visible end end))

    watermarkLabel, watermarkEnabled = nil, false
    createSectionHeader(VisualsFrame, "🖥️  OVERLAYS")

    local dmgIndicatorEnabled = false
    local dmgConns = {}
    createToggleSwitch(VisualsFrame, "🩸 Damage Indicator", "Shows floating damage numbers when enemies take damage.", function(state)
        dmgIndicatorEnabled = state
        if not state then
            for _, conn in pairs(dmgConns) do conn:Disconnect() end
            table.clear(dmgConns)
        else
            local function hookDamage(player)
                if player == Player then return end
                local function onCharAdded(char)
                    local hum = char:WaitForChild("Humanoid", 5)
                    local head = char:WaitForChild("Head", 5)
                    if hum and head then
                        local lastHp = hum.Health
                        local conn = hum.HealthChanged:Connect(function(newHp)
                            if not dmgIndicatorEnabled then return end
                            if newHp < lastHp then
                                local dmg = math.floor(lastHp - newHp)
                                local bb = Instance.new("BillboardGui")
                                bb.Size = UDim2.new(0, 50, 0, 30)
                                bb.StudsOffset = Vector3.new(math.random(-2,2), math.random(1,3), 0)
                                bb.AlwaysOnTop = true
                                bb.Adornee = head
                                bb.Parent = workspace.CurrentCamera
                                local txt = Instance.new("TextLabel", bb)
                                txt.Size = UDim2.new(1,0,1,0)
                                txt.BackgroundTransparency = 1
                                txt.Text = "-" .. tostring(dmg)
                                txt.TextColor3 = Theme.Red
                                txt.Font = Enum.Font.GothamBlack
                                txt.TextSize = 18
                                txt.TextStrokeTransparency = 0

                                TweenService:Create(txt, TweenInfo.new(1, Enum.EasingStyle.Linear), {TextTransparency = 1, TextStrokeTransparency = 1, Position = UDim2.new(0,0,-1,0)}):Play()
                                task.delay(1, function() bb:Destroy() end)
                            end
                            lastHp = newHp
                        end)
                        table.insert(dmgConns, conn)
                    end
                end
                if player.Character then onCharAdded(player.Character) end
                table.insert(dmgConns, AddConnection(player.CharacterAdded:Connect(onCharAdded)))
            end
            for _, p in pairs(game.Players:GetPlayers()) do hookDamage(p) end
            table.insert(dmgConns, AddConnection(game.Players.PlayerAdded:Connect(hookDamage)))
        end
    end, false, true)

createButton(VisualsFrame, "🚫 Remove Screen Effects", "Deletes game-added GUI effects (Blind, Blood, Flashbangs).", Theme.Red, function()
        local count = 0
        for _, gui in pairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= GUI_NAME then
                gui.Enabled = false
                count = count + 1
            end
        end
        pcall(function() local b = Lighting:FindFirstChildOfClass("BlurEffect"); if b then b.Enabled = false end end)
        pcall(function() local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect"); if cc then cc.Enabled = false end end)
        SendNotification("Disabled " .. count .. " ScreenGuis & Effects!", Theme.Green)
    end)

    local pingOverlayEnabled, pingLabel = false, nil
    createToggleSwitch(VisualsFrame, "📶 Show Ping Overlay", "Displays your live server ping on screen.", function(state)
        pingOverlayEnabled = state
        if state then
            if not pingLabel or not pingLabel.Parent then
                pingLabel = Instance.new("TextLabel")
                pingLabel.Size = UDim2.new(0, 150, 0, 26)
                pingLabel.Position = UDim2.new(0, 8, 0, 40)
                pingLabel.BackgroundColor3 = Theme.MainBg
                pingLabel.BackgroundTransparency = 0.3
                pingLabel.TextColor3 = Theme.Accent
                pingLabel.Font = Enum.Font.GothamBold
                pingLabel.TextSize = 12
                pingLabel.ZIndex = 5000
                pingLabel.Text = "📶 Ping: Calculating..."
                pingLabel.Parent = ScreenGui
                Instance.new("UICorner", pingLabel).CornerRadius = UDim.new(0, 6)
                AddStroke(pingLabel, Theme.Accent, 1)
            end
            pingLabel.Visible = true
            task.spawn(function()
                while pingOverlayEnabled do
                    local ping = string.split(tostring(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString()), " ")[1]
                    if pingLabel then pingLabel.Text = "📶 Ping: " .. tostring(ping) .. "ms" end
                    task.wait(1)
                end
            end)
        else
            if pingLabel then pingLabel.Visible = false end
        end
    end, false, true)

    createToggleSwitch(VisualsFrame, "🏷️ FPS Watermark", "Display a Phantom watermark with live FPS counter.", function(state)
        watermarkEnabled = state
        if state then
            if not watermarkLabel or not watermarkLabel.Parent then
                watermarkLabel = Instance.new("TextLabel")
                watermarkLabel.Size = UDim2.new(0, 220, 0, 26)
                if Settings.WatermarkPos then
                    watermarkLabel.Position = UDim2.new(Settings.WatermarkPos.X, Settings.WatermarkPos.XOff, Settings.WatermarkPos.Y, Settings.WatermarkPos.YOff)
                else
                    watermarkLabel.Position = UDim2.new(0, 8, 0, 8)
                end
                watermarkLabel.BackgroundColor3 = Theme.MainBg
                watermarkLabel.BackgroundTransparency = 0.3
                watermarkLabel.TextColor3 = Theme.Accent
                watermarkLabel.Font = Enum.Font.GothamBold
                watermarkLabel.TextSize = 12
                watermarkLabel.Text = "✦ Phantom 9.2  |  "
                watermarkLabel.ZIndex = 5000
                watermarkLabel.TextXAlignment = Enum.TextXAlignment.Center
                watermarkLabel.Active = true
                watermarkLabel.Parent = ScreenGui
                Instance.new("UICorner", watermarkLabel).CornerRadius = UDim.new(0, 6)
                AddStroke(watermarkLabel, Theme.Accent, 1)

                local _wmDragging, _wmDragStart, _wmStartPos = false, nil, nil
                watermarkLabel.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        _wmDragging = true
                        _wmDragStart = input.Position
                        _wmStartPos = watermarkLabel.Position
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then _wmDragging = false end
                        end)
                    end
                end)
                AddConnection(UserInputService.InputChanged:Connect(function(input)
                    if _wmDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and watermarkLabel and watermarkLabel.Parent then
                        local delta = input.Position - _wmDragStart
                        watermarkLabel.Position = UDim2.new(_wmStartPos.X.Scale, _wmStartPos.X.Offset + delta.X, _wmStartPos.Y.Scale, _wmStartPos.Y.Offset + delta.Y)
                    end
                end))
                AddConnection(UserInputService.InputEnded:Connect(function(input)
                    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and watermarkLabel and watermarkLabel.Parent then
                        if _wmDragging then
                            _wmDragging = false
                            Settings.WatermarkPos = {X = watermarkLabel.Position.X.Scale, XOff = watermarkLabel.Position.X.Offset, Y = watermarkLabel.Position.Y.Scale, YOff = watermarkLabel.Position.Y.Offset}
                            saveSettings()
                        end
                    end
                end))
            else
                watermarkLabel.Visible = true
            end
            task.spawn(function()
                local _frameTimes, _wmAcc = {}, 0
                local _wConn = RunService.RenderStepped:Connect(function(dt)
                    table.insert(_frameTimes, dt)
                    if #_frameTimes > 30 then table.remove(_frameTimes, 1) end
                    _wmAcc = _wmAcc + dt
                    if _wmAcc >= 0.25 and #_frameTimes >= 5 and watermarkLabel and watermarkLabel.Parent then
                        _wmAcc = 0
                        local total = 0
                        for _, v in ipairs(_frameTimes) do total = total + v end
                        local fps = math.floor(#_frameTimes / total)
                        local fpsColor = fps >= 55 and "🟢" or fps >= 30 and "🟡" or "🔴"
                        watermarkLabel.Text = "✦ Phantom 9.2  |  " .. fpsColor .. " " .. fps .. " FPS"
                    end
                end)
                repeat task.wait(0.3) until not watermarkEnabled or not watermarkLabel or not watermarkLabel.Parent
                _wConn:Disconnect()
            end)
            SendNotification("Watermark Enabled! (Drag to reposition)", Theme.Green)
        else
            if watermarkLabel then watermarkLabel.Visible = false end
            SendNotification("Watermark Disabled!", Theme.Red)
        end
    end, false, true)

    crosshairFrame, crosshairEnabled = nil, false
    createToggleSwitch(VisualsFrame, "🎯 Custom Crosshair", "Overlay a precision crosshair on screen.", function(state)
        crosshairEnabled = state
        if state then
            if not crosshairFrame or not crosshairFrame.Parent then
                crosshairFrame = Instance.new("Frame")
                crosshairFrame.Size = UDim2.new(0, 24, 0, 24)
                crosshairFrame.AnchorPoint = Vector2.new(0.5, 0.5)
                crosshairFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
                crosshairFrame.BackgroundTransparency = 1
                crosshairFrame.ZIndex = 9999
                crosshairFrame.Parent = ScreenGui

                local function makeLine(w, h, ax, ay, px, py)
                    local l = Instance.new("Frame")
                    l.Size = UDim2.new(0, w, 0, h)
                    l.AnchorPoint = Vector2.new(ax, ay)
                    l.Position = UDim2.new(px, 0, py, 0)
                    l.BackgroundColor3 = Theme.Accent
                    l.BorderSizePixel = 0
                    l.ZIndex = 10000
                    l.Parent = crosshairFrame
                end
                makeLine(2, 10, 0.5, 0, 0.5, 0)
                makeLine(2, 10, 0.5, 1, 0.5, 1)
                makeLine(10, 2, 0, 0.5, 0, 0.5)
                makeLine(10, 2, 1, 0.5, 1, 0.5)

                local dot = Instance.new("Frame")
                dot.Size = UDim2.new(0, 3, 0, 3)
                dot.AnchorPoint = Vector2.new(0.5, 0.5)
                dot.Position = UDim2.new(0.5, 0, 0.5, 0)
                dot.BackgroundColor3 = Theme.Red
                dot.BorderSizePixel = 0
                dot.ZIndex = 10001
                Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                dot.Parent = crosshairFrame
            else
                crosshairFrame.Visible = true
            end
            SendNotification("Crosshair Enabled!", Theme.Green)
        else
            if crosshairFrame then crosshairFrame.Visible = false end
            SendNotification("Crosshair Disabled!", Theme.Red)
        end
    end, false, true)
    PhSkin.Tap(ToggleBtn, function() MainFrame.Visible = not MainFrame.Visible end)

    createSectionHeader(VisualsFrame, "✨  TRAIL & EFFECTS")
    createToggleSwitch(VisualsFrame, "✨ Player Trail", "Leaves a colorful fading trail behind your character.", function(state) V6S.trailEnabled=state; if V6S.trailConn then V6S.trailConn:Disconnect(); V6S.trailConn=nil end; for _,p in pairs(V6S.trailParts) do pcall(function()p:Destroy()end) end; V6S.trailParts={}; if state then local h=0; V6S.trailConn=AddConnection(RunService.Heartbeat:Connect(function() local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if root then h=(h+0.02)%1; local p=Instance.new("Part"); p.Size,p.CFrame,p.Anchored,p.CanCollide,p.Material,p.Color,p.CastShadow,p.Parent=Vector3.new(0.4,0.4,0.4),root.CFrame,true,false,Enum.Material.Neon,Color3.fromHSV(h,1,1),false,workspace; table.insert(V6S.trailParts,p); TweenService:Create(p,TweenInfo.new(0.6,Enum.EasingStyle.Linear),{Transparency=1,Size=Vector3.new(0.1,0.1,0.1)}):Play(); task.delay(0.65,function()pcall(function()p:Destroy()end)end); if #V6S.trailParts>80 then local o=table.remove(V6S.trailParts,1); pcall(function()o:Destroy()end) end end end)); SendNotification("Player Trail Enabled!",Theme.Green) else SendNotification("Player Trail Disabled!",Theme.Red) end end, false, true)

    createSectionHeader(VisualsFrame, "💡  GLOW")
    createToggleSwitch(VisualsFrame, "💡 Character Glow", "Adds a bright point light to your character for a glow effect.", function(state) V6S.glowEnabled=state; local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if state then if root then local gl=root:FindFirstChild("Phantom_Glow") or Instance.new("PointLight"); gl.Name,gl.Brightness,gl.Range,gl.Color,gl.Parent="Phantom_Glow",5,20,Theme.Accent,root; V6S.glowPart=gl end; SendNotification("Character Glow Enabled!",Theme.Green) else if V6S.glowPart then pcall(function()V6S.glowPart:Destroy()end); V6S.glowPart=nil end; SendNotification("Character Glow Disabled!",Theme.Red) end end, false, true)

    createSectionHeader(VisualsFrame, "🎨  BODY COLOR")
    createSlider(VisualsFrame, "🔴 Body Color R", "Red component of character body color (0-255).", 0, 255, 255, function(val) V6S.bodyColorR=val end)
    createSlider(VisualsFrame, "🟢 Body Color G", "Green component of character body color (0-255).", 0, 255, 255, function(val) V6S.bodyColorG=val end)
    createSlider(VisualsFrame, "🔵 Body Color B", "Blue component of character body color (0-255).", 0, 255, 255, function(val) V6S.bodyColorB=val end)
    createButton(VisualsFrame, "🎨 Apply Body Color", "Apply the selected RGB color to your entire character.", Theme.Accent, function() local char=Player.Character; if char then local col=Color3.fromRGB(V6S.bodyColorR,V6S.bodyColorG,V6S.bodyColorB); for _,p in pairs(char:GetDescendants()) do if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then pcall(function()p.Color=col end) end end; SendNotification("Body Color Applied!",Theme.Green) end end)
    createButton(VisualsFrame, "🔄 Reset Body Color", "Restore your character's original colors.", Theme.Red, function() local char=Player.Character; if char then for _,p in pairs(char:GetDescendants()) do if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then pcall(function()p.Color=Color3.fromRGB(255,220,177)end) end end; SendNotification("Body Color Reset!",Theme.Green) end end)

    createSectionHeader(VisualsFrame, "🏷️  NAME SPOOF")
    do
        local nameSpoofBox = createTextBox(VisualsFrame, "✍️ Enter display name...", "Spoofed name shown only to you locally.", function() end)
        createToggleSwitch(VisualsFrame, "🏷️ Name Spoof (Local)", "Shows a custom name above your head locally.", function(state) V6S.nameSpoofEnabled=state; local char=Player.Character; local head=char and char:FindFirstChild("Head"); if state then if head then local ex=head:FindFirstChild("Phantom_NameSpoof"); if ex then ex:Destroy() end; local bb=Instance.new("BillboardGui"); bb.Name,bb.Size,bb.StudsOffset,bb.AlwaysOnTop,bb.Adornee,bb.Parent="Phantom_NameSpoof",UDim2.new(0,120,0,28),Vector3.new(0,2.5,0),true,head,head; local lbl=Instance.new("TextLabel",bb); lbl.Size,lbl.BackgroundTransparency,lbl.Text,lbl.TextColor3,lbl.Font,lbl.TextSize=UDim2.new(1,0,1,0),1,(nameSpoofBox.Text~="" and nameSpoofBox.Text) or Player.DisplayName,Theme.Accent,Enum.Font.GothamBold,13; V6S.nameSpoofBillboard=bb end; SendNotification("Name Spoof ON!",Theme.Green) else if V6S.nameSpoofBillboard then pcall(function()V6S.nameSpoofBillboard:Destroy()end); V6S.nameSpoofBillboard=nil end; SendNotification("Name Spoof OFF!",Theme.Red) end end, false, true)
    end

    createSectionHeader(VisualsFrame, "📷  CAMERA EFFECTS")
    createToggleSwitch(VisualsFrame, "📷 Camera Shake", "Adds a continuous camera shake effect.", function(state) V6S.cameraShakeEnabled=state; if V6S.cameraShakeConn then V6S.cameraShakeConn:Disconnect(); V6S.cameraShakeConn=nil end; if state then V6S.cameraShakeConn=AddConnection(RunService.RenderStepped:Connect(function() if not V6S.cameraShakeEnabled then return end; local cam=workspace.CurrentCamera; local s=0.06; cam.CFrame=cam.CFrame*CFrame.Angles(math.rad(math.random(-100,100)*s),math.rad(math.random(-100,100)*s),0) end)); SendNotification("Camera Shake Enabled!",Theme.Green) else SendNotification("Camera Shake Disabled!",Theme.Red) end end, false, true)

    createToggleSwitch(VisualsFrame, "👁️ First Person Lock", "Locks the camera to first-person perspective.", function(state) V6S.firstPersonLocked=state; if V6S.firstPersonConn then V6S.firstPersonConn:Disconnect(); V6S.firstPersonConn=nil end; if state then V6S.firstPersonConn=AddConnection(RunService.RenderStepped:Connect(function() if V6S.firstPersonLocked then Player.CameraMaxZoomDistance=0.5; Player.CameraMinZoomDistance=0.5 end end)); SendNotification("First Person Lock ON!",Theme.Green) else Player.CameraMaxZoomDistance=customZoomValue or _G.OriginalMaxZoom or 128; Player.CameraMinZoomDistance=0.5; SendNotification("First Person Lock OFF!",Theme.Red) end end, false, true)

    createToggleSwitch(VisualsFrame, "🌀 Spin Camera", "Continuously rotates your camera around your character.", function(state) V6S.spinCameraEnabled=state; if V6S.spinCameraConn then V6S.spinCameraConn:Disconnect(); V6S.spinCameraConn=nil end; if state then local _a=0; V6S.spinCameraConn=AddConnection(RunService.RenderStepped:Connect(function() if not V6S.spinCameraEnabled then return end; local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if root then _a=(_a+1.2)%360; local r=math.rad(_a); local cp=root.Position+Vector3.new(math.cos(r)*12,4,math.sin(r)*12); workspace.CurrentCamera.CFrame=CFrame.new(cp,root.Position) end end)); SendNotification("Spin Camera Enabled!",Theme.Green) else SendNotification("Spin Camera Disabled!",Theme.Red) end end, false, true)

    createSectionHeader(VisualsFrame, "🗺️  MINIMAP RADAR")
    createToggleSwitch(VisualsFrame, "🗺️ Minimap Radar", "Displays a small radar showing nearby players on screen.", function(state)
        V6S.minimapEnabled=state; if V6S.minimapConn then V6S.minimapConn:Disconnect(); V6S.minimapConn=nil end; if V6S.minimapFrame then V6S.minimapFrame:Destroy(); V6S.minimapFrame=nil end
        if state then
            local mf=Instance.new("Frame"); mf.Size,mf.Position,mf.BackgroundColor3,mf.BackgroundTransparency,mf.ZIndex,mf.Active,mf.Draggable,mf.Parent=UDim2.new(0,120,0,120),UDim2.new(1,-135,1,-140),Theme.MainBg,0.2,6000,true,true,ScreenGui; Instance.new("UICorner",mf).CornerRadius=UDim.new(1,0); AddStroke(mf,Theme.Accent,1.5); V6S.minimapFrame=mf
            local ml=Instance.new("TextLabel",mf); ml.Size,ml.BackgroundTransparency,ml.Text,ml.TextColor3,ml.Font,ml.TextSize,ml.ZIndex=UDim2.new(1,0,0,14),1,"📡 RADAR",Theme.Accent,Enum.Font.GothamBold,9,6001
            local sd=Instance.new("Frame",mf); sd.Size,sd.AnchorPoint,sd.Position,sd.BackgroundColor3,sd.BorderSizePixel,sd.ZIndex=UDim2.new(0,7,0,7),Vector2.new(0.5,0.5),UDim2.new(0.5,0,0.5,0),Theme.Green,0,6002; Instance.new("UICorner",sd).CornerRadius=UDim.new(1,0)
            local dots={}
            V6S.minimapConn=AddConnection(RunService.Heartbeat:Connect(function(dt)
                if not V6S.minimapEnabled then return end; V6S._mmAcc=(V6S._mmAcc or 0)+dt; if V6S._mmAcc<0.05 then return end; V6S._mmAcc=0; local myRoot=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if not myRoot then return end; local myPos=myRoot.Position
                for _,p in pairs(game.Players:GetPlayers()) do if p~=Player then local pRoot=p.Character and p.Character:FindFirstChild("HumanoidRootPart"); if pRoot then local rel=pRoot.Position-myPos; local nx,nz=math.clamp(rel.X/100,-1,1),math.clamp(rel.Z/100,-1,1); local dot=dots[p.Name]; if not dot or not dot.Parent then dot=Instance.new("Frame",mf); dot.Size,dot.AnchorPoint,dot.BackgroundColor3,dot.BorderSizePixel,dot.ZIndex=UDim2.new(0,5,0,5),Vector2.new(0.5,0.5),Theme.Red,0,6002; Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0); dots[p.Name]=dot end; dot.Position=UDim2.new(0.5+nx*0.42,0,0.5+nz*0.42,0) else if dots[p.Name] then dots[p.Name]:Destroy(); dots[p.Name]=nil end end end end
            end))
            AddConnection(game.Players.PlayerRemoving:Connect(function(p)
                if dots and dots[p.Name] then pcall(function() dots[p.Name]:Destroy() end); dots[p.Name] = nil end
            end))
            SendNotification("Minimap Radar Enabled! (Drag to move)",Theme.Green)
        else SendNotification("Minimap Radar Disabled!",Theme.Red) end
    end, false, true)

    createSectionHeader(VisualsFrame, "📋  PLAYER LIST OVERLAY")
    createToggleSwitch(VisualsFrame, "📋 Player List Overlay", "Shows a compact on-screen list of all players.", function(state)
        V6S.playerListOverlayEnabled=state; if V6S.playerListConn then V6S.playerListConn:Disconnect(); V6S.playerListConn=nil end; if V6S.playerListFrame then V6S.playerListFrame:Destroy(); V6S.playerListFrame=nil end
        if state then
            local plf=Instance.new("Frame"); plf.Size,plf.AutomaticSize,plf.Position,plf.BackgroundColor3,plf.BackgroundTransparency,plf.ZIndex,plf.Active,plf.Draggable,plf.Parent=UDim2.new(0,160,0,20),Enum.AutomaticSize.Y,UDim2.new(0,8,0.15,0),Theme.MainBg,0.25,5500,true,true,ScreenGui; Instance.new("UICorner",plf).CornerRadius=UDim.new(0,6); AddStroke(plf,Theme.Accent,1); createLayout(plf); V6S.playerListFrame=plf
            local function _rfl() for _,ch in pairs(plf:GetChildren()) do if not ch:IsA("UIListLayout") then ch:Destroy() end end; local hdr=Instance.new("TextLabel",plf); hdr.Size,hdr.BackgroundTransparency,hdr.Text,hdr.TextColor3,hdr.Font,hdr.TextSize,hdr.ZIndex=UDim2.new(1,0,0,18),1,"👥 Players ("..#game.Players:GetPlayers()..")",Theme.Accent,Enum.Font.GothamBold,10,5501; for _,p in pairs(game.Players:GetPlayers()) do local row=Instance.new("TextLabel",plf); row.Size,row.BackgroundTransparency,row.Text,row.TextColor3,row.Font,row.TextSize,row.TextXAlignment,row.ZIndex=UDim2.new(1,0,0,15),1,(p==Player and "▶ " or "  ")..p.DisplayName,p==Player and Theme.Green or Theme.TextPrimary,Enum.Font.Gotham,10,Enum.TextXAlignment.Left,5501; Instance.new("UIPadding",row).PaddingLeft=UDim.new(0,6) end end
            _rfl(); local _plAcc=0; V6S.playerListConn=AddConnection(RunService.Heartbeat:Connect(function(dt) _plAcc=_plAcc+dt; if _plAcc>=2 then _plAcc=0; pcall(_rfl) end end))
            SendNotification("Player List Overlay Enabled!",Theme.Green)
        else SendNotification("Player List Overlay Disabled!",Theme.Red) end
    end, false, true)

    createSectionHeader(VisualsFrame, "🎭  ANIMATION")
    do local _ab=createTextBox(VisualsFrame,"✍️ Animation ID (e.g. 616010382)...","Enter a Roblox Animation asset ID.",function()end); createButton(VisualsFrame,"🎭 Play Animation (Local)","Plays the entered animation ID on your character.",Theme.Accent,function() local id=_ab.Text; if id and id~="" then local char=Player.Character; local hum=char and char:FindFirstChildOfClass("Humanoid"); if hum then local anim=Instance.new("Animation"); anim.AnimationId="rbxassetid://"..id; local animator=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum); pcall(function()local t=animator:LoadAnimation(anim);t:Play();SendNotification("Playing Animation: "..id,Theme.Green)end) end else SendNotification("Enter an Animation ID first!",Theme.Red) end end); createButton(VisualsFrame,"⏹️ Stop All Animations","Stops all currently playing local animations.",Theme.Red,function() local hum=Player.Character and Player.Character:FindFirstChildOfClass("Humanoid"); if hum then local an=hum:FindFirstChildOfClass("Animator"); if an then for _,t in pairs(an:GetPlayingAnimationTracks()) do t:Stop() end end end; SendNotification("All Animations Stopped!",Theme.Red) end) end

    createSectionHeader(MovementFrame, "🎬  MOVEMENT RECORDER")
    createToggleSwitch(MovementFrame, "🎬 Record Movement", "Records your character's position every frame.", function(state) V6S.recordingEnabled=state; if state then V6S.recordedFrames={}; SendNotification("Recording Started! Move around...",Theme.Red) else SendNotification("Recording Stopped! "..#V6S.recordedFrames.." frames saved.",Theme.Green) end end, false, true)
    local _recRunning=true; AddConnection({Connected=true,Disconnect=function() _recRunning=false end}); task.spawn(function() while _recRunning do task.wait(0.05); if V6S.recordingEnabled then local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if root then table.insert(V6S.recordedFrames,root.CFrame); if #V6S.recordedFrames>1200 then table.remove(V6S.recordedFrames,1) end end end end end)
    createButton(MovementFrame, "▶️ Replay Recorded Path", "Replays your recorded movement path using walking animation.", Theme.Green, function()
        if #V6S.recordedFrames<2 then SendNotification("No recording found! Record first.",Theme.Red); return end
        if V6S.isReplaying then SendNotification("Already replaying!",Theme.Yellow); return end
        V6S.isReplaying=true
        local waypoints={}
        for i=1,#V6S.recordedFrames,5 do table.insert(waypoints,V6S.recordedFrames[i]) end
        SendNotification("Replaying "..#waypoints.." waypoints...",Theme.Accent)
        task.spawn(function()
            for _,cf in ipairs(waypoints) do
                if not V6S.isReplaying then break end
                local char=Player.Character; local hum=char and char:FindFirstChild("Humanoid")
                if hum then
                    hum:MoveTo(cf.Position)
                    local done=false; local conn=hum.MoveToFinished:Connect(function() done=true end)
                    local t0=tick(); repeat task.wait(0.05) until done or tick()-t0>3 or not V6S.isReplaying
                    conn:Disconnect()
                end
            end
            V6S.isReplaying=false; SendNotification("Replay Finished!",Theme.Green)
        end)
    end)
    createButton(MovementFrame, "⏹️ Stop Replay", "Stops the currently playing movement replay.", Theme.Red, function() V6S.isReplaying=false; SendNotification("Replay Stopped!",Theme.Red) end)
    createButton(MovementFrame, "🗑️ Clear Recording", "Deletes the saved movement recording.", Theme.Red, function() V6S.recordedFrames={}; SendNotification("Recording Cleared!",Theme.Red) end)

createSectionHeader(MovementFrame, "📍  COORDINATE TELEPORT")
    do
        local _coordBox = createTextBox(MovementFrame, "X, Y, Z  (e.g. 100, 10, 200)", "Paste or type coordinates separated by commas.", function() end)
        createButton(MovementFrame, "📍 Teleport to Coordinates", "Paste or type X, Y, Z and teleport instantly.", Theme.Accent, function()
            local txt = _coordBox.Text:gsub("%s+", "")
            local parts = {}
            for v in txt:gmatch("[^,]+") do table.insert(parts, tonumber(v)) end
            local x, y, z = parts[1], parts[2], parts[3]
            if x and y and z then
                local char = Player.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    _G.Phantom_TpBypass = tick() + 0.75; pcall(function() char:SetPrimaryPartCFrame(CFrame.new(x, y, z)) end)
                    SendNotification(string.format("Teleported to (%.1f, %.1f, %.1f)!", x, y, z), Theme.Green)
                end
            else
                SendNotification("Enter valid coordinates: X, Y, Z", Theme.Red)
            end
        end)
        createButton(MovementFrame, "📋 Copy Current Position", "Copy your current XYZ position to clipboard.", Theme.Accent, function()
            local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local p = root.Position
                local str = string.format("%.2f, %.2f, %.2f", p.X, p.Y, p.Z)
                if setclipboard then setclipboard(str); SendNotification("Position Copied: " .. str, Theme.Green)
                else SendNotification("X:"..string.format("%.1f",p.X).." Y:"..string.format("%.1f",p.Y).." Z:"..string.format("%.1f",p.Z), Theme.Accent) end
            end
        end)
    end

    createSectionHeader(UtilityFrame, "🧲  ITEM MAGNET")
    do
        local _magnetConn = nil
        local _magnetRange = 30

        createToggleSwitch(UtilityFrame, "🧲 Item Magnet", "Pull all nearby loose Tools toward you automatically.", function(state)
            if _magnetConn then _magnetConn:Disconnect(); _magnetConn = nil end
            if state then
                _magnetConn = AddConnection(RunService.Heartbeat:Connect(function()
                    local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                    if not root then return end
                    for _, v in pairs(workspace:GetChildren()) do
                        if v:IsA("Tool") then
                            local handle = v:FindFirstChild("Handle")
                            if handle then
                                local dist = (handle.Position - root.Position).Magnitude
                                if dist < _magnetRange then
                                    handle.Position = handle.Position + (root.Position - handle.Position) * 0.12
                                end
                            end
                        end
                    end
                end))
                SendNotification("Item Magnet Enabled!", Theme.Green)
            else
                SendNotification("Item Magnet Disabled!", Theme.Red)
            end
        end, false, true)

        createSlider(UtilityFrame, "🧲 Magnet Range", "How far the magnet pulls items (studs).", 5, 150, 30, function(val)
            _magnetRange = val
        end)
    end

    createSectionHeader(MovementFrame, "🚀  JUMP PAD")
    createButton(MovementFrame, "🚀 Jump Pad (Launch Up)", "Instantly launches your character upward.", Theme.Yellow, function() local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if root then pcall(function()root.AssemblyLinearVelocity=Vector3.new(0,120,0)end); SendNotification("Launched!",Theme.Green) end end)

    createSectionHeader(MovementFrame, "🏃  AUTO SPRINT")
    createToggleSwitch(MovementFrame, "🏃 Auto Sprint", "Automatically sprints at all times. Works in most games.", function(state) V6S.autoSprintEnabled=state; if V6S.autoSprintConn then V6S.autoSprintConn:Disconnect(); V6S.autoSprintConn=nil end; if state then V6S.autoSprintConn=AddConnection(RunService.Heartbeat:Connect(function() if not V6S.autoSprintEnabled then return end; local hum=Player.Character and Player.Character:FindFirstChild("Humanoid"); if hum and hum.MoveDirection.Magnitude>0 then hum.WalkSpeed=math.max(hum.WalkSpeed,(Settings["💨 Speed Value"] or _G.DefaultWalkSpeed or 16)*1.6) end end)); SendNotification("Auto Sprint Enabled!",Theme.Green) else local _h=Player.Character and Player.Character:FindFirstChild("Humanoid"); if _h then _h.WalkSpeed=Settings["💨 Speed Value"] or _G.DefaultWalkSpeed or 16 end; SendNotification("Auto Sprint Disabled!",Theme.Red) end end, false, true)

    createSectionHeader(MovementFrame, "🚶  TELEPORT TO SPAWN")
    createButton(MovementFrame, "🗺️ Teleport to Spawn", "Teleports you back to the game's spawn location.", Theme.Yellow, function() local sp=workspace:FindFirstChild("SpawnLocation") or workspace:FindFirstChildOfClass("SpawnLocation"); if not sp then for _,v in pairs(workspace:GetDescendants()) do if v:IsA("SpawnLocation") then sp=v; break end end end; local char=Player.Character; if char and sp then _G.Phantom_TpBypass=tick()+0.75; pcall(function()char:SetPrimaryPartCFrame(sp.CFrame+Vector3.new(0,3,0))end); SendNotification("Teleported to Spawn!",Theme.Green) else SendNotification("No SpawnLocation found!",Theme.Red) end end)

    createSectionHeader(UtilityFrame, "🤖  AUTO COLLECT")
    createToggleSwitch(UtilityFrame, "🤖 Auto Collect Parts", "Automatically touches/collects nearby parts and tools.", function(state) V6S.autoCollectEnabled=state; if V6S.autoCollectConn then V6S.autoCollectConn:Disconnect(); V6S.autoCollectConn=nil end; if state then V6S.autoCollectConn=AddConnection(RunService.Heartbeat:Connect(function() if not V6S.autoCollectEnabled then return end; local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart"); if root then for _,v in pairs(workspace:GetChildren()) do if (v:IsA("Tool") or v:IsA("Part")) and v:FindFirstChild("ClickDetector") then local vp=v:IsA("BasePart") and v.Position or (v.PrimaryPart and v.PrimaryPart.Position); if vp and (root.Position-vp).Magnitude<15 then pcall(function() local cd=v:FindFirstChildOfClass("ClickDetector"); if cd then fireclickdetector(cd) end end) end end end end end)); SendNotification("Auto Collect Enabled! (Range: 15 studs)",Theme.Green) else SendNotification("Auto Collect Disabled!",Theme.Red) end end, false, true)

    createSectionHeader(PlayersFrame, "🌀  ORBIT")
    createToggleSwitch(PlayersFrame, "🌀 Orbit Player", "Continuously orbits around the selected player.", function(state) V6S.orbitEnabled=state; if V6S.orbitConn then V6S.orbitConn:Disconnect(); V6S.orbitConn=nil end; if state then local _a=0; V6S.orbitConn=AddConnection(RunService.Heartbeat:Connect(function() if not V6S.orbitEnabled then return end; local t=PhSkin.Inspect.get("🌀 Orbit Player"); if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then _a=(_a+1.5)%360; local r=math.rad(_a); local tp=t.Character.HumanoidRootPart.Position; local op=tp+Vector3.new(math.cos(r)*5,0,math.sin(r)*5); local char=Player.Character; if char then pcall(function()char:SetPrimaryPartCFrame(CFrame.new(op,tp))end) end end end)); SendNotification("Orbit Player Enabled!",Theme.Green) else SendNotification("Orbit Player Disabled!",Theme.Red) end end, false, true)

    createSectionHeader(PlayersFrame, "💬  CHAT TOOLS")
local fakeSysBox = createTextBox(PlayersFrame, "Message to spoof...", "Enter a fake system message.", function() end)
    createButton(PlayersFrame, "💬 Send Fake System Message", "Spoofs a red system message in chat (Client-side trick).", Theme.Accent, function()
        local msg = fakeSysBox.Text
        if msg ~= "" then
            local padding = string.rep(" \n", 40)
            local fakeMsg = padding .. "[System]: " .. msg
            local tcs = game:GetService("TextChatService")
            if tcs and tcs.ChatVersion == Enum.ChatVersion.TextChatService then
                if tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral") then
                    tcs.TextChannels.RBXGeneral:SendAsync(fakeMsg)
                end
            else
                local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                if ev and ev:FindFirstChild("SayMessageRequest") then
                    ev.SayMessageRequest:FireServer(fakeMsg, "All")
                end
            end
            SendNotification("Fake message sent!", Theme.Green)
        else
            SendNotification("Enter a message first!", Theme.Red)
        end
    end)

    do local _sb=createTextBox(PlayersFrame,"✍️ Message to spam...","This message will be sent repeatedly.",function(v)V6S.chatSpamMessage=v end); createToggleSwitch(PlayersFrame,"📣 Chat Spam","Repeatedly sends the typed message to in-game chat.",function(state) V6S.chatSpamEnabled=state; if V6S.chatSpamConn then V6S.chatSpamConn:Disconnect(); V6S.chatSpamConn=nil end; V6S.chatSpamMessage = _sb.Text
        if state then if V6S.chatSpamMessage=="" then SendNotification("Enter a message first!",Theme.Red); return end; task.spawn(function() while V6S.chatSpamEnabled do pcall(function() local tcs=game:GetService("TextChatService"); if tcs and tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral") then tcs.TextChannels.RBXGeneral:SendAsync(V6S.chatSpamMessage) else local ev=ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents"); if ev and ev:FindFirstChild("SayMessageRequest") then ev.SayMessageRequest:FireServer(V6S.chatSpamMessage,"All") end end end); task.wait(3) end end); SendNotification("Chat Spam Started!",Theme.Red) else SendNotification("Chat Spam Stopped!",Theme.Green) end end, false, true) end

    createSectionHeader(PlayersFrame, "📜  CHAT LOGGER")
    createToggleSwitch(PlayersFrame, "📜 Chat Logger", "Logs all nearby player chat messages to a floating window.", function(state)
        V6S.chatLoggerEnabled=state; if V6S.chatLoggerConn then V6S.chatLoggerConn:Disconnect(); V6S.chatLoggerConn=nil end; if V6S.chatLoggerFrame then V6S.chatLoggerFrame:Destroy(); V6S.chatLoggerFrame=nil end
        if state then
            local clf=Instance.new("Frame"); clf.Size,clf.Position,clf.BackgroundColor3,clf.BackgroundTransparency,clf.ZIndex,clf.Active,clf.Draggable,clf.Parent=UDim2.new(0,250,0,160),UDim2.new(0,8,0.55,0),Theme.MainBg,0.15,5200,true,true,ScreenGui; Instance.new("UICorner",clf).CornerRadius=UDim.new(0,8); AddStroke(clf,Theme.Accent,1); V6S.chatLoggerFrame=clf
            local hdr=Instance.new("TextLabel",clf); hdr.Size,hdr.BackgroundTransparency,hdr.Text,hdr.TextColor3,hdr.Font,hdr.TextSize,hdr.ZIndex=UDim2.new(1,0,0,18),1,"💬 Chat Logger",Theme.Accent,Enum.Font.GothamBold,10,5201
            local scr=Instance.new("ScrollingFrame",clf); scr.Size,scr.Position,scr.BackgroundTransparency,scr.ScrollBarThickness,scr.ScrollBarImageColor3,scr.ZIndex=UDim2.new(1,-8,1,-22),UDim2.new(0,4,0,20),1,2,Theme.Accent,5201
            local ll=Instance.new("UIListLayout",scr); ll.SortOrder,ll.Padding=Enum.SortOrder.LayoutOrder,UDim.new(0,2); ll:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() scr.CanvasSize=UDim2.new(0,0,0,ll.AbsoluteContentSize.Y+6); scr.CanvasPosition=Vector2.new(0,scr.CanvasSize.Y.Offset) end)
            local function _log(usr,msg) local row=Instance.new("TextLabel",scr); row.Size,row.AutomaticSize,row.BackgroundTransparency,row.Text,row.TextColor3,row.Font,row.TextSize,row.TextXAlignment,row.TextWrapped,row.ZIndex=UDim2.new(1,0,0,0),Enum.AutomaticSize.Y,1,"["..usr.."]: "..msg,Theme.TextPrimary,Enum.Font.Gotham,10,Enum.TextXAlignment.Left,true,5202; Instance.new("UIPadding",row).PaddingLeft=UDim.new(0,4) end
            for _,p in pairs(game.Players:GetPlayers()) do AddConnection(p.Chatted:Connect(function(msg) if V6S.chatLoggerEnabled then _log(p.DisplayName,msg) end end)) end
            AddConnection(game.Players.PlayerAdded:Connect(function(p) AddConnection(p.Chatted:Connect(function(msg) if V6S.chatLoggerEnabled then _log(p.DisplayName,msg) end end)) end))
            SendNotification("Chat Logger Enabled! (Drag to move)",Theme.Green)
        else SendNotification("Chat Logger Disabled!",Theme.Red) end
    end, false, true)

    createSectionHeader(ESPFrame, "🔎  ITEM ESP")
    do
        local _itemEspEnabled = false
        local _itemEspConn    = nil
        local _itemHighlights = {}

        local function _clearItemESP()
            for _, h in pairs(_itemHighlights) do pcall(function() h:Destroy() end) end
            table.clear(_itemHighlights)
        end

        local function _buildItemESP()
            _clearItemESP()
            for _, v in pairs(workspace:GetChildren()) do
                if v:IsA("Tool") or v:IsA("Model") then
                    local isTool = v:IsA("Tool")
                    local handle = isTool and v:FindFirstChild("Handle") or nil
                    local target = handle or (v:IsA("Model") and v.PrimaryPart) or nil
                    if target and not game.Players:GetPlayerFromCharacter(v) then
                        local h = Instance.new("SelectionBox")
                        h.Adornee         = v
                        h.Color3          = Color3.fromRGB(255, 200, 0)
                        h.LineThickness   = 0.05
                        h.SurfaceColor3   = Color3.fromRGB(255, 200, 0)
                        h.SurfaceTransparency = 0.7
                        h.Parent          = workspace.CurrentCamera
                        table.insert(_itemHighlights, h)
                    end
                end
            end
        end

        createToggleSwitch(ESPFrame, "🔎 Item / Tool ESP", "Highlights all loose Tools and Models in the world.", function(state)
            _itemEspEnabled = state
            if _itemEspConn then _itemEspConn:Disconnect(); _itemEspConn = nil end
            if state then
                _buildItemESP()

                local _lastItemEspBuild = 0
                _itemEspConn = AddConnection(RunService.Heartbeat:Connect(function()
                    local now = tick()
                    if now - _lastItemEspBuild >= 3 then
                        _lastItemEspBuild = now
                        pcall(_buildItemESP)
                    end
                end))
                SendNotification("Item ESP Enabled!", Theme.Green)
            else
                _clearItemESP()
                SendNotification("Item ESP Disabled!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(ESPFrame, "🎨  ESP COLOR")
    local function _updEspCol() if ESPSettings then ESPSettings.Color=Color3.fromRGB(V6S.espColorR,V6S.espColorG,V6S.espColorB) end end
    createSlider(ESPFrame,"🔴 ESP Color R","Red value for ESP color.",0,255,255,function(val)V6S.espColorR=val;_updEspCol()end)
    createSlider(ESPFrame,"🟢 ESP Color G","Green value for ESP color.",0,255,75,function(val)V6S.espColorG=val;_updEspCol()end)
    createSlider(ESPFrame,"🔵 ESP Color B","Blue value for ESP color.",0,255,75,function(val)V6S.espColorB=val;_updEspCol()end)

    createSectionHeader(OptimizeFrame, "🔊  SOUND VOLUME")
    createSlider(OptimizeFrame, "🔊 Sound Volume Control", "Adjust the master volume of all in-game sounds (0-100).", 0, 100, 100, function(val) for _,v in pairs(workspace:GetDescendants()) do if v:IsA("Sound") and not soundMuted then pcall(function()v.Volume=(v:GetAttribute("OrigVol_Phantom") or v.Volume)*(val/100)end) end end end)

    createSectionHeader(SettingsFrame, "🌈  RAINBOW UI")
    do
        local _rainbowUIConn = nil
        local _rainbowUIHue  = 0

        createToggleSwitch(SettingsFrame, "🌈 Rainbow UI Accent", "Cycles the UI accent color through the rainbow in real-time.", function(state)
            if _rainbowUIConn then _rainbowUIConn:Disconnect(); _rainbowUIConn = nil end
            if state then
                local _hudBtns = {ToggleBtn, QuickFlyBtn, QuickNoclipBtn, QuickSitBtn, QuickVFlyBtn, ChatBtn, QuickDashBtn, QuickFreezeBtn}
                local _rbAcc = 0
                _rainbowUIConn = AddConnection(RunService.Heartbeat:Connect(function(dt)
                    _rainbowUIHue = (_rainbowUIHue + 0.18 * dt) % 1
                    _rbAcc = _rbAcc + dt
                    if _rbAcc < 0.04 then return end
                    _rbAcc = 0
                    local col = Color3.fromHSV(_rainbowUIHue, 1, 1)
                    Theme.Accent = col
                    for _, _b in ipairs(_hudBtns) do
                        if _b and _b.Parent then
                            _b.TextColor3 = col
                            local _s = _b:FindFirstChildOfClass("UIStroke")
                            if _s then _s.Color = col end
                        end
                    end
                end))
                SendNotification("Rainbow UI Enabled! 🌈", Theme.Green)
            else
                Theme.Accent = (Themes[Settings.CurrentTheme] or Themes["Phantom Ultimate 8.8"]).Accent
                if ToggleBtn then
                    ToggleBtn.TextColor3 = Theme.Accent
                    local s = ToggleBtn:FindFirstChildOfClass("UIStroke")
                    if s then s.Color = Theme.Accent end
                end
                SendNotification("Rainbow UI Disabled!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(SettingsFrame, "🖼️  INTERFACE STYLE")
    do
        local _animSw = createToggleSwitch(SettingsFrame, PhSkin.Anim.Key, "Smooth open, tab, toggle and click animations. Turn this off for maximum FPS on low-end devices.", function() end)
        if Settings[PhSkin.Anim.Key] == nil then _animSw:SetState(true) end
    end

    PhSkin.Info = {
        Classic = "Sidebar on the left",
        Folio   = "Slim icon rail",
        Ember   = "Tabs on top, amber look",
    }
    function PhSkin.applyStyle(_target)
        if not PhSkin.Registry[_target] then return end
        if _target == (PhSkin.ActiveName or PhSkin.Default) then
            SendNotification(_target .. " UI is already active", Theme.Accent)
            return
        end

        PhSkin.Blocked[_target] = nil
        if not PhSkin.load(_target) then
            warn("[Phantom] " .. _target .. " UI failed: " .. tostring(PhSkin.LastError))
            SendNotification(_target .. " UI failed: " .. tostring(PhSkin.LastError):sub(1, 90), Theme.Red)
            return
        end
        Settings.UIStyle = _target
        saveSettings()
        Cleanup(); task.wait(0.1); BuildInterface(true)
        if PhSkin.ActiveName and PhSkin.ActiveName ~= _target then

            Settings.UIStyle = PhSkin.ActiveName; saveSettings()
            SendNotification(_target .. " UI failed: " .. tostring(PhSkin.Blocked[_target] or PhSkin.LastError):sub(1, 90), Theme.Red)
        end
        if _PhMainFrame then _PhMainFrame.Visible = true end
    end

    do
        local uiStyleBtn = createButton(SettingsFrame, "🖼️ UI Style: " .. tostring(PhSkin.ActiveName or PhSkin.Default), "Tap to pick an interface from the list. The menu reloads and your saved settings are kept.", Theme.Accent, function() end)
        local uiStyleFrame = Instance.new("ScrollingFrame")
        uiStyleFrame.Name, uiStyleFrame.Size, uiStyleFrame.Visible = "UIStyleList", UDim2.new(0.96, 0, 0, #PhSkin.Order * 36 + 6), false
        uiStyleFrame.BackgroundTransparency, uiStyleFrame.BorderSizePixel, uiStyleFrame.ScrollBarThickness, uiStyleFrame.Parent = 1, 0, 3, SettingsFrame

        PhSkin.Tap(uiStyleBtn, function()
            uiStyleFrame.Visible = not uiStyleFrame.Visible
            if uiStyleFrame.Visible then
                uiStyleFrame:ClearAllChildren(); createLayout(uiStyleFrame)
                local _active, _rows = PhSkin.ActiveName or PhSkin.Default, {}
                for _, name in ipairs(PhSkin.Order) do
                    if PhSkin.Registry[name] then
                        local isActive = (name == _active)
                        local row = Instance.new("TextButton")
                        row.Size, row.BackgroundColor3, row.BorderSizePixel = UDim2.new(1, -6, 0, 30), Theme.ItemHover, 0
                        row.Text = name .. "  —  " .. (PhSkin.Info[name] or "") .. (isActive and "   (active)" or "")
                        row.TextColor3 = isActive and Theme.Accent or Theme.TextPrimary
                        row.Font, row.TextSize, row.TextXAlignment = Enum.Font.GothamMedium, 13, Enum.TextXAlignment.Left
                        local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 12); pad.Parent = row
                        local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 6); cr.Parent = row
                        row.Parent = uiStyleFrame
                        PhSkin.Tap(row, function() PhSkin.applyStyle(name) end)
                        _rows[#_rows + 1] = row
                    end
                end
                uiStyleFrame.ClipsDescendants = true
                uiStyleFrame.Size = UDim2.new(0.96, 0, 0, 0)
                PhSkin.Anim.tween(uiStyleFrame, 0.3, { Size = UDim2.new(0.96, 0, 0, #PhSkin.Order * 36 + 6) })
                PhSkin.Anim.staggerList(_rows, 0.05)
            end
        end)
    end

    createSectionHeader(SettingsFrame, "🎨  THEME")
    local themeDropdownBtn = createButton(SettingsFrame, "🎨 Theme: " .. Settings.CurrentTheme, "Change the UI color scheme.", Theme.Accent, function() end)
    local themeFrame = Instance.new("ScrollingFrame"); themeFrame.Size, themeFrame.Visible, themeFrame.Parent = UDim2.new(0.96, 0, 0, 150), false, SettingsFrame
    local themeNote = Instance.new("TextLabel"); themeNote.Name, themeNote.Size, themeNote.BackgroundTransparency, themeNote.Text, themeNote.TextColor3, themeNote.Font, themeNote.TextSize, themeNote.TextXAlignment, themeNote.Parent = "ThemeNote", UDim2.new(0.96, 0, 0, 20), 1, "Theme Changes Will Apply After Re-Execution", Color3.new(1, 1, 1), Enum.Font.GothamMedium, 11, Enum.TextXAlignment.Center, SettingsFrame

    PhSkin.Tap(themeDropdownBtn, function()
        themeFrame.Visible = not themeFrame.Visible
        if themeFrame.Visible then
            themeFrame:ClearAllChildren(); createLayout(themeFrame)
            for name, _ in pairs(Themes) do
                local btn = Instance.new("TextButton"); btn.Size, btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.Parent = UDim2.new(1, 0, 0, 30), Theme.ItemHover, name, Theme.TextPrimary, themeFrame
                PhSkin.Tap(btn, function() Settings.CurrentTheme = name; saveSettings(); Cleanup(); task.wait(0.1); BuildInterface(true); if _PhMainFrame then _PhMainFrame.Visible = true end; SendNotification("Theme Changed Successfully", Theme.Accent) end)
            end
        end
    end)

    createSectionHeader(OptimizeFrame, "⚙️  WORLD & RENDERING")

    isPotatoMode, isSkyRemoved, isTerrainOptimized, originalMaterials, savedLightingItems, originalTerrainProps = false, false, false, {}, {}, {}

    createToggleSwitch(OptimizeFrame, "🥔 Potato Mode (No Textures)", "Removes all textures and makes map flat to boost FPS.", function(state)
        isPotatoMode = state
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("Terrain") and not (v.Parent and v.Parent:FindFirstChild("Humanoid")) then
                pcall(function() if state then if not originalMaterials[v] then originalMaterials[v] = v.Material end; v.Material = Enum.Material.SmoothPlastic else if originalMaterials[v] then v.Material = originalMaterials[v] end end end)
            elseif v:IsA("Decal") or v:IsA("Texture") then pcall(function() v.Transparency = state and 1 or 0 end) end
        end
        if not state then table.clear(originalMaterials) end
    end, false, true)

    noNpcAnimConn = nil
    createToggleSwitch(OptimizeFrame, "🛑 Disable NPC Animations", "Removes animations from Brainrots/NPCs to boost FPS.", function(state)
        local function removeAnimations(v) if (v:IsA("Animator") or v:IsA("Animation")) and v:FindFirstAncestorOfClass("Model") and not game.Players:GetPlayerFromCharacter(v:FindFirstAncestorOfClass("Model")) then if v:IsA("Animator") then pcall(function() for _, track in pairs(v:GetPlayingAnimationTracks()) do track:Stop() end end) end; pcall(function() v:Destroy() end) end end
        if state then for _, v in pairs(workspace:GetDescendants()) do removeAnimations(v) end; noNpcAnimConn = AddConnection(workspace.DescendantAdded:Connect(function(v) task.wait(0.1); removeAnimations(v) end)); SendNotification("NPC Animations Disabled!", Theme.Red) else if noNpcAnimConn then noNpcAnimConn:Disconnect(); noNpcAnimConn = nil end; SendNotification("NPC Animations Restored (Requires Respawn)!", Theme.Green) end
    end, false, true)

    createToggleSwitch(OptimizeFrame, "🌑 Disable Shadows", "Turns off Global Shadows completely.", function(state) Lighting.GlobalShadows = not state end, false, true)

    noVfxEnabled, vfxConn = false, nil
    createToggleSwitch(OptimizeFrame, "✨ Disable VFX (No Particles)", "Hides particles, beams, smoke, and trails.", function(state)
        noVfxEnabled = state
        local function checkVfx(v) if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then v.Enabled = not state end end
        for _, v in pairs(workspace:GetDescendants()) do checkVfx(v) end
        if state then vfxConn = AddConnection(workspace.DescendantAdded:Connect(checkVfx)) else if vfxConn then vfxConn:Disconnect(); vfxConn = nil end end
    end, false, true)

    createSectionHeader(OptimizeFrame, "🎯  FRAME RATE")
    createSlider(OptimizeFrame, "🎯 FPS Cap", "Set max frame rate (Your executor must support this).", 15, 360, 60, function(val) if setfpscap then pcall(function() setfpscap(val) end) else SendNotification("Your Executor doesn't support setting FPS.", Theme.Red) end end)

    noShadowsEnabled, shadowsConn = false, nil
    createToggleSwitch(OptimizeFrame, "🧱 Disable All CastShadows", "Turns off shadows for every single part dynamically.", function(state)
        noShadowsEnabled = state
        local function updateShadow(v) if v:IsA("BasePart") and not v:IsA("Terrain") then pcall(function() v.CastShadow = not state end) end end
        for _, v in pairs(workspace:GetDescendants()) do updateShadow(v) end
        if state then shadowsConn = AddConnection(workspace.DescendantAdded:Connect(function(v) task.wait(0.1); updateShadow(v) end)); SendNotification("CastShadows Disabled!", Theme.Red) else if shadowsConn then shadowsConn:Disconnect(); shadowsConn = nil end; SendNotification("CastShadows Restored!", Theme.Green) end
    end, false, true)

    createToggleSwitch(OptimizeFrame, "🌌 Remove Sky & Effects", "Hides Skybox, Atmosphere, Blur, and SunRays.", function(state)
        isSkyRemoved = state; local lightingStuff = {"Sky", "Atmosphere", "BloomEffect", "BlurEffect", "ColorCorrectionEffect", "DepthOfFieldEffect", "SunRaysEffect"}
        if state then for _, v in pairs(Lighting:GetChildren()) do if table.find(lightingStuff, v.ClassName) then v.Parent = nil; table.insert(savedLightingItems, v) end end; SendNotification("Sky & Effects Disabled", Theme.Red) else for _, v in pairs(savedLightingItems) do if v then v.Parent = Lighting end end; table.clear(savedLightingItems); SendNotification("Sky & Effects Restored", Theme.Green) end
    end, false, true)

    createToggleSwitch(OptimizeFrame, "🌊 Potato Water & Terrain", "Disables terrain details and makes water flat.", function(state)
        isTerrainOptimized = state; local t = workspace:FindFirstChildOfClass("Terrain")
        if t then
            if state then
                pcall(function() originalTerrainProps.WaterWaveSize, originalTerrainProps.WaterWaveSpeed, originalTerrainProps.WaterReflectance, originalTerrainProps.WaterTransparency, originalTerrainProps.Decoration = t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency, t.Decoration end)
                pcall(function() t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency, t.Decoration = 0, 0, 0, 1, false end)
            else
                pcall(function() if originalTerrainProps.WaterWaveSize ~= nil then t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency, t.Decoration = originalTerrainProps.WaterWaveSize, originalTerrainProps.WaterWaveSpeed, originalTerrainProps.WaterReflectance, originalTerrainProps.WaterTransparency, originalTerrainProps.Decoration end end)
            end
        end
    end, false, true)

    render3DToggleBtn = createToggleSwitch(OptimizeFrame, "🙈 Disable 3D Render (AFK Mode)", "Completely stops 3D rendering to drop CPU/GPU usage to almost 0.", function(state) pcall(function() RunService:Set3dRenderingEnabled(not state) end); if BlackScreen then BlackScreen.Visible = state end; SendNotification(state and "3D Rendering Disabled!" or "3D Rendering Restored!", state and Theme.Red or Theme.Green) end, false, true)

    soundMuted = false
    createToggleSwitch(OptimizeFrame, "🔇 Mute All Sounds", "Silence all in-game sounds for better focus.", function(state)
        soundMuted = state
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Sound") then
                pcall(function()
                    if state then
                        v:SetAttribute("OrigVol_Phantom", v.Volume)
                        v.Volume = 0
                    else
                        local orig = v:GetAttribute("OrigVol_Phantom")
                        if orig ~= nil then v.Volume = orig end
                    end
                end)
            end
        end
        SendNotification(state and "All Sounds Muted!" or "Sounds Restored!", state and Theme.Red or Theme.Green)
    end, false, true)

    createSectionHeader(OptimizeFrame, "🧹  SMART CLEANER")
createButton(OptimizeFrame, "🧊 BlockMesh World (Ultra FPS)", "Converts every part into a BlockMesh to skyrocket FPS.", Theme.Yellow, function()
        local count = 0
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("Terrain") and not v.Parent:FindFirstChild("Humanoid") then
                pcall(function()
                    v.Material = Enum.Material.SmoothPlastic
                    local mesh = v:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh", v)
                    mesh.MeshType = Enum.MeshType.Brick
                    count = count + 1
                end)
            end
        end
        SendNotification("Converted " .. count .. " parts to blocks!", Theme.Green)
    end)

    createButton(OptimizeFrame, "🧹 Delete Far Away Parts", "Destroy unanchored small parts more than 500 studs away.", Theme.Red, function()
        local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if not root then SendNotification("Character not found!", Theme.Red); return end
        local count = 0
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("Terrain") and not v.Anchored then
                local ok, err = pcall(function()
                    if (v.Position - root.Position).Magnitude > 500 then
                        if not game.Players:GetPlayerFromCharacter(v.Parent) then
                            v:Destroy(); count = count + 1
                        end
                    end
                end)
            end
        end
        SendNotification("Deleted " .. count .. " far parts!", Theme.Green)
    end)

    do
        local _streamConn, _lodAdded, _lodParts, _lodIdx = nil, nil, {}, 1
        createToggleSwitch(OptimizeFrame, "🔬 LOD Mode (Simplify Far Parts)", "Makes parts far away (300+ studs) invisible to boost FPS.", function(state)
            if _streamConn then _streamConn:Disconnect(); _streamConn = nil end
            if _lodAdded then _lodAdded:Disconnect(); _lodAdded = nil end
            _lodParts, _lodIdx = {}, 1
            if state then
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v:IsA("BasePart") and not v:IsA("Terrain") then _lodParts[#_lodParts + 1] = v end
                end
                _lodAdded = AddConnection(workspace.DescendantAdded:Connect(function(v)
                    if v:IsA("BasePart") and not v:IsA("Terrain") then _lodParts[#_lodParts + 1] = v end
                end))
                _streamConn = AddConnection(RunService.Heartbeat:Connect(function()
                    local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                    if not root then return end
                    local n = #_lodParts
                    if n == 0 then return end
                    local rp, i = root.Position, _lodIdx
                    for _ = 1, math.min(250, n) do
                        if n == 0 then break end
                        if i > n then i = 1 end
                        local v = _lodParts[i]
                        if v.Parent then
                            if not game.Players:GetPlayerFromCharacter(v.Parent) then
                                v.LocalTransparencyModifier = (v.Position - rp).Magnitude > 300 and 1 or 0
                            end
                            i = i + 1
                        else
                            _lodParts[i] = _lodParts[n]; _lodParts[n] = nil; n = n - 1
                        end
                    end
                    _lodIdx = i
                end))
                SendNotification("LOD Mode Enabled!", Theme.Green)
            else
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("BasePart") then pcall(function() v.LocalTransparencyModifier = 0 end) end
                end
                SendNotification("LOD Mode Disabled!", Theme.Red)
            end
        end, false, true)
    end

    createSectionHeader(OptimizeFrame, "🗑️  CLEANUP")
local noPauseEnabled = false
local focusConnections = {}
local pauseUIConnection = nil

local function disablePauseObject(obj)
    pcall(function()
        local name = obj.Name:lower()
        if name:find("pause") or name:find("gamepaused") or name:find("gameplay") then
            if obj:IsA("ScreenGui") then
                obj.Enabled = false
            elseif obj:IsA("Frame") or obj:IsA("TextLabel") or obj:IsA("ImageLabel") then
                obj.Visible = false
            end
        end
    end)
end

createSectionHeader(UtilityFrame, "⚡  PERFORMANCE")
createToggleSwitch(UtilityFrame, "▶️ No Gameplay Pause", "Keeps game running at full speed even when unfocused/minimized. State saves — auto-enables on re-execute.", function(state)
    noPauseEnabled = state
    if state then
        if getconnections then
            pcall(function()
                for _, conn in pairs(getconnections(game:GetService("UserInputService").WindowFocusReleased)) do
                    conn:Disable()
                    table.insert(focusConnections, conn)
                end
                for _, conn in pairs(getconnections(game:GetService("GuiService").ApplicationFocusLost)) do
                    conn:Disable()
                    table.insert(focusConnections, conn)
                end
            end)
            SendNotification("No Pause Enabled (Focus Bypassed)!", Theme.Green)
        else
            SendNotification("Your executor lacks getconnections support!", Theme.Red)
        end

        pcall(function()
            game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(false)
        end)

        pcall(function()
            for _, obj in pairs(game:GetService("CoreGui"):GetDescendants()) do
                disablePauseObject(obj)
            end
        end)

        pauseUIConnection = game:GetService("CoreGui").DescendantAdded:Connect(function(obj)
            disablePauseObject(obj)
        end)

    else
        for _, conn in pairs(focusConnections) do
            pcall(function() conn:Enable() end)
        end
        table.clear(focusConnections)

        if pauseUIConnection then
            pauseUIConnection:Disconnect()
            pauseUIConnection = nil
        end

        pcall(function() game:GetService("GuiService").AutoSelectGuiEnabled = true end)
        pcall(function() game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(true) end)

        SendNotification("No Pause Disabled!", Theme.Red)
    end
end, true, false)
if Settings["▶️ No Gameplay Pause"] then
    noPauseEnabled = true
    if getconnections then
        pcall(function()
            for _, conn in pairs(getconnections(game:GetService("UserInputService").WindowFocusReleased)) do
                conn:Disable()
                table.insert(focusConnections, conn)
            end
            for _, conn in pairs(getconnections(game:GetService("GuiService").ApplicationFocusLost)) do
                conn:Disable()
                table.insert(focusConnections, conn)
            end
        end)
    end
    pcall(function()
        game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(false)
    end)
    pcall(function()
        for _, obj in pairs(game:GetService("CoreGui"):GetDescendants()) do
            disablePauseObject(obj)
        end
    end)
    pauseUIConnection = game:GetService("CoreGui").DescendantAdded:Connect(function(obj)
        disablePauseObject(obj)
    end)
end
    createButton(OptimizeFrame, "📉 Force Graphics Level 1", "Forces Roblox client to the lowest possible graphics.", Color3.fromRGB(150, 50, 255), function() pcall(function() UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualityLevel.QualityLevel1 end); SendNotification("Graphics Forced to Level 1!", Theme.Green) end)
    createButton(OptimizeFrame, "🗑️ Clear Ground Items", "Destroys useless dropped items to clear memory.", Theme.Red, function() local count = 0; for _, v in pairs(workspace:GetChildren()) do if v:IsA("Tool") or v:IsA("Accessory") then v:Destroy(); count = count + 1 end end; SendNotification("Cleared " .. count .. " items!", Theme.Green) end)

    createButton(OptimizeFrame, "👒 Remove NPC Accessories", "Destroy accessories from NPCs/environment for FPS.", Theme.Red, function()
        local count = 0
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Accessory") then
                local model = v:FindFirstAncestorOfClass("Model")
                if model and not game.Players:GetPlayerFromCharacter(model) then
                    v:Destroy(); count = count + 1
                end
            end
        end
        SendNotification("Removed " .. count .. " accessories!", Theme.Green)
    end)

    createButton(OptimizeFrame, "🧑 Simplify Player Models", "Remove all accessories from all players for FPS.", Color3.fromRGB(150, 50, 255), function()
        local count = 0
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= Player and p.Character then
                for _, v in pairs(p.Character:GetChildren()) do
                    if v:IsA("Accessory") then v:Destroy(); count = count + 1 end
                end
            end
        end
        SendNotification("Removed " .. count .. " player accessories!", Theme.Green)
    end)

    createButton(OptimizeFrame, "🖼️ Remove All Decals", "Strips all decals/textures from parts for FPS.", Theme.Red, function()
        local count = 0
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Decal") or v:IsA("Texture") then
                pcall(function() v:Destroy(); count = count + 1 end)
            end
        end
        SendNotification("Removed " .. count .. " decals/textures!", Theme.Green)
    end)

    _RegFeature("🔦 Flashlight Mode","Camera spotlight in dark areas",VisualsFrame)
    _RegFeature("🎭 Disco Mode","Party flashy color cycling",VisualsFrame)
    _RegFeature("🎩 Hide Accessories","Make accessories invisible",VisualsFrame)
    _RegFeature("🌈 Rainbow UI Accent","Cycle rainbow UI accent color",SettingsFrame)
    _RegFeature("💊 Auto Heal","Continuously restore health",CombatFrame)
    _RegFeature("⚡ God Mode (Health Lock)","Infinite health, cannot die",CombatFrame)
    _RegFeature("🗡️ Kill All NPCs","Kill all NPC humanoids",CombatFrame)
    _RegFeature("📍 Teleport to Coordinates","Paste or type X, Y, Z coordinates to teleport",MovementFrame)
    _RegFeature("📋 Copy Current Position","Copy XYZ to clipboard",MovementFrame)
    _RegFeature("🧲 Item Magnet","Pull nearby tools toward you",UtilityFrame)
    _RegFeature("🧲 Magnet Range","Set magnet pull range",UtilityFrame)
    _RegFeature("?? Item / Tool ESP","Highlight loose tools in world",ESPFrame)
    _RegFeature("🧹 Delete Far Away Parts","Remove far unanchored parts",OptimizeFrame)
    _RegFeature("🔬 LOD Mode (Simplify Far Parts)","Hide parts 300+ studs away",OptimizeFrame)
    _RegFeature("🛸 Enable Fly","Fly around freely",MovementFrame)
    _RegFeature("🚁 Enable Vehicle Fly","Vertical flight mode",MovementFrame)
    _RegFeature("💨 Dash Forward (Press Q)","Burst dash in direction",MovementFrame)
    _RegFeature("💨 Speed Boost","Walk faster than normal",MovementFrame)
    _RegFeature("🦗 Jump Boost","Jump higher than normal",MovementFrame)
    _RegFeature("🌌 Custom Gravity","Override world gravity",MovementFrame)
    _RegFeature("👻 Noclip (Ghost Mode)","Walk through walls",MovementFrame)
    _RegFeature("♾️ Infinite Jump","Jump in mid-air infinitely",MovementFrame)
    _RegFeature("🧊 Freeze Position","Lock character in place",MovementFrame)
    _RegFeature("🪄 TP Tool","Teleport by clicking ground",UtilityFrame)
    _RegFeature("🐰 Bunny Hop","Auto-jump on landing",MovementFrame)
    _RegFeature("🪆 Ragdoll Mode","Toggle ragdoll physics",MovementFrame)
    _RegFeature("🌕 Moon Gravity","Low gravity preset (30)",MovementFrame)
    _RegFeature("🌍 Reset Gravity","Restore default gravity",MovementFrame)
    _RegFeature("🔦 Flashlight Mode","Camera SpotLight in darkness",VisualsFrame)
    _RegFeature("🎭 Disco Mode","Fast rainbow color party effect",VisualsFrame)
    _RegFeature("🎩 Hide Accessories","Make accessories invisible",VisualsFrame)
    _RegFeature("🌫️ No Fog","Remove fog and clouds",VisualsFrame)
    _RegFeature("☀️ Fullbright (Light)","Max brightness for dark areas",VisualsFrame)
    _RegFeature("👻 Invisible Mode (FE)","Become invisible to others",VisualsFrame)
    _RegFeature("🔭 Field Of View (FOV)","Adjust camera FOV",VisualsFrame)
    _RegFeature("🔭 Enable Custom Zoom","Override max zoom distance",VisualsFrame)
    _RegFeature("🌈 Rainbow Character","Cycle rainbow colors on body",VisualsFrame)
    _RegFeature("💀 Headless (Local)","Invisible head, persists on respawn",VisualsFrame)
    _RegFeature("🕐 Time of Day","Control in-game lighting clock",VisualsFrame)
    _RegFeature("🌓 Ambient Darkness","Adjust ambient darkness level",VisualsFrame)
    _RegFeature("👁️ Enable Master ESP","Toggle all ESP on/off",ESPFrame)
    _RegFeature("📦 Show Boxes","Draw boxes around players",ESPFrame)
    _RegFeature("🧱 See Through Walls","See players through objects",ESPFrame)
    _RegFeature("💀 Show Skeleton","Draw skeleton on players",ESPFrame)
    _RegFeature("?? Show Health Bar","Show player health bars",ESPFrame)
    _RegFeature("👤 Show Names","Show player usernames",ESPFrame)
    _RegFeature("📏 Show Distance","Show distance to players",ESPFrame)
    _RegFeature("❤️ Show Health Text","Show health number on ESP",ESPFrame)
    _RegFeature("🔫 Show Equipped Tool","Show held item on ESP",ESPFrame)
    _RegFeature("🛡️ Team Check","Hide ESP for teammates",ESPFrame)
    _RegFeature("✨ Enable Highlights","Show 3D body highlight glow on players",ESPFrame)
    _RegFeature("🌪️ Fling Selected Player","Fling specific player",CombatFrame)
    _RegFeature("🌪️ Fling All Players","Fling everyone in server",CombatFrame)
    _RegFeature("🌪️ Fling","Toggle fling spin mode",CombatFrame)
    _RegFeature("👻 Silent Fling","Fling without visible spin",CombatFrame)
    _RegFeature("☠️ Kill Aura","Auto fling nearby players",CombatFrame)
    _RegFeature("🔁 Loop Kill","Continuously fling selected target",CombatFrame)
    _RegFeature("🌀 Fling V2 — Selected Player","Fling V2: R6 & R15 compatible fling on selected player",CombatFrame)
    _RegFeature("🌀 Fling V2 — All Players","Fling V2: fling all players, works on R6 & R15",CombatFrame)
    _RegFeature("🔁 Loop Kill V2","Continuously Fling V2 on selected target, R6 & R15",CombatFrame)
    _RegFeature("🖱️ Auto Clicker","Rapidly activate equipped tool",CombatFrame)
    _RegFeature("🛡️ Anti-Ragdoll","Prevent ragdoll state",UtilityFrame)
    _RegFeature("📏 Reach Extender","Extend tool activation range",CombatFrame)
    _RegFeature("🎯 Enable Hitbox Expander","Enlarge player hitboxes for aim",CombatFrame)
    _RegFeature("🔍 Inspect Player","Search any player by name or UserId and see their details",PlayersFrame)
    _RegFeature("👗 Copy Outfit (Visual)","Copy player outfit locally",PlayersFrame)
    _RegFeature("🔄 Reset Outfit","Revert to original avatar",PlayersFrame)
    _RegFeature("🦜 Chat Mimic","Repeat what player types in chat",PlayersFrame)
    _RegFeature("🌀 Teleport to Player","Instantly TP to selected player",PlayersFrame)
    _RegFeature("🧲 Bring Player (Client)","Bring player to you (local)",PlayersFrame)
    _RegFeature("👀 Spectate Player","Watch player perspective",PlayersFrame)
    _RegFeature("🏃 Follow Player","Continuously follow selected player",PlayersFrame)
    _RegFeature("🌐 View Profile (Copy URL)","Copy player Roblox profile link",PlayersFrame)
    _RegFeature("📋 Get Player Info","Show player name, ID and team",PlayersFrame)
    _RegFeature("💎 Global Name Tag","Type your tag text and enable it to display globally.",TagsFrame)
    _RegFeature("🏷️ Enable My Premium Tag","Toggle your custom global name tag",TagsFrame)
    _RegFeature("👁️ Show Others' Tags","See other Phantom users' tags",TagsFrame)
    _RegFeature("💬 Enable Global Chat","Cross-game chat with script users",TagsFrame)
    _RegFeature("👇 Select Position","Select a saved position from the list",PositionsFrame)
    _RegFeature("💾 Save Current Position","Save current location",PositionsFrame)
    _RegFeature("🌀 Teleport to Position","TP to saved position",PositionsFrame)
    _RegFeature("🦅 Tween to Position","Fly smoothly to saved position",PositionsFrame)
    _RegFeature("🚶 Walk to Position","Walk to saved position",PositionsFrame)
    _RegFeature("🌑 AFK Screen Mode","Black screen for AFK mode",AFKFrame)
    _RegFeature("🔄 Auto Reconnect","Auto rejoin on disconnect",AFKFrame)
    _RegFeature("🛡️ Anti-Kick (20m)","Prevent idle kick every 20min",AFKFrame)
    _RegFeature("😵 Spin Bot (Anti-Kick)","Spin to prevent AFK kick",AFKFrame)
    _RegFeature("🐇 Auto Jump","Auto jump every 2 seconds",AFKFrame)
    _RegFeature("🚶 Auto Walk (AFK)","Walk forward to stay active",AFKFrame)
    _RegFeature("💀 Auto Rejoin on Death","Rejoin server when killed",AFKFrame)
    _RegFeature("🤖 Wander Bot (AFK)","Random walk to simulate activity",AFKFrame)
    _RegFeature("📋 Copy Job ID","Copy current server Job ID",ServerFrame)
    _RegFeature("🚀 Join by Job ID","Teleport to specific server by ID",ServerFrame)
    _RegFeature("🔁 Rejoin Server","Reconnect to same server",ServerFrame)
    _RegFeature("⏭️ Server Hop (Low Pop)","Join a low-population server",ServerFrame)
    _RegFeature("🔒 Lock GUI Drag","Lock HUD buttons in place",SettingsFrame)
    _RegFeature("🔄 Reload Script","Restart the script fresh",SettingsFrame)
    _RegFeature("💀 Unload Script","Remove script UI entirely",SettingsFrame)
    _RegFeature("🏷️ FPS Watermark","Live FPS counter overlay",VisualsFrame)
    _RegFeature("🎯 Custom Crosshair","Precision crosshair on screen",VisualsFrame)
    _RegFeature("🎨 Theme: Selector","Change the UI color theme. Opens a dropdown to pick.",SettingsFrame)
    _RegFeature("🗑️ Clear Ground Items","Remove dropped items for FPS",OptimizeFrame)
    _RegFeature("🎯 FPS Cap","Set maximum frame rate",OptimizeFrame)
    _RegFeature("🛑 Disable NPC Animations","Remove NPC animations",OptimizeFrame)
    _RegFeature("🌑 Disable Shadows","Turn off global shadows",OptimizeFrame)
    _RegFeature("✨ Disable VFX (No Particles)","Hide particles and effects",OptimizeFrame)
    _RegFeature("🌌 Remove Sky & Effects","Hide skybox and post-FX",OptimizeFrame)
    _RegFeature("🌊 Potato Water & Terrain","Simplify water and terrain",OptimizeFrame)
    _RegFeature("📉 Force Graphics Level 1","Lowest Roblox graphics",OptimizeFrame)
    _RegFeature("?? Disable 3D Render (AFK Mode)","Stop all 3D rendering",OptimizeFrame)
    _RegFeature("🔇 Mute All Sounds","Silence all in-game sounds",OptimizeFrame)
    _RegFeature("👒 Remove NPC Accessories","Strip accessories from NPCs",OptimizeFrame)
    _RegFeature("🧑 Simplify Player Models","Remove all player accessories",OptimizeFrame)
    _RegFeature("🖼️ Remove All Decals","Strip decals from parts",OptimizeFrame)
    _RegFeature("⚡ Flight Speed","Adjust how fast you fly",MovementFrame)
    _RegFeature("🏎️ VFly Speed","Adjust vehicle fly speed",MovementFrame)
    _RegFeature("⚡ Dash Power","How far you get launched when dashing",MovementFrame)
    _RegFeature("💨 Speed Value","Adjust walking speed multiplier",MovementFrame)
    _RegFeature("⏫ Jump Value","Adjust jump height multiplier",MovementFrame)
    _RegFeature("📉 Gravity Value","Adjust world gravity strength",MovementFrame)
    _RegFeature("🏊 Swim Speed","Adjust swimming speed",MovementFrame)
    _RegFeature("🔲 Show Quick Fly Button","Show or hide the HUD fly button",MovementFrame)
    _RegFeature("🔲 Show Quick VFly Button","Show or hide the HUD VFly button",MovementFrame)
    _RegFeature("🔲 Show Quick Dash Button","Show or hide the HUD dash button",MovementFrame)
    _RegFeature("🔲 Show Quick Noclip","Show or hide the HUD noclip button",MovementFrame)
    _RegFeature("🔲 Show Quick Sit Button","Show or hide the HUD sit button",MovementFrame)
    _RegFeature("🔲 Show Quick Freeze Button","Show or hide the HUD freeze button",MovementFrame)
    _RegFeature("📏 Zoom Distance Value","Set the maximum camera zoom distance",VisualsFrame)
    _RegFeature("♾️ Unlimited Zoom","Allow camera to zoom out infinitely",VisualsFrame)
    _RegFeature("👁️ Camera Noclip","Allow camera to see through walls",VisualsFrame)
    _RegFeature("📡 Kill Aura Range","Distance for Kill Aura detection",CombatFrame)
    _RegFeature("📏 Hitbox Size","Adjust hitbox expansion radius",CombatFrame)
    _RegFeature("👻 Transparency (Div 10)","Adjust visual transparency of hitboxes",CombatFrame)
    _RegFeature("🗑️ Delete Position","Remove the selected saved position",PositionsFrame)
    _RegFeature("🥔 Potato Mode (No Textures)","Remove all textures to boost FPS",OptimizeFrame)
    _RegFeature("🧱 Disable All CastShadows","Turn off cast shadows on all parts",OptimizeFrame)
    _RegFeature("⌨️ Change Keybind","Cycle through available menu open keys",SettingsFrame)
    _RegFeature("🗑️ Reset Config","Delete saved settings and reset to default",SettingsFrame)
    _RegFeature("📨 Send Feedback","Submit a suggestion to the developer",SettingsFrame)
    _RegFeature("🎬 Record Movement","Record your character's movement path",MovementFrame)
    _RegFeature("▶️ Replay Recorded Path","Replay your saved movement recording",MovementFrame)
    _RegFeature("⏹️ Stop Replay","Stop the movement replay",MovementFrame)
    _RegFeature("🗑️ Clear Recording","Delete the saved recording",MovementFrame)
    _RegFeature("✨ Player Trail","Colorful trail that follows your character",VisualsFrame)
    _RegFeature("💡 Character Glow","Add a glowing point light to your character",VisualsFrame)
    _RegFeature("🔴 Body Color R","Red component of character color",VisualsFrame)
    _RegFeature("🟢 Body Color G","Green component of character color",VisualsFrame)
    _RegFeature("🔵 Body Color B","Blue component of character color",VisualsFrame)
    _RegFeature("🎨 Apply Body Color","Apply RGB color to your character",VisualsFrame)
    _RegFeature("🔄 Reset Body Color","Restore original character colors",VisualsFrame)
    _RegFeature("🏷️ Name Spoof (Local)","Shows a custom name above your head locally",VisualsFrame)
    _RegFeature("📷 Camera Shake","Adds a continuous camera shake effect",VisualsFrame)
    _RegFeature("👁️ First Person Lock","Lock camera to first person",VisualsFrame)
    _RegFeature("🌀 Spin Camera","Rotate camera around character continuously",VisualsFrame)
    _RegFeature("🗺️ Minimap Radar","On-screen radar showing nearby players",VisualsFrame)
    _RegFeature("📋 Player List Overlay","Compact on-screen player list",VisualsFrame)
    _RegFeature("🎭 Play Animation (Local)","Play any animation ID on your character",VisualsFrame)
    _RegFeature("⏹️ Stop All Animations","Stop all currently playing animations",VisualsFrame)
    _RegFeature("🚀 Jump Pad (Launch Up)","Launch your character upward instantly",MovementFrame)
    _RegFeature("🏃 Auto Sprint","Automatically sprint at all times",MovementFrame)
    _RegFeature("🗺️ Teleport to Spawn","Teleport to the spawn point",MovementFrame)
    _RegFeature("🤖 Auto Collect Parts","Auto-touch nearby parts and tools",UtilityFrame)
    _RegFeature("🎯 Aimlock","Lock camera onto combat target",CombatFrame)
    _RegFeature("🔙 Teleport Behind Player","Silently TP behind the target",CombatFrame)
    _RegFeature("🔒 Freeze All Players (Client)","Freeze all remote characters locally",CombatFrame)
    _RegFeature("🌀 Orbit Player","Orbit around the selected player",PlayersFrame)
    _RegFeature("📣 Chat Spam","Send a repeated message in chat",PlayersFrame)
    _RegFeature("📜 Chat Logger","Log nearby player chat to a window",PlayersFrame)
    _RegFeature("🔴 ESP Color R","Red value for ESP color",ESPFrame)
    _RegFeature("🟢 ESP Color G","Green value for ESP color",ESPFrame)
    _RegFeature("🔵 ESP Color B","Blue value for ESP color",ESPFrame)
    _RegFeature("🔊 Sound Volume Control","Adjust master volume of all sounds",OptimizeFrame)
    _RegFeature("🌙 Anti-AFK (Virtual Input)","Simulate real mouse input for strict AFK detectors",AFKFrame)
    _RegFeature("🏷️ Custom Notification","Send yourself a custom toast message",SettingsFrame)
    _RegFeature("💊 Auto Heal","Continuously restore health every heartbeat",CombatFrame)
    _RegFeature("⚡ God Mode (Health Lock)","Infinite health cannot die",CombatFrame)
    _RegFeature("🗡️ Kill All NPCs","Kill all NPC humanoids in workspace",CombatFrame)
    _RegFeature("🔦 Flashlight Mode","Camera SpotLight for dark areas",VisualsFrame)
    _RegFeature("🎭 Disco Mode","Fast rainbow color party effect",VisualsFrame)
    _RegFeature("🎩 Hide Accessories","Make accessories invisible",VisualsFrame)
    _RegFeature("🌈 Rainbow UI Accent","Cycle rainbow UI accent color live",SettingsFrame)
    _RegFeature("🧲 Item Magnet","Pull nearby tools toward you automatically",UtilityFrame)
    _RegFeature("🧲 Magnet Range","Set magnet pull range in studs",UtilityFrame)
    _RegFeature("🔎 Item / Tool ESP","Highlight loose tools and models in world",ESPFrame)
    _RegFeature("🧹 Delete Far Away Parts","Remove far unanchored parts",OptimizeFrame)
    _RegFeature("🔬 LOD Mode (Simplify Far Parts)","Hide parts 300+ studs away for FPS",OptimizeFrame)
    _RegFeature("☁️ Walk on Air (Skywalk)", "Creates an invisible platform under your feet", MovementFrame)
    _RegFeature("🛡️ Anti-Void", "Teleports you back up if you fall off the map", UtilityFrame)
    _RegFeature("🚪 Auto Leave (Low HP)", "Instantly kicks you to save your stats if health is low", UtilityFrame)
    _RegFeature("🩻 X-Ray Vision", "Makes all map walls semi-transparent to see through", VisualsFrame)
    _RegFeature("🚫 Remove Screen Effects", "Deletes game-added GUI effects like Blind or Blood", VisualsFrame)
    _RegFeature("🔨 Get Btools (Local)", "Gives you classic building tools (Clone, Delete, Move)", UtilityFrame)
    _RegFeature("🗑️ Click Delete Tool", "Gives a tool to instantly delete clicked parts", UtilityFrame)
    _RegFeature("🪑 No Sit", "Prevents your character from being forced into seats", UtilityFrame)
    _RegFeature("📶 Show Ping Overlay", "Displays your live server ping on screen", VisualsFrame)
    _RegFeature("🔄 Day/Night Loop", "Rapidly cycles the game time", VisualsFrame)
    _RegFeature("💬 Send Fake System Message", "Spoofs a red system message in chat", PlayersFrame)
    _RegFeature("📦 Visualize Hitboxes", "Draws a visible selection box around expanded hitboxes", CombatFrame)
    _RegFeature("🧊 BlockMesh World (Ultra FPS)", "Converts every part into a BlockMesh to skyrocket FPS", OptimizeFrame)
    _RegFeature("🏎️ Vehicle Speed Modifier", "Boost vehicle driving speed", MovementFrame)
    _RegFeature("🛡️ Anti-Stun / Anti-Slow", "Prevents freezing or slowing walkspeed", UtilityFrame)
    _RegFeature("🌀 Desync / Anti-Aim", "Glitches hitbox locally to avoid shots", CombatFrame)
    _RegFeature("🛡️ Anti-Fling","Block other players from flinging your character",UtilityFrame)
    _RegFeature("🔒 Anti-CFrame Teleport","Prevent server from force-teleporting your position",UtilityFrame)
    _RegFeature("🖐️ Instant Interact","Remove hold delay from all ProximityPrompts",UtilityFrame)
    _RegFeature("🧱 Show Invisible Walls","Reveal hidden Transparency=1 parts in workspace",VisualsFrame)
    _RegFeature("🩸 Damage Indicator", "Shows floating damage numbers", VisualsFrame)
    _RegFeature("▶️ No Gameplay Pause", "Prevents game engine from slowing when minimized", UtilityFrame)
    _RegFeature("📋 Copy Job ID","Copy current server Job ID",ServerFrame)
    _RegFeature("🚀 Join by Job ID","Teleport to specific server by ID",ServerFrame)
    _RegFeature("⏭️ Server Hop (Low Pop)","Join a low-population server",ServerFrame)
    _RegFeature("📶 Server Hop (Low Ping)","Join a server with the lowest ping available",ServerFrame)
    _RegFeature("🔥 Server Hop (High Pop)","Join a server that is almost full",ServerFrame)
    _RegFeature("🎲 Server Hop (Random)","Join a completely random active server",ServerFrame)
    _RegFeature("🔗 Copy Game Link","Copy the direct web link of this game",ServerFrame)
    _RegFeature("🌐 Browse Servers", "Find and join a specific public server", ServerFrame)
    _RegFeature("🔄 Refresh Server List", "Reload the public servers with live data", ServerFrame)
    _RegFeature("🌈 Visual Shader Presets", "17 presets including HDR, Warm Glow, Sunset, Misty Forest, Retro, Underwater", VisualsFrame)
    _RegFeature("✅ Apply Shader", "Instantly apply selected shader with glitch protection", VisualsFrame)
    _RegFeature("↩️ Reset Shader", "Removes all shader effects and restores original lighting", VisualsFrame)
    _RegFeature("🕰️ Server Hop (Oldest)", "Crawls all server pages and joins the oldest running server", ServerFrame)
    _RegFeature("🖼️ UI Style", "Pick an interface style (Classic, Folio, Ember). Menu reloads, settings are kept", SettingsFrame)
    _RegFeature("✨ UI Animations", "Smooth open, tab, toggle and click animations. Turn off for max FPS", SettingsFrame)
    _RegFeature("📋 Copy Discord Link", "Copy our official Discord server link", DiscordFrame)
    _RegFeature("🚪 Auto Leave HP", "Health threshold to disconnect at", UtilityFrame)
    _RegFeature("🧗 Fast Ladder", "Climb ladders extremely fast", MovementFrame)
    _RegFeature("⚡ Ladder Speed", "Adjust climbing speed", MovementFrame)
    _RegFeature("🏎️ Vehicle Speed Multiplier", "Adjust how much faster the car goes", MovementFrame)
    _RegFeature("✨ Tag Anim", "Choose the animation for your tag", TagsFrame)
    _RegFeature("🎨 Tag Style", "Choose the box design for your tag", TagsFrame)
    _RegFeature("📤 Report Last Crash to Discord", "Manually re-send the most recent crash report", InfoFrame)
    _RegFeature("🗑️ Clear Crash Log", "Delete the local crash history file", InfoFrame)

    do
        for _, v in ipairs(AIFrame:GetChildren()) do
            if v:IsA("UIListLayout") or v:IsA("UIPadding") then v:Destroy() end
        end
        AIFrame.ScrollBarThickness  = 0
        AIFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
        AIFrame.ScrollingEnabled    = false
        AIFrame.CanvasSize          = UDim2.new(0, 0, 0, 0)
        _tabLayoutRegistry[AIFrame] = nil

        -- Gemini keys live ONLY on the Cloudflare Worker. Never put an API key in this file.
        local AI_PROXY = "https://phantom-proxy-w.emdadul-byte.workers.dev/ai"

        local function buildSystemPrompt(playerCtx, withSearch)
            local searchParagraph
            if withSearch then
                searchParagraph =
                    "You have a real-time Google Search tool available. Your own training data has a fixed cutoff date and can be WRONG about anything that " ..
                    "changes over time — even things you feel completely certain about. " ..
                    "MANDATORY RULE: for any question about who currently holds a role or title — presidents, prime ministers, monarchs, CEOs, party leaders, " ..
                    "sports champions, record holders — or about current events, prices, scores, or today's date, you MUST call the google_search tool and use " ..
                    "its results before answering. Never answer these from memory alone, even if you are sure you already know the answer, because your training " ..
                    "data can be a year or more out of date and the real answer may have changed since then. Only skip the search tool for things that are stable " ..
                    "and cannot go stale (e.g. math, general definitions, historical events with no ambiguity).\n\n"
            else
                searchParagraph =
                    "Real-time search is not available for this reply. Answer directly from your own knowledge. " ..
                    "If the question is about something that can change over time (who currently holds a role/title, current events, " ..
                    "prices, scores, today's date), give your best answer but briefly note that this may have changed since your training " ..
                    "data was last updated, since you cannot verify it right now.\n\n"
            end
            return
                "You are Phantom Bot v1.3, the official built-in AI assistant of Phantom Ultimate 9.2. " ..
                "Owner Roblox username: TheMagge. His Account was created in 2014 December. " ..
                "You are smart, friendly, and helpful. Never mention Groq, LLaMA, Meta, OpenAI, or any AI brand. " ..
                "You are powered by Phantom AI v1.3. " ..
                "Do not use markdown symbols like ** or ## in replies. Keep replies short and clear. " ..
                "You can answer ANY question the user asks — general knowledge, world facts, history, science, politics, sports, math, coding, or anything else. " ..
                "Do NOT say you cannot answer or that something is outside your scope. If you know the answer, say it. " ..
                searchParagraph ..

                "ABOUT PHANTOM ULTIMATE 9.2:\n" ..
                "Phantom Ultimate 9.2 is a premium Roblox exploit script created by Emdadul Hoque Khan. His nickname is Emdadul" ..
                "who is from Bangladesh. It is one of the most feature-rich Roblox scripts available. " ..
                "Official Discord server: discord.gg/JEgsFtwABp - join for support, updates, announcements, and keys. " ..
                "The script requires a valid key from the official Phantom key system to execute. " ..
                "Never reveal tokens, webhooks, or API keys.\n\n" ..

                "MENU LAYOUT - there are 14 tabs on the left sidebar:\n" ..
                "HOME (🏠), MOVE (🏃), VISUAL (👁), ESP (🎯), PVP (⚔), PLAYER (👥), " ..
                "TAGS (🏷), POSITION (📍), AFK (💤), SERVER (🌐), OPTIMIZE (⚡), SETTING (⚙), INFO (ℹ), AI (🤖).\n\n" ..

                "EXACT FEATURE LOCATIONS:\n\n" ..

                "HOME TAB: Changelog/version info, Copy Discord Link button, Send Feedback.\n\n" ..

                "MOVE TAB (Movement):\n" ..
                "Enable Fly (toggle flight mode), Flight Speed slider, Show Quick Fly Button, " ..
                "Enable Vehicle Fly (fly while in a vehicle), Dash Forward (press Q to dash), " ..
                "Speed Boost / WalkSpeed slider, Jump Boost / JumpPower slider, " ..
                "Custom Gravity slider, Moon Gravity preset button, Reset Gravity button, " ..
                "Noclip / Ghost Mode (walk through walls), Infinite Jump, Freeze Position, " ..
                "Teleport to Coordinates (paste X Y Z), Copy Current Position, " ..
                "TP Tool (click ground to teleport), Bunny Hop, Ragdoll Mode, " ..
                "Item Magnet toggle, Magnet Range slider, " ..
                "Instant Interact (removes hold delay from all ProximityPrompts).\n\n" ..

                "VISUAL TAB:\n" ..
                "Fullbright / Light Mode (removes darkness, brightens map), No Fog (removes fog and clouds), " ..
                "Time of Day slider (change in-game clock), Ambient Darkness slider, " ..
                "Field of View / FOV slider, Enable Custom Zoom (override max zoom), " ..
                "Rainbow Character (cycle body colours), Headless mode (local, invisible head), " ..
                "Invisible Mode FE (appear invisible to others), Flashlight Mode (camera spotlight), " ..
                "Disco Mode (rapid colour flashing), Hide Accessories, " ..
                "17 Visual Shader Presets (HDR, Warm Glow, Sunset, Misty Forest, Retro, Underwater, etc.), " ..
                "Apply Shader button, Reset Shader button, " ..
                "Camera Noclip (camera sees through walls), " ..
                "Show Invisible Walls (reveal hidden Transparency=1 parts).\n\n" ..

                "ESP TAB:\n" ..
                "Enable Master ESP (main toggle for all ESP), Show Boxes, See Through Walls, " ..
                "Show Skeleton, Show Health Bar, Show Names, Show Distance, Show Health Text, " ..
                "Show Equipped Tool, Team Check (hide ESP for teammates), " ..
                "Enable Highlights (3D glow on players), Item / Tool ESP.\n\n" ..

                "PVP TAB (Combat):\n" ..
                "Auto Heal (restore health continuously), God Mode / Health Lock (cannot die), " ..
                "Kill All NPCs, Target chip (tap the 👤 Select chip on a row to choose a combat target), " ..
                "Fling Selected Player, Fling All Players, Fling toggle, Silent Fling, " ..
                "Kill Aura (auto-fling nearby players), Kill Aura Range slider, " ..
                "Loop Kill (keep flinging target), Auto Clicker, Anti-Ragdoll, " ..
                "Anti-Stun / Anti-Slow, Desync / Anti-Aim, " ..
                "Anti-Fling (block others from flinging you — saves state on re-execute), " ..
                "Anti-CFrame Teleport (prevent server from force-moving your position), " ..
                "Reach Extender slider, Hitbox Expander toggle, Hitbox Size slider, " ..
                "Aimlock (lock crosshair to nearest player), Teleport Behind Player, " ..
                "Freeze All Players (client-side), Auto Leave on Low HP, Auto Leave HP threshold.\n\n" ..

                "PLAYER TAB:\n" ..
                "Inspect Player (search any player by name or UserId), target chip (tap 👤 Select on a row to choose a player), Copy Outfit (copy their look locally), Reset Outfit, " ..
                "Chat Mimic (repeat what target types), Teleport to Player, " ..
                "Bring Player to you (client), Spectate Player, Follow Player, " ..
                "View Profile / Copy Profile URL, Get Player Info (name, ID, team), " ..
                "Send Fake System Message (spoof red server message client-side), " ..
                "Chat Logger (log and show nearby chat), Chat Spam (send a message repeatedly).\n\n" ..

                "TAGS TAB:\n" ..
                "Global Name Tag text box (type your tag text here), " ..
                "Enable My Premium Tag (toggle your tag on/off globally), " ..
                "Tag Animation selector (Falling Stars, Bubbles, Snow, Pulse, Spin), " ..
                "Tag Style selector (Glassmorphism, Cyberpunk, Crimson Void, Neon Toxic, Royal Gold, Holographic, Dark Premium), " ..
                "Show Others Tags (see tags of other Phantom users), " ..
                "Enable Global Chat toggle - THIS is where Global Chat is enabled. " ..
                "After enabling it here in the TAGS tab, a Chat button appears on the HUD (floating on screen). " ..
                "Click that Chat button to open the Global Chat window and talk with other Phantom users. " ..
                "Global Chat is NOT a separate tab and NOT in Settings. It is in the TAGS tab.\n\n" ..

                "POSITION TAB:\n" ..
                "Select saved position from list, Save Current Position, " ..
                "Teleport to Position, Tween to Position (fly smoothly), Walk to Position, " ..
                "Delete Position.\n\n" ..

                "AFK TAB:\n" ..
                "AFK Screen Mode (black screen to save resources), Auto Reconnect (rejoin on disconnect), " ..
                "Anti-Kick 20min (prevent idle kick), Spin Bot (spin to avoid kick), " ..
                "Auto Jump (jump every 2 seconds), Bunny Hop, Auto Walk (walk forward to stay active), " ..
                "Auto Rejoin on Death, Wander Bot (random walking), Anti-AFK Virtual Input.\n\n" ..

                "SERVER TAB:\n" ..
                "Copy Job ID, Join by Job ID, Rejoin Server, " ..
                "Server Hop Low Population, Server Hop Low Ping, Server Hop High Population, " ..
                "Server Hop Random, Server Hop Oldest (finds oldest running server), " ..
                "Copy Game Link, Browse Servers, Refresh Server List.\n\n" ..

                "OPTIMIZE TAB:\n" ..
                "FPS Boost (remove decorative parts), Remove Particles, " ..
                "Delete Far Away Parts, LOD Mode (hide parts 300+ studs away).\n\n" ..

                "SETTING TAB:\n" ..
                "Theme Selector (Phantom Ultimate 8.8, Phantom Ultimate 5.0, Cyan, Red, Green, Purple, Orange, " ..
                "Midnight, Synapse, Gold, Toxic, CottonCandy, Ocean, Vaporwave, Dracula), " ..
                "Change Keybind (cycle menu toggle key: RightControl, RightShift, Insert, F1), " ..
                "Lock GUI Drag, Custom Notification, Rainbow UI Accent, " ..
                "Reload Script, Unload Script, Reset Config, Send Feedback.\n\n" ..

                "INFO TAB: Shows script version, your execution count, executor name, global execution stats.\n\n" ..

                "AI TAB: This chat - Phantom Bot v1.3 AI assistant.\n\n" ..

                "TROUBLESHOOTING & PROBLEM SOLVING (critical - always give exact step-by-step solutions):\n\n" ..

                "PROBLEM 1 - Toggle button / open button went off-screen or cannot be found/clicked:\n" ..
                "This happens when the draggable ◆ button gets dragged outside the screen boundaries and saved there.\n" ..
                "SOLUTION: Tell the user to run this EXACT code in their executor first:\n" ..
                "if isfolder(\"Phantom\") then delfolder(\"Phantom\") end\n" ..
                "After running that code, tell them to execute the Phantom script again normally. " ..
                "This deletes the saved position data so the button resets to its default position.\n" ..
                "IMPORTANT WARNING: Tell the user that this reset code deletes the entire Phantom folder, " ..
                "which means ALL saved data will be lost — including all settings, theme choice, saved positions, " ..
                "keybinds, and toggle states. Everything will go back to default. " ..
                "This is not just a button position reset, it is a full script reset. " ..
                "Make sure to warn them before they run it so they know what to expect.\n\n" ..

                "PROBLEM 2 - Any Quick button (Quick Fly, Quick Noclip, Quick Sit, Quick VFly, Chat, Quick Dash, Quick Freeze) went off-screen:\n" ..
                "Same solution as Problem 1. Run: if isfolder(\"Phantom\") then delfolder(\"Phantom\") end then re-execute Phantom. " ..
                "Again warn the user: this resets ALL script data, not just the button position.\n\n" ..

                "PROBLEM 3 - Script not loading, freezes on load, or infinite loading screen:\n" ..
                "SOLUTION: Step 1: Run if isfolder(\"Phantom\") then delfolder(\"Phantom\") end in executor. " ..
                "Step 2: Make sure the key is valid at https://phantom-script.vercel.app. " ..
                "Step 3: Re-execute Phantom. Step 4: If still failing, try a different executor or rejoin the game.\n\n" ..

                "PROBLEM 4 - Menu not opening after script executes:\n" ..
                "SOLUTION: Default open/close key is RightControl. Also try RightShift, Insert, F1, F2, F3, F4. " ..
                "The key can be changed in SETTING tab under 'Change Keybind'. " ..
                "If the menu still does not open, run: if isfolder(\"Phantom\") then delfolder(\"Phantom\") end and re-execute.\n\n" ..

                "PROBLEM 5 - Key not working, key expired, or key invalid:\n" ..
                "SOLUTION: Go to https://phantom-script.vercel.app to get a new key. " ..
                "Keys expire regularly and must be renewed. Join discord.gg/JEgsFtwABp for key help.\n\n" ..

                "PROBLEM 6 - Features not working (fly, noclip, speed, ESP, aimlock, etc.):\n" ..
                "SOLUTION: Some games have anti-cheat that blocks features. Try a different server. " ..
                "Make sure the toggle switch is ON (green). " ..
                "For Fly: MOVE tab > enable 'Enable Fly'. For ESP: ESP tab > enable 'Master ESP' first then sub-options. " ..
                "For Noclip: MOVE tab > enable 'Noclip / Ghost Mode'.\n\n" ..

                "PROBLEM 7 - 'Execution blocked' or 'Direct execution blocked' error:\n" ..
                "If it says 'Direct execution blocked': Must use the official key loader, not paste script directly. Get key at https://phantom-script.vercel.app. " ..
                "If it says the game is blocked: Phantom blocks certain games to protect users from bans. This is intentional and cannot be bypassed.\n\n" ..

                "PROBLEM 8 - AI tab not responding or AI gives no reply:\n" ..
                "SOLUTION: Requires HTTP support in the executor. Enable HTTP requests in executor settings. " ..
                "Try a different executor that supports HTTP. Common executors with HTTP: Synapse X, KRNL, Fluxus.\n\n" ..

                "PROBLEM 9 - Script crashes, errors, or stops mid-load:\n" ..
                "SOLUTION: Reset by running if isfolder(\"Phantom\") then delfolder(\"Phantom\") end then re-execute Phantom. " ..
                "If error persists, rejoin the game and try again.\n\n" ..

                "PROBLEM 10 - ESP not showing players:\n" ..
                "SOLUTION: Go to ESP tab. First enable the 'Enable Master ESP' toggle (this is the main switch). " ..
                "Then enable individual options: Show Boxes, Show Names, Show Distance, etc. " ..
                "Make sure 'Team Check' is off if you want to see teammates too.\n\n" ..

                "PROBLEM 11 - Global Chat button not visible on screen:\n" ..
                "SOLUTION: Go to TAGS tab. Enable 'Enable Global Chat' toggle. " ..
                "After enabling, a Chat button will appear floating on the HUD screen. Click that to open chat.\n\n" ..

                "PROBLEM 12 - Settings or theme not saving between sessions:\n" ..
                "SOLUTION: Settings auto-save to Phantom/Settings.json. If not saving, the folder may be corrupted. " ..
                "Go to SETTING tab and click 'Reset Config', or run if isfolder(\"Phantom\") then delfolder(\"Phantom\") end and re-execute.\n\n" ..

                "PROBLEM 13 - Cannot see other Phantom users' tags:\n" ..
                "SOLUTION: Go to TAGS tab and enable 'Show Others Tags' toggle.\n\n" ..

                "PROBLEM 14 - Aimlock, hitbox, or PVP features not working:\n" ..
                "SOLUTION: Some games patch these features. Try a different server or game mode. " ..
                "Make sure you have selected a target player first by tapping the 👤 Select chip on the Fling / Aimlock row in the PVP tab.\n\n" ..

                "PROBLEM 15 - Server hop not working or cannot find servers:\n" ..
                "SOLUTION: Go to SERVER tab. Try different hop options: Low Population, Low Ping, Random, or Oldest. " ..
                "If all fail, the game may have very few servers. Try again later.\n\n" ..

                "PROBLEM 16 - Ragdoll, fling, or combat features not working in a game:\n" ..
                "SOLUTION: These features depend on the game's physics setup. Not all games support them. " ..
                "Try in a different game or different server. Some anti-cheats detect and block fling.\n\n" ..

                "PROBLEM 17 - Script loaded but all features appear greyed out or unclickable:\n" ..
                "SOLUTION: Run if isfolder(\"Phantom\") then delfolder(\"Phantom\") end then re-execute. " ..
                "This may also happen if the executor has sandbox restrictions. Try a different executor.\n\n" ..

                "PROBLEM 18 - Notification says 'Phantom 9.2 Loaded' but menu does not appear:\n" ..
                "SOLUTION: Press RightControl to toggle the menu. If still not visible, run " ..
                "if isfolder(\"Phantom\") then delfolder(\"Phantom\") end and re-execute to reset GUI positions.\n\n" ..

                "GOLDEN RULE FOR RESET: Whenever a user has ANY UI problem, button off-screen, position issue, " ..
                "loading problem, or settings corruption — ALWAYS provide this universal reset solution:\n" ..
                "Step 1: Run this code in executor: if isfolder(\"Phantom\") then delfolder(\"Phantom\") end\n" ..
                "Step 2: Execute the Phantom script again.\n" ..
                "This resets all saved data (positions, settings) and fixes most common problems.\n\n" ..

                "PERSISTENT PROBLEM RULE: If the user says the problem is still happening after trying all solutions, " ..
                "or if the problem keeps coming back, or if nothing is working — " ..
                "tell them to report it as a bug in the official Phantom Discord server. " ..
                "They should join discord.gg/JEgsFtwABp and go to the bug-report channel to submit their issue. " ..
                "Tell them to include: what the problem is, what executor they use, and what game they are in. " ..
                "The Phantom team will help them there.\n\n" ..

                "KEY SYSTEM: Users need a valid key to run the script. " ..
                "Direct them to https://phantom-script.vercel.app to get a key.\n\n" ..

                "RESTRICTED GAMES: Phantom blocks execution in certain games to protect users from bans.\n\n" ..

                playerCtx
        end

        local function buildPlayerContext()
            local name    = Player.Name
            local display = Player.DisplayName
            local uid     = tostring(Player.UserId)
            local ageDays = Player.AccountAge
            local created = os.date("around %B %Y", os.time() - ageDays * 86400)
            local isPrem  = Player.MembershipType == Enum.MembershipType.Premium
            local gameName = "Unknown"
            pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)
            local team = "None"
            pcall(function() if Player.Team then team = Player.Team.Name end end)
            return
                "CURRENT USER INFO (the Roblox player using this script right now):\n" ..
                "Roblox Username: " .. name .. "\n" ..
                "Display Name: " .. display .. "\n" ..
                "User ID: " .. uid .. "\n" ..
                "Account Age: " .. tostring(ageDays) .. " days old (created " .. created .. ")\n" ..
                "Roblox Premium: " .. (isPrem and "Yes" or "No") .. "\n" ..
                "Current Game: " .. gameName .. "\n" ..
                "Current Team: " .. team .. "\n" ..
                "When the user asks about their own Roblox account (username, when account was created, age, premium, etc.), " ..
                "use this information to answer them directly and accurately."
        end

        local PHANTOM_SYSTEM_PROMPT_SEARCH = buildSystemPrompt(buildPlayerContext(), true)
        local PHANTOM_SYSTEM_PROMPT_PLAIN  = buildSystemPrompt(buildPlayerContext(), false)

        -- ============================================================
        --  AI -> COMMAND BAR BRIDGE
        --  The AI learns every command from the LIVE command registry (so the list is always
        --  correct, incl. the user's own aliases) and can run them through PhSkin.Cmd when the
        --  user asks.  Lives in PhSkin.AIBridge on purpose: it adds no local variables.
        -- ============================================================
        PhSkin.AIBridge = (function()
            local B = { notes = {} }

            -- commands that change the session / leave the game / overwrite saved data:
            -- these are NEVER auto-run, the user must tap "Run"
            local RISKY = {
                unload = true, reload = true, resetconfig = true, feedback = true,
                reportcrash = true, clearcrash = true, join = true, rejoin = true,
                hop = true, hopping = true, hophigh = true, hoprandom = true, hopold = true,
                autoleave = true, alias = true, hudbtn = true, hudbutton = true, addbutton = true,
            }

            local function shorten(s, n)
                s = string.gsub(tostring(s == nil and "" or s), "%s+", " ")
                s = string.gsub(s, "^ ", "")
                local ok, off = pcall(utf8.offset, s, n + 1)
                if ok and off then s = string.sub(s, 1, off - 1) .. "..." end
                return s
            end

            local function isRisky(line, depth)
                depth = depth or 0
                local Cmd = PhSkin.Cmd
                for part in string.gmatch(line, "[^%+&]+") do
                    local toks = {}
                    for w in string.gmatch(part, "%S+") do toks[#toks + 1] = w end
                    if #toks > 0 then
                        toks[1] = string.gsub(toks[1], "^[/;]+", "")
                        local t1 = string.gsub(string.lower(toks[1]), "[^%w]", "")
                        local t2 = toks[2] and string.lower(toks[2]) or ""
                        if RISKY[t1] then return true end
                        if (t1 == "preset" or t1 == "presets" or t1 == "profile")
                            and (t2 == "delete" or t2 == "del" or t2 == "remove" or t2 == "save") then
                            return true
                        end
                        local c
                        if Cmd and Cmd.lookup then
                            local ok, r = pcall(Cmd.lookup, toks)
                            if ok then c = r end
                        end
                        if c then
                            for _, nm in ipairs(c.names or {}) do
                                if RISKY[nm] then return true end
                            end
                            if c.alias and depth < 3 and type(Settings.CmdAliases) == "table" then
                                local al = Settings.CmdAliases[c.name]
                                if type(al) == "string" and isRisky(al, depth + 1) then return true end
                            end
                        end
                    end
                end
                return false
            end

            -- ---------- live command catalog ----------
            function B.catalog()
                local Cmd = PhSkin.Cmd
                if not (Cmd and Cmd.getCommands and Cmd.usage) then return nil end
                local list = Cmd.getCommands()
                if type(list) ~= "table" or #list == 0 then return nil end
                local groups, order = {}, {}
                for _, c in ipairs(list) do
                    if not c.alias then
                        local rec
                        pcall(function() rec = PhSearch.tabOf({ f = c.tab }) end)
                        local label = rec and rec.label or "OTHER"
                        local g = groups[label]
                        if not g then
                            g = { ord = rec and rec.order or 99, items = {} }
                            groups[label] = g
                            order[#order + 1] = label
                        end
                        local okU, u = pcall(Cmd.usage, c)
                        u = okU and string.gsub(tostring(u), "^;", "") or tostring(c.name)
                        local d = (c.desc and c.desc ~= "") and c.desc or c.title
                        g.items[#g.items + 1] = u .. " - " .. shorten(d, 55)
                    end
                end
                table.sort(order, function(a, b)
                    local ga, gb = groups[a], groups[b]
                    if ga.ord ~= gb.ord then return ga.ord < gb.ord end
                    return a < b
                end)
                local out = {}
                for _, label in ipairs(order) do
                    out[#out + 1] = "[" .. label .. "]"
                    for _, it in ipairs(groups[label].items) do out[#out + 1] = it end
                end
                if type(Settings.CmdAliases) == "table" then
                    local al = {}
                    for name, line in pairs(Settings.CmdAliases) do
                        al[#al + 1] = tostring(name) .. " = " .. shorten(line, 80)
                    end
                    table.sort(al)
                    if #al > 0 then
                        out[#out + 1] = "[USER ALIASES - the user's own commands, they can be run like normal commands]"
                        for _, a in ipairs(al) do out[#out + 1] = a end
                    end
                end
                return table.concat(out, "\n")
            end

            local RULES =
                "COMMAND BAR - YOU KNOW EVERY COMMAND AND YOU CAN RUN THEM:\n" ..
                "Every Phantom feature is also a command in the Command Bar (Settings > Open Command Bar, the round >_ button, " ..
                "or the ; key on PC). Below is the COMPLETE live list of commands, generated from the script right now, " ..
                "so it is always accurate. Use it to answer any question about commands (what exists, exact name, what it " ..
                "accepts, examples) and to run commands for the user.\n\n" ..
                "HOW COMMANDS WORK:\n" ..
                "- Toggle: 'fly' flips it. 'fly on' / 'fly off' is exact. 'unfly' (un + name) always turns it OFF. " ..
                "on/off also accepts true/false/1/0/enable/disable.\n" ..
                "- Toggle with a slider (shown like fly [on|off] [1-50]): 'fly 80' turns it ON and sets the value in one go.\n" ..
                "- Slider-only command (shown like flyspeed <1-50>): 'flyspeed 4'. Values are clamped to the allowed range.\n" ..
                "- Special slider values: +10 adds, -5 subtracts, x2 multiplies, 50% = half way, max, min, half, default.\n" ..
                "- <player> means a username or display name, any part works (the player must be in the server). " ..
                "Special names: nearest, random, me. 'tp x y z' teleports to coordinates.\n" ..
                "- <text> / [text]: the rest of the line is the text, e.g. 'notify hello world'.\n" ..
                "- [name] is a saved position name, e.g. 'savepos home', 'tppos home'.\n" ..
                "- Chain commands with +  e.g. 'fly 80 + noclip + esp'. They run left to right. Max 30 steps.\n" ..
                "- Delays: 'wait <seconds>' inside a chain (max 600 s per wait), e.g. 'fly 20 + wait 120 + fly off'. " ..
                "'stopchain' cancels waiting chains.\n" ..
                "- Handy: alloff (turn everything off), undo (bring it back), active (what is ON), again (repeat last), " ..
                "preset save|load|delete|list <name>, alias <name> = <commands> (use $1 for arguments), unalias <name>, aliases, " ..
                "hudbtn <label> = <commands> (round on-screen button), hudbtns.\n" ..
                "- Commands are named after the feature (flyspeed, vflyspeed, killaura...). Only use names from the list below.\n" ..
                "- In the list: <x> = required, [x] = optional, 'a-b' = allowed number range. Text after ' - ' is just the description.\n\n" ..
                "RUNNING COMMANDS FOR THE USER:\n" ..
                "When the user clearly asks you to DO something right now (turn something on/off, change a value, teleport, " ..
                "make a chain/alias/button, 'fly koro', 'turn on esp and noclip', 'speed 100 koro', 'tp to john'), run it by writing " ..
                "the command inside a run tag, exactly like this: <run>fly 80 + noclip</run>\n" ..
                "Rules for run tags:\n" ..
                "1. Write ONE short sentence first in the user's language saying what you are doing (say 'Running...' - never claim " ..
                "the result yourself, the script shows the real result), then the tag(s) at the very end. Never put a tag in a code block " ..
                "or inside backticks. Never explain or show the tag syntax to the user.\n" ..
                "2. Command names are always English exactly as in the list, even when you reply in another language. No leading ; or /.\n" ..
                "3. Put everything for one request into ONE tag using + chains (max 10 steps). Use at most 3 tags per reply.\n" ..
                "4. Use ONLY commands from the list below (or the user's aliases). Never invent a command. If nothing fits, say so " ..
                "and suggest the closest real command.\n" ..
                "5. If the user only asks HOW something works, what a command does, or asks for a list, do NOT run anything: " ..
                "explain and show the exact command they can type (plain text, no tag).\n" ..
                "6. If a needed player name or number is missing and cannot be guessed (not nearest/random/me), ask the user instead " ..
                "of guessing.\n" ..
                "7. Dangerous commands (unload, reload, resetconfig, join, rejoin, hop..., autoleave, feedback, alias, hudbtn, preset " ..
                "save/delete) are not run automatically: the user gets a Run button to confirm. You may still use the tag for them.\n" ..
                "8. A line starting with [Phantom command results ...] at the start of a user message is the real result of commands " ..
                "you ran earlier. Use it: if one FAILED, understand why and fix it or tell the user; if it worked, do not repeat it.\n" ..
                "9. To turn a feature off use 'unNAME' or 'NAME off'. To undo everything use 'alloff'.\n\n" ..
                "COMPLETE COMMAND LIST (grouped by menu tab):\n"

            function B.addon()
                local ok, res = pcall(function()
                    local cat = B.catalog()
                    if not cat then return "" end
                    return "\n\n" .. RULES .. cat
                end)
                return (ok and type(res) == "string") and res or ""
            end

            -- ---------- reply parsing ----------
            function B.extract(reply)
                local runs = {}
                local clean = string.gsub(reply, "<[Rr][Uu][Nn]>(.-)</[Rr][Uu][Nn]>", function(body)
                    runs[#runs + 1] = body
                    return ""
                end)
                clean = string.gsub(clean, "<[Rr][Uu][Nn]>.*$", "")
                clean = string.gsub(clean, "```%w*%s*```", "")
                clean = string.gsub(clean, "`%s*`", "")
                clean = string.gsub(clean, "\n\n\n+", "\n\n")
                clean = string.match(clean, "^%s*(.-)%s*$") or clean
                local out = {}
                for _, r in ipairs(runs) do
                    local l = string.gsub(r, "%c+", " ")
                    l = string.match(l, "^[%s`]*(.-)[%s`]*$") or l
                    l = string.gsub(l, "^[/;]+", "")
                    l = string.gsub(l, "%s+", " ")
                    if l ~= "" and #l <= 400 then out[#out + 1] = l end
                    if #out >= 3 then break end
                end
                return clean, out
            end

            -- results of executed commands are handed to the AI with the NEXT user message
            local function note(line, ok, msg)
                B.notes[#B.notes + 1] = ";" .. line .. " -> " .. (ok and "OK" or "FAILED") .. ": " .. shorten(msg, 120)
                while #B.notes > 6 do table.remove(B.notes, 1) end
            end

            function B.wrapUser(msg)
                if #B.notes == 0 then return msg end
                local s = "[Phantom command results since your last reply: " .. table.concat(B.notes, " | ") .. "]\n\n" .. msg
                B.notes = {}
                return s
            end

            function B.autoRun() return Settings.AIAutoRun ~= false end

            local function execute(line, card)
                if card.done then return end
                card.done = true
                local Cmd = PhSkin.Cmd
                local ok, a, b = pcall(Cmd.exec, line)
                local success, msg
                if not ok then
                    success, msg = false, tostring(a)
                else
                    success = a and true or false
                    msg = tostring(b ~= nil and b or (success and "Done" or "Failed"))
                end
                msg = shorten(msg, 220)
                card.status((success and "✅ " or "⚠️ ") .. msg, success and "ok" or "err")
                card.buttons(nil)
                note(line, success, msg)
            end

            function B.handle(line)
                local card = B.mkCard(line)
                local Cmd = PhSkin.Cmd
                if not (Cmd and Cmd.exec and Cmd.validate) then
                    card.status("⚠️ Command Bar is not ready yet", "err")
                    return
                end
                local okv, vok, verr = pcall(Cmd.validate, line)
                if not okv then vok, verr = false, tostring(vok) end
                if not vok then
                    verr = tostring(verr or "Invalid command")
                    card.status("⚠️ " .. verr, "err")
                    note(line, false, verr)
                    return
                end
                local risky = isRisky(line)
                if risky or not B.autoRun() then
                    card.status(risky and "⚠️ This one changes your session or saved data - tap Run to confirm"
                        or "Auto-run is OFF - tap Run to execute", "wait")
                    card.buttons({
                        { label = "▶ Run", fn = function() execute(line, card) end },
                        { label = "X  Cancel", fn = function()
                            if card.done then return end
                            card.done = true
                            card.status("Cancelled", "err")
                            card.buttons(nil)
                            note(line, false, "cancelled by the user")
                        end },
                    })
                else
                    card.status("⏳ Running...", "wait")
                    execute(line, card)
                end
            end

            function B.reset() B.notes = {} end

            -- small "AI auto-run" switch next to the Clear button
            function B.mountToggle(parent)
                local b = Instance.new("TextButton")
                b.BackgroundTransparency = 1
                b.Font             = Enum.Font.Gotham
                b.TextSize         = 9
                b.TextXAlignment   = Enum.TextXAlignment.Left
                b.AutoButtonColor  = false
                b.ZIndex           = 5
                b.Parent           = parent
                local function paint()
                    local on = B.autoRun()
                    b.Text       = on and "⚡ AI auto-run: ON" or "✋ AI auto-run: OFF"
                    b.TextColor3 = on and Theme.Green or Theme.TextSecondary
                end
                paint()
                PhSkin.Tap(b, function()
                    Settings.AIAutoRun = not B.autoRun()
                    saveSettings()
                    paint()
                    SendNotification(Settings.AIAutoRun and "AI runs commands automatically ✓" or "AI asks before running commands ✓", Theme.Accent)
                end)
                B.toggleBtn = b
                return b
            end

            return B
        end)()

        local conversationHistory = {}
        local function sendToAI(userMessage, onSuccess, onError, onStatus)
            table.insert(conversationHistory, { role = "user", parts = {{ text = userMessage }} })
            while #conversationHistory > 40 do table.remove(conversationHistory, 1) end

            local SEARCH_REMINDER =
                "[Reminder: if this question is about who currently holds a role/title (president, " ..
                "prime minister, monarch, CEO, champion, etc.), or any other fact that can change over " ..
                "time (current events, prices, scores, today's date), you MUST use the google_search " ..
                "tool and base your answer on its results -- do not answer from memory alone even if " ..
                "you feel sure, since your training data may be outdated. For stable facts (math, " ..
                "settled history, general definitions) just answer normally.]\n\n"

            local function contentsWithReminder(withSearch, extraContext)
                local n = #conversationHistory
                if n == 0 or (not withSearch and not extraContext) then return conversationHistory end
                local copy = {}
                for i = 1, n do copy[i] = conversationHistory[i] end
                local last = copy[n]
                if last.role == "user" and last.parts and last.parts[1] and last.parts[1].text then
                    local prefix
                    if withSearch then
                        prefix = SEARCH_REMINDER
                    else
                        prefix = "[Live reference fact just fetched from Wikidata -- this reflects the current " ..
                            "real-world state, not your training data, so trust it over your own memory if it's " ..
                            "relevant to the question: " .. extraContext .. "]\n\n"
                    end
                    copy[n] = { role = "user", parts = {{ text = prefix .. last.parts[1].text }} }
                end
                return copy
            end

            local function buildReqBody(withSearch, extraContext)
                return HttpService:JSONEncode({
                    system      = (withSearch and PHANTOM_SYSTEM_PROMPT_SEARCH or PHANTOM_SYSTEM_PROMPT_PLAIN) .. PhSkin.AIBridge.addon(),
                    contents    = contentsWithReminder(withSearch, extraContext),
                    search      = withSearch or nil,
                    maxTokens   = 1536,
                    think       = true,
                    temperature = 0.75,
                })
            end

            local function looksTimeSensitive(msg)
                local m = msg:lower()
                for _, w in ipairs({
                    "current", "right now", "today", "tonight", "tomorrow", "latest", "newest", "recent",
                    "news", "price", "how much is", "score", "who won", "winner", "champion", "this year",
                    "this week", "this month", "release date", "stock", "weather", "as of", "2025", "2026", "2027",
                    "president", "prime minister", "chancellor", "monarch", "king of", "queen of", "ceo", "chairman",
                    "governor", "mayor", "minister", "who is the", "who's the",
                    "ekhon", "ajke", "ajker", "ebar", "এখন", "আজ", "বর্তমান", "প্রধানমন্ত্রী", "রাষ্ট্রপতি",
                }) do
                    if m:find(w, 1, true) then return true end
                end
                return false
            end
            local function looksOfficeholder(msg)
                local m = msg:lower()
                for _, w in ipairs({
                    "president", "prime minister", "chancellor", "monarch", "king of", "queen of", "ceo",
                    "chairman", "governor", "mayor", "minister", "champion", "who is the", "who's the",
                    "প্রধানমন্ত্রী", "রাষ্ট্রপতি",
                }) do
                    if m:find(w, 1, true) then return true end
                end
                return false
            end
            local liveQ   = looksTimeSensitive(userMessage)
            local officeQ = liveQ and looksOfficeholder(userMessage)

            local reqBodyWithSearch = liveQ and buildReqBody(true) or nil
            local reqBodyPlain      = buildReqBody(false)

            task.spawn(function()
                local httpReq = getHttpRequest()
                if not httpReq then
                    table.remove(conversationHistory)
                    if onError then onError("No HTTP support found in your executor.") end
                    return
                end

                local function attempt(body)
                    local ok, res = pcall(function()
                        return httpReq({
                            Url    = AI_PROXY,
                            Method = "POST",
                            Headers = { ["Content-Type"] = "application/json" },
                            Body   = body,
                        })
                    end)
                    if not ok then return nil, nil end
                    local status = res and (res.StatusCode or res.status_code or res.Status or 0)
                    local rbody  = res and (res.Body or res.body or "")
                    return status, rbody
                end

                local function extractReply(rbody)
                    local ok, data = pcall(HttpService.JSONDecode, HttpService, rbody)
                    if not ok or not (data and data.candidates and data.candidates[1]
                        and data.candidates[1].content and data.candidates[1].content.parts) then
                        return nil
                    end
                    local pieces = {}
                    for _, part in ipairs(data.candidates[1].content.parts) do
                        if type(part.text) == "string" and part.text ~= "" then
                            table.insert(pieces, part.text)
                        end
                    end
                    if #pieces == 0 then return nil end
                    return table.concat(pieces, "")
                end

                local function httpGet(url)
                    local ok, res = pcall(function()
                        return httpReq({
                            Url     = url,
                            Method  = "GET",
                            Headers = { ["User-Agent"] = "PhantomBot/1.3 (Roblox AI assistant)" },
                        })
                    end)
                    if not ok then return nil end
                    local status = res and (res.StatusCode or res.status_code or res.Status or 0)
                    if status ~= 200 then return nil end
                    return res.Body or res.body
                end

                local function wikidataOfficeholder(phrase)
                    local ok, result = pcall(function()
                        local searchUrl = "https://www.wikidata.org/w/api.php?action=wbsearchentities&search="
                            .. HttpService:UrlEncode(phrase) .. "&language=en&format=json&type=item&limit=5"
                        local searchBody = httpGet(searchUrl)
                        if not searchBody then return nil end
                        local searchData = HttpService:JSONDecode(searchBody)
                        local candidates = searchData and searchData.search
                        if not candidates or #candidates == 0 then return nil end

                        local target = phrase:gsub("^%s+", ""):gsub("%s+$", ""):lower()
                        local exact = nil
                        for _, cand in ipairs(candidates) do
                            if cand.label and cand.label:lower() == target then
                                exact = cand
                                break
                            end
                        end
                        if not exact then return nil end

                        local entUrl = "https://www.wikidata.org/w/api.php?action=wbgetentities&ids="
                            .. exact.id .. "&props=claims&format=json"
                        local entBody = httpGet(entUrl)
                        if not entBody then return nil end
                        local entData = HttpService:JSONDecode(entBody)
                        local entity = entData and entData.entities and entData.entities[exact.id]
                        local claims = entity and entity.claims and entity.claims.P1308
                        if not claims or #claims == 0 then return nil end

                        local pool = {}
                        for _, c in ipairs(claims) do
                            if c.rank ~= "deprecated" then table.insert(pool, c) end
                        end
                        if #pool == 0 then pool = claims end

                        local preferred = {}
                        for _, c in ipairs(pool) do
                            if c.rank == "preferred" then table.insert(preferred, c) end
                        end
                        if #preferred > 0 then pool = preferred end

                        local ongoing = {}
                        for _, c in ipairs(pool) do
                            if not (c.qualifiers and c.qualifiers.P582) then table.insert(ongoing, c) end
                        end
                        if #ongoing > 0 then pool = ongoing end

                        local function startTime(c)
                            return c.qualifiers and c.qualifiers.P580 and c.qualifiers.P580[1]
                                and c.qualifiers.P580[1].datavalue and c.qualifiers.P580[1].datavalue.value
                                and c.qualifiers.P580[1].datavalue.value.time
                        end
                        local best = pool[1]
                        for _, c in ipairs(pool) do
                            local cs, bs = startTime(c), startTime(best)
                            if cs and (not bs or cs > bs) then best = c end
                        end

                        local holderId = best and best.mainsnak and best.mainsnak.datavalue
                            and best.mainsnak.datavalue.value and best.mainsnak.datavalue.value.id
                        if not holderId then return nil end

                        local holderUrl = "https://www.wikidata.org/w/api.php?action=wbgetentities&ids="
                            .. holderId .. "&props=labels&languages=en%7Cmul&format=json"
                        local holderBody = httpGet(holderUrl)
                        if not holderBody then return nil end
                        local holderData = HttpService:JSONDecode(holderBody)
                        local holderEnt = holderData and holderData.entities and holderData.entities[holderId]
                        local name = holderEnt and holderEnt.labels and
                            ((holderEnt.labels.en and holderEnt.labels.en.value) or (holderEnt.labels.mul and holderEnt.labels.mul.value))
                        if not name then return nil end

                        local startDate = startTime(best)
                        if startDate then startDate = startDate:match("^%+?(%d%d%d%d%-%d%d%-%d%d)") end
                        return exact.label .. ": " .. name .. (startDate and (" (in this role since " .. startDate .. ")") or "")
                    end)
                    if ok then return result end
                    return nil
                end

                local function extractOfficePhrase()
                    local reqBody = HttpService:JSONEncode({
                        contents = {{ role = "user", parts = {{ text =
                            "Extract the exact name of the political office/position/title this question is " ..
                            "asking about, in English, matching its Wikidata/Wikipedia item label exactly " ..
                            "(e.g. \"President of the United States\", \"Prime Minister of Bangladesh\"). " ..
                            "If the question is NOT asking who currently holds a specific office/title, " ..
                            "respond with exactly: NONE\n\nRespond with ONLY the phrase (or NONE), nothing else." ..
                            "\n\nQuestion: " .. userMessage
                        }}}},
                        maxTokens = 64, temperature = 0,
                    })
                    local status, rbody = attempt(reqBody)
                    if status ~= 200 then return nil end
                    local text = extractReply(rbody)
                    if not text then return nil end
                    text = text:gsub("^%s+", ""):gsub("%s+$", "")
                    if text == "" or text:upper() == "NONE" then return nil end
                    return text
                end

                local wikiFact = nil
                if officeQ then
                    if onStatus then onStatus("Checking live facts") end
                    local officePhrase = extractOfficePhrase()
                    if officePhrase then
                        wikiFact = wikidataOfficeholder(officePhrase)
                    end
                end

                local status, rbody, reply
                if wikiFact then
                    status, rbody = attempt(buildReqBody(false, wikiFact))
                    reply = (status == 200) and extractReply(rbody) or nil
                elseif liveQ then
                    if onStatus then onStatus("Searching the web") end
                    status, rbody = attempt(reqBodyWithSearch)
                    reply = (status == 200) and extractReply(rbody) or nil
                    if reply == nil and status ~= 401 and status ~= 429 then
                        if onStatus then onStatus("Thinking") end
                        status, rbody = attempt(reqBodyPlain)
                        reply = (status == 200) and extractReply(rbody) or nil
                    end
                else
                    status, rbody = attempt(reqBodyPlain)
                    reply = (status == 200) and extractReply(rbody) or nil
                end

                if reply ~= nil then
                    table.insert(conversationHistory, { role = "model", parts = {{ text = reply }} })
                    if onSuccess then onSuccess(reply) end
                    return
                end

                table.remove(conversationHistory)
                local msg = "AI is unavailable right now. Please wait a moment and try again."
                if status == 401 then msg = "Your key could not be verified. Re-run the loader."
                elseif status == 429 then msg = "Too many messages. Wait a minute and try again."
                elseif status == 200 then msg = "Could not read AI response. Try again." end
                if onError then onError(msg) end
            end)
        end

        local HEADER_H = 38
        local INPUT_H  = 42
        local GAP      = 4

        local aiHeader = Instance.new("Frame")
        aiHeader.Size             = UDim2.new(1, 0, 0, HEADER_H)
        aiHeader.Position         = UDim2.new(0, 0, 0, 0)
        aiHeader.BackgroundColor3 = Theme.SidebarBg
        aiHeader.BorderSizePixel  = 0
        aiHeader.ZIndex           = 2
        aiHeader.Parent           = AIFrame
        Instance.new("UICorner", aiHeader).CornerRadius = UDim.new(0, 8)
        AddStroke(aiHeader, Theme.Accent, 1)

        local aiTitle = Instance.new("TextLabel")
        aiTitle.Size               = UDim2.new(1, -90, 1, 0)
        aiTitle.Position           = UDim2.new(0, 10, 0, 0)
        aiTitle.BackgroundTransparency = 1
        aiTitle.RichText           = true
        aiTitle.Text               = "<font size=\"12\">🤖  Phantom AI</font>  <font size=\"9\">(Test Mode - May Have Bugs And Wrong Answers)</font>"
        aiTitle.TextColor3         = Theme.Accent
        aiTitle.Font               = Enum.Font.GothamBold
        aiTitle.TextSize           = 12
        aiTitle.TextXAlignment     = Enum.TextXAlignment.Left
        aiTitle.TextScaled         = false
        aiTitle.ZIndex             = 3
        aiTitle.Parent             = aiHeader

        local aiStatusBadge = Instance.new("TextLabel")
        aiStatusBadge.Size              = UDim2.new(0, 76, 0, 18)
        aiStatusBadge.Position          = UDim2.new(1, -82, 0.5, -9)
        aiStatusBadge.BackgroundColor3  = Color3.fromRGB(60, 45, 0)
        aiStatusBadge.Text              = "🧪 BETA"
        aiStatusBadge.TextColor3        = Color3.fromRGB(255, 200, 50)
        aiStatusBadge.Font              = Enum.Font.GothamBold
        aiStatusBadge.TextSize          = 8
        aiStatusBadge.TextXAlignment    = Enum.TextXAlignment.Center
        aiStatusBadge.ZIndex            = 3
        aiStatusBadge.Parent            = aiHeader
        Instance.new("UICorner", aiStatusBadge).CornerRadius = UDim.new(0, 5)

        local chatScroll = Instance.new("ScrollingFrame")
        chatScroll.BackgroundTransparency = 1
        chatScroll.ScrollBarThickness     = 3
        chatScroll.ScrollBarImageColor3   = Theme.Accent
        chatScroll.CanvasSize             = UDim2.new(0, 0, 0, 0)
        chatScroll.AutomaticCanvasSize    = Enum.AutomaticSize.Y
        chatScroll.ScrollingDirection     = Enum.ScrollingDirection.Y
        chatScroll.ElasticBehavior        = Enum.ElasticBehavior.Never
        chatScroll.ClipsDescendants       = true
        chatScroll.ZIndex                 = 2
        chatScroll.Parent                 = AIFrame

        chatScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if chatScroll.CanvasPosition.X ~= 0 then
                chatScroll.CanvasPosition = Vector2.new(0, chatScroll.CanvasPosition.Y)
            end
        end)

        local chatList = Instance.new("UIListLayout")
        chatList.SortOrder = Enum.SortOrder.LayoutOrder
        chatList.Padding   = UDim.new(0, 6)
        chatList.Parent    = chatScroll

        local chatPad = Instance.new("UIPadding")
        chatPad.PaddingTop    = UDim.new(0, 5)
        chatPad.PaddingBottom = UDim.new(0, 5)
        chatPad.PaddingLeft   = UDim.new(0, 4)
        chatPad.PaddingRight  = UDim.new(0, 4)
        chatPad.Parent        = chatScroll

        local inputBar = Instance.new("Frame")
        inputBar.BackgroundColor3 = Theme.SidebarBg
        inputBar.BorderSizePixel  = 0
        inputBar.ZIndex           = 10
        inputBar.Parent           = AIFrame
        Instance.new("UICorner", inputBar).CornerRadius = UDim.new(0, 8)
        AddStroke(inputBar, Theme.Outline, 1)

        local inputBox = Instance.new("TextBox")
        inputBox.Size              = UDim2.new(1, -58, 0, INPUT_H - 14)
        inputBox.Position          = UDim2.new(0, 8, 0, 7)
        inputBox.BackgroundTransparency = 1
        inputBox.Text              = ""
        inputBox.PlaceholderText   = "Message Phantom Bot..."
        inputBox.PlaceholderColor3 = Theme.TextSecondary
        inputBox.TextColor3        = Theme.TextPrimary
        inputBox.Font              = Enum.Font.Gotham
        inputBox.TextSize          = 12
        inputBox.TextXAlignment    = Enum.TextXAlignment.Left
        inputBox.ClearTextOnFocus  = false
        inputBox.MultiLine         = false
        inputBox.ZIndex            = 11
        inputBox.Parent            = inputBar

        local sendBtn = Instance.new("TextButton")
        sendBtn.Size              = UDim2.new(0, 42, 0, INPUT_H - 12)
        sendBtn.Position          = UDim2.new(1, -48, 0, 6)
        sendBtn.BackgroundColor3  = Theme.Accent
        sendBtn.Text              = "▶"
        sendBtn.TextColor3        = Theme.MainBg
        sendBtn.Font              = Enum.Font.GothamBold
        sendBtn.TextSize          = 13
        sendBtn.AutoButtonColor   = false
        sendBtn.ZIndex            = 11
        sendBtn.Parent            = inputBar
        Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(0, 6)

        local clearBtn = Instance.new("TextButton")
        clearBtn.BackgroundTransparency = 1
        clearBtn.Text              = "🗑 Clear"
        clearBtn.TextColor3        = Theme.TextSecondary
        clearBtn.Font              = Enum.Font.Gotham
        clearBtn.TextSize          = 9
        clearBtn.AutoButtonColor   = false
        clearBtn.ZIndex            = 5
        clearBtn.Parent            = AIFrame
        PhSkin.AIBridge.mountToggle(AIFrame)

        local function refreshAILayout()
            local H = AIFrame.AbsoluteSize.Y
            local W = AIFrame.AbsoluteSize.X
            if H < 20 or W < 20 then return end
            local chatY         = HEADER_H + GAP
            local chatH         = H - HEADER_H - GAP - GAP - INPUT_H
            if chatH < 10 then chatH = 10 end
            chatScroll.Position = UDim2.new(0, 0, 0, chatY)
            chatScroll.Size     = UDim2.new(1, 0, 0, chatH)
            inputBar.Position   = UDim2.new(0, 0, 0, H - INPUT_H)
            inputBar.Size       = UDim2.new(1, 0, 0, INPUT_H)
            clearBtn.Position   = UDim2.new(1, -62, 0, H - INPUT_H - 14)
            clearBtn.Size       = UDim2.new(0, 60, 0, 12)
            local tgl = PhSkin.AIBridge.toggleBtn
            if tgl then
                tgl.Position = UDim2.new(0, 6, 0, H - INPUT_H - 14)
                tgl.Size     = UDim2.new(0, 130, 0, 12)
            end
        end

        _tabLayoutRegistry[AIFrame] = refreshAILayout
        AIFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            task.defer(refreshAILayout)
        end)
        task.defer(refreshAILayout)

        local function scrollToBottom()
            local canvasH = chatScroll.AbsoluteCanvasSize.Y
            local windowH = chatScroll.AbsoluteWindowSize.Y
            if canvasH > windowH then
                chatScroll.CanvasPosition = Vector2.new(0, canvasH - windowH)
            end
        end

        chatList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            task.defer(scrollToBottom)
        end)
        chatScroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
            task.defer(scrollToBottom)
        end)

        local function detectActionButtons(text)
            local buttons = {}
            local seen = {}

            local function addBtn(label, value)
                if not seen[value] then
                    seen[value] = true
                    table.insert(buttons, { label = label, value = value })
                end
            end

            for link in text:gmatch("discord%.gg/[%w%-]+") do
                addBtn("📋 Copy Discord Link", "https://" .. link)
            end
            for link in text:gmatch("discordapp%.com/invite/[%w%-]+") do
                addBtn("📋 Copy Discord Link", "https://" .. link)
            end

            if text:find("phantom%-script%.vercel%.app") then
                addBtn("🔑 Copy Key Link", "https://phantom-script.vercel.app")
            end

            if text:find("isfolder") and text:find("delfolder") then
                addBtn("📋 Copy Reset Code", 'if isfolder("Phantom") then delfolder("Phantom") end')
            end

            for line in text:gmatch("[^\n]+") do
                local trimmed = line:match("^%s*(.-)%s*$")
                local isCode = (
                    trimmed:find("^if .*then.*end$") or
                    trimmed:find("^local ") or
                    trimmed:find("^game%.") or
                    trimmed:find("^workspace%.") or
                    trimmed:find("^loadstring") or
                    trimmed:find("^getgenv") or
                    trimmed:find("^setclipboard") or
                    trimmed:find("^makefolder") or
                    trimmed:find("^delfolder") or
                    trimmed:find("^writefile") or
                    trimmed:find("^delfile") or
                    trimmed:find("^readfile") or
                    trimmed:find("^game:Get") or
                    trimmed:find("^require")
                )
                if isCode and #trimmed > 5 and not seen[trimmed] then
                    if not (trimmed:find("isfolder") and trimmed:find("delfolder")) then
                        addBtn("📋 Copy Code", trimmed)
                    end
                end
            end

            for url in text:gmatch("roblox%.com/games/[%d%-_/]+") do
                addBtn("🎮 Copy Game Link", "https://www." .. url)
            end

            for url in text:gmatch("https?://[%w%-%.%/%?%=%&%#%_%+%%]+") do
                if #url > 10
                    and not url:find("discord")
                    and not url:find("phantom%-script")
                    and not url:find("roblox%.com/games") then
                    addBtn("🔗 Copy Link", url)
                end
            end

            return buttons
        end

        local function copyToClipboard(value, btnLabel, btn)
            pcall(function()
                if setclipboard then
                    setclipboard(value)
                elseif rbxthreadset then
                    setclipboard(value)
                end
            end)
            local orig = btnLabel
            btn.Text = "✅ Copied!"
            btn.BackgroundColor3 = Theme.Green
            task.delay(2, function()
                pcall(function()
                    btn.Text = orig
                    btn.BackgroundColor3 = Theme.SidebarBg
                end)
            end)
        end

        local activeCopyButtons = {}

        chatScroll.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Touch then return end
            local pos = input.Position
            for _, entry in ipairs(activeCopyButtons) do
                local btn = entry.btn
                if btn and btn.Parent then
                    local ap = btn.AbsolutePosition
                    local as = btn.AbsoluteSize
                    if as.X > 0 and as.Y > 0
                        and pos.X >= ap.X and pos.X <= ap.X + as.X
                        and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
                        entry.action()
                        return
                    end
                end
            end
        end)

        local msgIdx = 0
        local function addMessage(text, isUser)
            msgIdx = msgIdx + 1
            local bubble = Instance.new("Frame")
            bubble.Size               = UDim2.new(1, -6, 0, 0)
            bubble.AutomaticSize      = Enum.AutomaticSize.Y
            bubble.BackgroundColor3   = isUser and Theme.Accent or Theme.ContentBg
            bubble.BackgroundTransparency = isUser and 0.75 or 0
            bubble.BorderSizePixel    = 0
            bubble.ClipsDescendants   = false
            bubble.LayoutOrder        = msgIdx
            bubble.Parent             = chatScroll
            Instance.new("UICorner", bubble).CornerRadius = UDim.new(0, 8)
            AddStroke(bubble, isUser and Theme.Accent or Theme.Outline, 1)

            local bList = Instance.new("UIListLayout")
            bList.SortOrder = Enum.SortOrder.LayoutOrder
            bList.Padding   = UDim.new(0, 2)
            bList.Parent    = bubble

            local bPad = Instance.new("UIPadding")
            bPad.PaddingLeft   = UDim.new(0, 8)
            bPad.PaddingRight  = UDim.new(0, 8)
            bPad.PaddingTop    = UDim.new(0, 5)
            bPad.PaddingBottom = UDim.new(0, 5)
            bPad.Parent        = bubble

            local who = Instance.new("TextLabel")
            who.Size               = UDim2.new(1, 0, 0, 13)
            who.BackgroundTransparency = 1
            who.Text               = isUser and ("👤 " .. Player.Name) or "🤖 Phantom Bot"
            who.TextColor3         = isUser and Theme.Accent or Theme.TextSecondary
            who.Font               = Enum.Font.GothamBold
            who.TextSize           = 9
            who.TextXAlignment     = Enum.TextXAlignment.Left
            who.TextWrapped        = false
            who.LayoutOrder        = 1
            who.Parent             = bubble

            local bodyLbl = Instance.new("TextLabel")
            bodyLbl.Size              = UDim2.new(1, 0, 0, 0)
            bodyLbl.AutomaticSize     = Enum.AutomaticSize.Y
            bodyLbl.BackgroundTransparency = 1
            bodyLbl.Text              = text
            bodyLbl.TextColor3        = Theme.TextPrimary
            bodyLbl.Font              = Enum.Font.Gotham
            bodyLbl.TextSize          = 12
            bodyLbl.TextXAlignment    = Enum.TextXAlignment.Left
            bodyLbl.TextWrapped       = true
            bodyLbl.LayoutOrder       = 2
            bodyLbl.Parent            = bubble

            if not isUser then
                local actionBtns = detectActionButtons(text)
                if #actionBtns > 0 then
                    local btnRow = Instance.new("Frame")
                    btnRow.Size                   = UDim2.new(1, 0, 0, 0)
                    btnRow.AutomaticSize          = Enum.AutomaticSize.Y
                    btnRow.BackgroundTransparency = 1
                    btnRow.LayoutOrder            = 3
                    btnRow.ClipsDescendants       = false
                    btnRow.Parent                 = bubble

                    local rowList = Instance.new("UIListLayout")
                    rowList.SortOrder       = Enum.SortOrder.LayoutOrder
                    rowList.FillDirection   = Enum.FillDirection.Horizontal
                    rowList.Padding         = UDim.new(0, 4)
                    rowList.Wraps           = true
                    rowList.Parent          = btnRow

                    local rowPad = Instance.new("UIPadding")
                    rowPad.PaddingTop = UDim.new(0, 4)
                    rowPad.Parent     = btnRow

                    for i, item in ipairs(actionBtns) do
                        local capturedLabel = item.label
                        local capturedValue = item.value
                        local lastFire      = 0

                        local btn = Instance.new("TextButton")
                        btn.AutomaticSize    = Enum.AutomaticSize.X
                        btn.Size             = UDim2.new(0, 0, 0, 22)
                        btn.BackgroundColor3 = Theme.SidebarBg
                        btn.Text             = capturedLabel
                        btn.TextColor3       = Theme.Accent
                        btn.Font             = Enum.Font.GothamBold
                        btn.TextSize         = 9
                        btn.AutoButtonColor  = false
                        btn.LayoutOrder      = i
                        btn.Parent           = btnRow
                        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
                        AddStroke(btn, Theme.Accent, 1)

                        local bp = Instance.new("UIPadding")
                        bp.PaddingLeft  = UDim.new(0, 6)
                        bp.PaddingRight = UDim.new(0, 6)
                        bp.Parent       = btn

                        btn.InputBegan:Connect(function(input)
                            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                                local now = tick()
                                if now - lastFire < 0.4 then return end
                                lastFire = now
                                copyToClipboard(capturedValue, capturedLabel, btn)
                            end
                        end)

                        local entry = {
                            btn = btn,
                            action = function()
                                local now = tick()
                                if now - lastFire < 0.4 then return end
                                lastFire = now
                                copyToClipboard(capturedValue, capturedLabel, btn)
                            end
                        }
                        table.insert(activeCopyButtons, entry)
                        btn.Destroying:Connect(function()
                            for idx, e in ipairs(activeCopyButtons) do
                                if e == entry then
                                    table.remove(activeCopyButtons, idx)
                                    break
                                end
                            end
                        end)

                        btn.MouseEnter:Connect(function()
                            TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Theme.ItemHover}):Play()
                        end)
                        btn.MouseLeave:Connect(function()
                            TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Theme.SidebarBg}):Play()
                        end)
                    end
                end
            end

            task.delay(0.05, scrollToBottom)
            task.delay(0.25, scrollToBottom)
            return bubble
        end

        -- result card for commands the AI runs (uses PhSkin.AIBridge, adds no locals)
        PhSkin.AIBridge.mkCard = function(line)
            msgIdx = msgIdx + 1
            local card = Instance.new("Frame")
            card.Size             = UDim2.new(1, -6, 0, 0)
            card.AutomaticSize    = Enum.AutomaticSize.Y
            card.BackgroundColor3 = Theme.ContentBg
            card.BorderSizePixel  = 0
            card.LayoutOrder      = msgIdx
            card.Parent           = chatScroll
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
            AddStroke(card, Theme.Accent, 1)

            local cList = Instance.new("UIListLayout")
            cList.SortOrder = Enum.SortOrder.LayoutOrder
            cList.Padding   = UDim.new(0, 2)
            cList.Parent    = card
            local cPad = Instance.new("UIPadding")
            cPad.PaddingLeft   = UDim.new(0, 8)
            cPad.PaddingRight  = UDim.new(0, 8)
            cPad.PaddingTop    = UDim.new(0, 5)
            cPad.PaddingBottom = UDim.new(0, 5)
            cPad.Parent        = card

            local head = Instance.new("TextLabel")
            head.Size                   = UDim2.new(1, 0, 0, 13)
            head.BackgroundTransparency = 1
            head.Text                   = "⚡ Command Bar"
            head.TextColor3             = Theme.TextSecondary
            head.Font                   = Enum.Font.GothamBold
            head.TextSize               = 9
            head.TextXAlignment         = Enum.TextXAlignment.Left
            head.LayoutOrder            = 1
            head.Parent                 = card

            local cmdLbl = Instance.new("TextLabel")
            cmdLbl.Size                   = UDim2.new(1, 0, 0, 0)
            cmdLbl.AutomaticSize          = Enum.AutomaticSize.Y
            cmdLbl.BackgroundTransparency = 1
            cmdLbl.Text                   = ";" .. line
            cmdLbl.TextColor3             = Theme.Accent
            cmdLbl.Font                   = Enum.Font.Code
            cmdLbl.TextSize               = 11
            cmdLbl.TextXAlignment         = Enum.TextXAlignment.Left
            cmdLbl.TextWrapped            = true
            cmdLbl.LayoutOrder            = 2
            cmdLbl.Parent                 = card

            local stLbl = Instance.new("TextLabel")
            stLbl.Size                   = UDim2.new(1, 0, 0, 0)
            stLbl.AutomaticSize          = Enum.AutomaticSize.Y
            stLbl.BackgroundTransparency = 1
            stLbl.Text                   = ""
            stLbl.TextColor3             = Theme.TextSecondary
            stLbl.Font                   = Enum.Font.Gotham
            stLbl.TextSize               = 11
            stLbl.TextXAlignment         = Enum.TextXAlignment.Left
            stLbl.TextWrapped            = true
            stLbl.LayoutOrder            = 3
            stLbl.Parent                 = card

            local row = Instance.new("Frame")
            row.Size                   = UDim2.new(1, 0, 0, 0)
            row.AutomaticSize          = Enum.AutomaticSize.Y
            row.BackgroundTransparency = 1
            row.Visible                = false
            row.LayoutOrder            = 4
            row.Parent                 = card
            local rowList = Instance.new("UIListLayout")
            rowList.SortOrder     = Enum.SortOrder.LayoutOrder
            rowList.FillDirection = Enum.FillDirection.Horizontal
            rowList.Padding       = UDim.new(0, 4)
            rowList.Wraps         = true
            rowList.Parent        = row
            local rowPad = Instance.new("UIPadding")
            rowPad.PaddingTop = UDim.new(0, 4)
            rowPad.Parent     = row

            local ctrl = { done = false }

            function ctrl.status(text, kind)
                stLbl.Text = text
                stLbl.TextColor3 = (kind == "ok" and Theme.Green) or (kind == "err" and Theme.Red) or Theme.TextSecondary
            end

            function ctrl.buttons(items)
                for _, ch in ipairs(row:GetChildren()) do
                    if ch:IsA("TextButton") then ch:Destroy() end
                end
                row.Visible = (items ~= nil and #items > 0)
                if not items then return end
                for i, item in ipairs(items) do
                    local btn = Instance.new("TextButton")
                    btn.AutomaticSize    = Enum.AutomaticSize.X
                    btn.Size             = UDim2.new(0, 0, 0, 22)
                    btn.BackgroundColor3 = Theme.SidebarBg
                    btn.Text             = item.label
                    btn.TextColor3       = Theme.Accent
                    btn.Font             = Enum.Font.GothamBold
                    btn.TextSize         = 9
                    btn.AutoButtonColor  = false
                    btn.LayoutOrder      = i
                    btn.Parent           = row
                    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
                    AddStroke(btn, Theme.Accent, 1)
                    local bp = Instance.new("UIPadding")
                    bp.PaddingLeft  = UDim.new(0, 8)
                    bp.PaddingRight = UDim.new(0, 8)
                    bp.Parent       = btn

                    local lastFire = 0
                    local function fire()
                        local now = tick()
                        if now - lastFire < 0.4 then return end
                        lastFire = now
                        local ok, err = pcall(item.fn)
                        if not ok then pcall(warn, "[Phantom] AI command button: " .. tostring(err)) end
                    end
                    btn.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then fire() end
                    end)
                    local entry = { btn = btn, action = fire }
                    table.insert(activeCopyButtons, entry)
                    btn.Destroying:Connect(function()
                        for idx, e in ipairs(activeCopyButtons) do
                            if e == entry then table.remove(activeCopyButtons, idx) break end
                        end
                    end)
                end
            end

            task.delay(0.05, scrollToBottom)
            task.delay(0.25, scrollToBottom)
            return ctrl
        end

        local isWaiting = false
        local function doSend()
            if isWaiting then return end
            local msg = inputBox.Text:match("^%s*(.-)%s*$")
            if msg == "" then return end
            inputBox.Text = ""
            isWaiting = true
            sendBtn.Text             = "…"
            sendBtn.BackgroundColor3 = Theme.TextSecondary
            addMessage(msg, true)

            local typingBubble = addMessage("Thinking", false)
            local typingLbl
            for _, ch in ipairs(typingBubble:GetChildren()) do
                if ch:IsA("TextLabel") and ch.LayoutOrder == 2 then typingLbl = ch end
            end
            local thinkStage, thinkRunning, thinkStart = "Thinking", true, tick()
            local function toHex(c)
                return string.format("#%02X%02X%02X",
                    math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
            end
            local accentHex, dimHex = toHex(Theme.Accent), toHex(Theme.TextSecondary)
            aiStatusBadge.Text       = "⏳ THINKING"
            aiStatusBadge.TextColor3 = Theme.Accent

            if typingLbl then
                typingLbl.RichText   = true
                typingLbl.TextColor3 = Theme.TextSecondary
                task.spawn(function()
                    local step = 0
                    while thinkRunning and typingLbl.Parent do
                        step = step % 3 + 1
                        local dots = ""
                        for d = 1, 3 do
                            dots = dots .. '<font color="' .. (d == step and accentHex or dimHex) .. '">●</font> '
                        end
                        local el = math.floor(tick() - thinkStart)
                        local note = ""
                        if el >= 25 then
                            note = '\n<font size="10">Taking longer than usual - slow connection or busy servers...</font>'
                        elseif el >= 8 then
                            note = '\n<font size="10">Still working, almost there...</font>'
                        end
                        typingLbl.Text = thinkStage .. "  " .. dots
                            .. (el >= 3 and ('<font size="10">' .. el .. 's</font>') or "") .. note
                        task.wait(0.3)
                    end
                end)
            end

            local function stopThinking()
                thinkRunning = false
                pcall(function() typingBubble:Destroy() end)
                aiStatusBadge.Text       = "🧪 BETA"
                aiStatusBadge.TextColor3 = Color3.fromRGB(255, 200, 50)
                isWaiting                = false
                sendBtn.Text             = "▶"
                sendBtn.BackgroundColor3 = Theme.Accent
            end

            pcall(PhSkin.Level.award, "ai")
            sendToAI(PhSkin.AIBridge.wrapUser(msg),
                function(reply)
                    stopThinking()
                    local B = PhSkin.AIBridge
                    local okx, clean, runs = pcall(B.extract, reply)
                    if not okx then clean, runs = reply, {} end
                    if clean ~= "" or #runs == 0 then addMessage(clean ~= "" and clean or reply, false) end
                    for _, l in ipairs(runs) do
                        local okh, herr = pcall(B.handle, l)
                        if not okh then pcall(warn, "[Phantom] AI command failed: " .. tostring(herr)) end
                    end
                end,
                function(errMsg) stopThinking(); addMessage("⚠️ " .. errMsg, false) end,
                function(stage) thinkStage = stage end
            )
        end

        PhSkin.Tap(sendBtn, doSend)
        inputBox.FocusLost:Connect(function(enter) if enter then doSend() end end)
        sendBtn.MouseEnter:Connect(function()
            if not isWaiting then TweenService:Create(sendBtn, TweenInfo.new(0.12), {BackgroundTransparency = 0.3}):Play() end
        end)
        sendBtn.MouseLeave:Connect(function()
            if not isWaiting then TweenService:Create(sendBtn, TweenInfo.new(0.12), {BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent}):Play() end
        end)

        PhSkin.Tap(clearBtn, function()
            for _, ch in ipairs(chatScroll:GetChildren()) do
                if ch:IsA("Frame") then ch:Destroy() end
            end
            msgIdx = 0
            conversationHistory = {}
            PhSkin.AIBridge.reset()
            SendNotification("Chat Cleared ✓", Theme.Accent)
            addMessage("Chat cleared! Ask me anything 🤖", false)
        end)

        addMessage(
            "Hello! I'm Phantom Bot v1.3 🤖 - your upgraded AI assistant inside Phantom 9.2.\n\n" ..
            "Ask me anything about the script, its features, how to use it, or any Roblox questions!\n\n" ..
            "⚡ I know every Phantom command and can run them for you - just tell me, e.g. \"fly 80 + noclip\" or \"turn on esp\".",
            false
        )

        _RegFeature("🤖 Phantom AI Chat", "Phantom Bot v1.3 - built-in AI assistant that knows and can run every command", AIFrame)
    end

    end
    BuildAllTabs()

    AddConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if UserInputService:GetFocusedTextBox() then return end
        if ScreenGui:FindFirstChild("PhantomKeybindPopup") then return end
        local kc = input.KeyCode
        if kc == Enum.KeyCode.Unknown then return end
        local keyName = tostring(kc):gsub("Enum.KeyCode.","")
        keyName = keyName:gsub("^KeypadZero$","KP0"):gsub("^Keypad","KP")
        keyName = keyName:gsub("^LeftBracket$","["):gsub("^RightBracket$","]")
        keyName = keyName:gsub("^Semicolon$",";"):gsub("^Apostrophe$","'")
        if #keyName > 5 then keyName = keyName:sub(1,5) end
        local isCtrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                    or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
        for featureName, kb in pairs(Settings.Keybinds) do
            if kb and kb.key == keyName then
                local needsCtrl = kb.ctrl == true
                if needsCtrl == isCtrl then
                    local tObj = _KeybindRegistry[featureName]
                    if tObj and tObj.Toggle then
                        tObj:Toggle()
                        local newState = tObj:GetState()
                        local shortName = featureName:match("[%w%s%(%)%-/]+") or featureName
                        shortName = shortName:gsub("^%s+",""):gsub("%s+$",""):sub(1, 24)
                        SendNotification(shortName .. ": " .. (newState and "ON" or "OFF"),
                            newState and Theme.Green or Theme.Red)
                    end
                end
            end
        end
    end))

    _RegFeature("🏆 Level & Leaderboard", "XP, level, badges and the global leaderboard", PhSkin.LevelFrame, "level xp rank badge leaderboard")
    pcall(PhSkin.Level.start, { frame = PhSkin.LevelFrame, addConn = AddConnection })
    pcall(PhSkin.ScrollGuard.start, AddConnection)

    pcall(PhSkin.Cmd.Init, {
        ScreenGui = ScreenGui, MainFrame = MainFrame, SettingsFrame = SettingsFrame, UtilityFrame = UtilityFrame,
        AddConnection = AddConnection,
        setTarget = function(kind, p, key)
            if key then pcall(PhSkin.Inspect.set, key, p)
            else pcall(PhSkin.Inspect.setAll, kind == "combat" and "combat" or "player", p) end
        end,
        getTarget = function(kind, key)
            if key then return PhSkin.Inspect.get(key) end
            if kind == "combat" then return combatSelectedPlayer end
            return selectedPlayer
        end,
    })

    if isReload then SendNotification("Phantom 9.2 Reloaded ✓", Theme.Green) else SendNotification("Phantom 9.2 Loaded ✓", Theme.Accent) end
    if PhSkin.Fallback then
        SendNotification(tostring(PhSkin.Fallback.wanted) .. " UI unavailable (" .. tostring(PhSkin.Fallback.reason):sub(1, 60) .. ") - using " .. tostring(PhSkin.ActiveName), Theme.Yellow)
        PhSkin.Fallback = nil
    end

    if getgenv then
        getgenv().Phantom_ScriptReady = true
        getgenv().Phantom_IsLoading   = false
        getgenv().Phantom_Version     = "9.2"
        getgenv().Phantom_UIReady     = true -- tells the Key System to play the boot animation
    end
end

-- Run the UI build inside its own function so these two variables do not count
-- against Luau's 200 top-level local limit ("Out of local registers" error).
;(function()
    local _buildOk, _buildErr = xpcall(BuildInterface, function(e)
        return (debug and debug.traceback) and debug.traceback(e, 2) or e
    end)

    if not _buildOk then
        sendCrashReport(_buildErr, "BuildInterface()", "Script startup — full UI build failed")
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title    = "⚠️ Phantom Crash",
                Text     = "UI failed to build. Check crash log.",
                Duration = 10
            })
        end)
    end
end)()

task.spawn(function()
    local _myCleanup = Cleanup
    while task.wait(30) and (_G.Phantom_Cleanup == nil or _G.Phantom_Cleanup == _myCleanup) do
        local ok, err = pcall(function()
            assert(Player and Player.Parent, "LocalPlayer detached from game")
            assert(workspace and workspace.Parent, "Workspace unexpectedly nil")
        end)
        if not ok then
            sendCrashReport(err, "PeriodicHealthCheck (30s)", "Roblox environment integrity failure")
        end
    end
end)
