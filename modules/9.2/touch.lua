--PHANTOM_MODULE touch 9.2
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
