--PHANTOM_MODULE ai_bridge 9.2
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
                        pcall(function() rec = PhSkin.Search.tabOf({ f = c.tab }) end)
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
