--[[
    ╔══════════════════════════════════════════╗
    ║        الأسطورة  |  LEGEND ADMIN  v2       ║
    ║   سكربت واحد • يعمل على كل المابات         ║
    ╚══════════════════════════════════════════╝
    - شاشة تحميل سينمائية + واجهة رئيسية بالكامل بالعربي
    - 6 ثيمات ألوان • شريط أوامر ذكي • إشعارات متحركة
    - أوامر عربي/إنجليزي  (البادئة ;)   مثال:  ;سرعة 100   ;fly
    - اختصارات:  RightShift إظهار/إخفاء  •  ; شريط الأوامر  •  F طيران  •  N اختراق
]]

local env = (getgenv and getgenv()) or _G
if env.LegendAdminUnload then pcall(env.LegendAdminUnload) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local MarketplaceService = game:GetService("MarketplaceService")

local LP = Players.LocalPlayer
local PREFIX = ";"
local alive = true
local startClock = os.clock()
local function cam() return Workspace.CurrentCamera end
local origGravity, origFOV = Workspace.Gravity, cam().FieldOfView

------------------------------------------------------------
-- الثيمات
------------------------------------------------------------
local THEMES = {
    {name = "بنفسجي", a = Color3.fromRGB(138, 92, 255), b = Color3.fromRGB(0, 200, 255)},
    {name = "ناري", a = Color3.fromRGB(255, 70, 70), b = Color3.fromRGB(255, 190, 50)},
    {name = "زمردي", a = Color3.fromRGB(0, 220, 140), b = Color3.fromRGB(0, 150, 255)},
    {name = "وردي", a = Color3.fromRGB(255, 80, 180), b = Color3.fromRGB(150, 80, 255)},
    {name = "ذهبي", a = Color3.fromRGB(255, 205, 60), b = Color3.fromRGB(255, 120, 40)},
    {name = "جليدي", a = Color3.fromRGB(120, 225, 255), b = Color3.fromRGB(120, 140, 255)},
}
local T = {
    bg = Color3.fromRGB(11, 11, 19), panel = Color3.fromRGB(17, 17, 28),
    card = Color3.fromRGB(23, 23, 37), card2 = Color3.fromRGB(34, 34, 54),
    text = Color3.fromRGB(242, 242, 255), dim = Color3.fromRGB(135, 135, 168),
    good = Color3.fromRGB(70, 225, 135), bad = Color3.fromRGB(255, 80, 100), warn = Color3.fromRGB(255, 190, 60),
    a = THEMES[1].a, b = THEMES[1].b,
}
local colorReg, gradReg = {}, {}
local function regC(inst, prop, which)
    inst[prop] = T[which]
    table.insert(colorReg, {inst, prop, which})
end
local function regG(g)
    g.Color = ColorSequence.new(T.a, T.b)
    table.insert(gradReg, g)
    return g
end
local function applyTheme(i)
    local th = THEMES[i]
    T.a, T.b = th.a, th.b
    for _, r in ipairs(colorReg) do
        if r[1] and r[1].Parent then
            TweenService:Create(r[1], TweenInfo.new(0.4), {[r[2]] = T[r[3]]}):Play()
        end
    end
    for _, g in ipairs(gradReg) do
        if g.Parent then g.Color = ColorSequence.new(T.a, T.b) end
    end
end

------------------------------------------------------------
-- أدوات مساعدة
------------------------------------------------------------
local connections = {}
local function track(c) table.insert(connections, c) return c end

local function new(class, props, kids)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    return o
end
local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function cr(r) return new("UICorner", {CornerRadius = UDim.new(0, r or 8)}) end
local function sk(c, th, tr) return new("UIStroke", {Color = c or Color3.new(1, 1, 1), Thickness = th or 1, Transparency = tr or 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}) end
local function fadeAll(c, t)
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then tween(d, t, {TextTransparency = 1}) end
        if d:IsA("GuiObject") and d.BackgroundTransparency < 1 then tween(d, t, {BackgroundTransparency = 1}) end
        if d:IsA("UIStroke") then tween(d, t, {Transparency = 1}) end
        if d:IsA("ImageLabel") then tween(d, t, {ImageTransparency = 1}) end
    end
end

local function getChar() return LP.Character end
local function getHum() local c = getChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function copy(txt)
    local f = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if f then pcall(f, txt) return true end
    return false
end
local function findPlayer(name)
    if not name or name == "" then return nil end
    name = name:lower()
    if name == "me" or name == "انا" then return LP end
    local best
    for _, p in ipairs(Players:GetPlayers()) do
        local n, d = p.Name:lower(), p.DisplayName:lower()
        if n == name or d == name then return p end
        if n:sub(1, #name) == name or d:sub(1, #name) == name then best = best or p end
    end
    return best
end

------------------------------------------------------------
-- الواجهة الأساسية
------------------------------------------------------------
local function getParent()
    if gethui then local ok, h = pcall(gethui) if ok and h then return h end end
    local ok = pcall(function() return game:GetService("CoreGui"):GetChildren() end)
    if ok then return game:GetService("CoreGui") end
    return LP:WaitForChild("PlayerGui")
end
local Gui = new("ScreenGui", {
    Name = HttpService:GenerateGUID(false):sub(1, 10), ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 9999,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = getParent()

------------------------------------------------------------
-- الإشعارات
------------------------------------------------------------
local notifHolder = new("Frame", {
    Parent = Gui, BackgroundTransparency = 1, Size = UDim2.new(0, 310, 1, -30), Position = UDim2.new(0, 15, 0, 15), ZIndex = 200,
}, {new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})})

local function notify(title, msg, kind)
    if not alive then return end
    local map = {good = {T.good, "✅"}, bad = {T.bad, "⛔"}, warn = {T.warn, "⚠️"}, info = {T.a, "ℹ️"}}
    local col, icon = unpack(map[kind or "info"])
    local slot = new("Frame", {Parent = notifHolder, Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, ZIndex = 200})
    local c = new("Frame", {Parent = slot, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(-1.3, 0, 0, 0), BackgroundColor3 = T.panel, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 200}, {cr(12), sk(col, 1.5, 0.35)})
    new("TextLabel", {Parent = c, BackgroundColor3 = col, BackgroundTransparency = 0.82, Size = UDim2.new(0, 38, 0, 38), Position = UDim2.new(1, -50, 0.5, -19), Text = icon, TextSize = 20, Font = Enum.Font.GothamBold, TextColor3 = T.text, ZIndex = 201}, {cr(19)})
    new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 9), Size = UDim2.new(1, -72, 0, 20), Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 201})
    new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 30), Size = UDim2.new(1, -72, 0, 22), Text = msg, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201})
    local bar = new("Frame", {Parent = c, Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 202})
    tween(c, 0.5, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Back)
    tween(bar, 3.2, {Size = UDim2.new(0, 0, 0, 3)}, Enum.EasingStyle.Linear)
    task.delay(3.3, function()
        if not c.Parent then return end
        tween(c, 0.4, {Position = UDim2.new(-1.3, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        task.wait(0.45)
        slot:Destroy()
    end)
end

------------------------------------------------------------
-- الحالة والميزات
------------------------------------------------------------
local S = {
    speed = 16, jump = 50, flySpeed = 60, speedSet = false, jumpSet = false, lockTime = 12, follow = nil,
    fly = false, noclip = false, infjump = false, god = false, esp = false, fullbright = false, nofog = false,
    noshadows = false, xray = false, spin = false, clicktp = false, deleteclick = false, antiafk = true,
    sprint = false, invis = false, freeze = false, airwalk = false, unlockzoom = false, timelock = false,
}
local FlagNames = {
    fly = "الطيران", noclip = "اختراق الجدران", infjump = "القفز اللانهائي", god = "وضع الخلود", esp = "كشف اللاعبين",
    fullbright = "الإضاءة الكاملة", nofog = "إزالة الضباب", noshadows = "إيقاف الظلال", xray = "الرؤية الشعاعية",
    spin = "الدوران", clicktp = "الانتقال بالنقر", deleteclick = "الحذف بالنقر", antiafk = "منع الطرد (AFK)",
    sprint = "الركض السريع", invis = "الإخفاء", freeze = "التجميد", airwalk = "المشي في الهواء",
    unlockzoom = "فك حد الزوم", timelock = "تثبيت الوقت",
}
local Feat, Apply, syncers = {}, {}, {}
local flyObjs, espData, origLight, spinAV, airPlat = {}, {}, {}, nil, nil
local airY, vertical, deleted = 0, 0, {}
local origFog

local function syncFlag(key)
    for _, fn in ipairs(syncers[key] or {}) do pcall(fn) end
end
local function setFlag(key, on, silent)
    if on == nil then on = not S[key] end
    S[key] = on
    if Apply[key] then pcall(Apply[key], on) end
    syncFlag(key)
    if not silent then notify(FlagNames[key] or key, on and "تم التفعيل" or "تم الإيقاف", on and "good" or "bad") end
end

-- الطيران
function Feat.setFly(on)
    S.fly = on
    for _, o in pairs(flyObjs) do pcall(function() o:Destroy() end) end
    flyObjs = {}
    local root, hum = getRoot(), getHum()
    if hum then hum.PlatformStand = false end
    if on and root and hum then
        flyObjs = {
            new("BodyVelocity", {MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero, Parent = root}),
            new("BodyGyro", {MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, CFrame = root.CFrame, Parent = root}),
        }
        hum.PlatformStand = true
    end
end
Apply.fly = Feat.setFly

function Feat.setSpin(on)
    if spinAV then spinAV:Destroy() spinAV = nil end
    local root = getRoot()
    if on and root then spinAV = new("BodyAngularVelocity", {MaxTorque = Vector3.new(0, 1e9, 0), AngularVelocity = Vector3.new(0, 20, 0), Parent = root}) end
end
Apply.spin = Feat.setSpin

-- كشف اللاعبين
local function removeESP(p)
    local d = espData[p]
    if d then for _, o in pairs(d) do if typeof(o) == "Instance" then pcall(function() o:Destroy() end) end end espData[p] = nil end
end
local function addESP(p)
    removeESP(p)
    if p == LP or not p.Character then return end
    local ch = p.Character
    local hl = new("Highlight", {Parent = ch, FillColor = T.a, OutlineColor = Color3.new(1, 1, 1), FillTransparency = 0.65, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop})
    local head = ch:FindFirstChild("Head")
    local bb, lbl
    if head then
        lbl = new("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3, Font = Enum.Font.GothamBold, TextSize = 13, Text = p.DisplayName})
        bb = new("BillboardGui", {Parent = head, Size = UDim2.new(0, 170, 0, 40), StudsOffset = Vector3.new(0, 2.8, 0), AlwaysOnTop = true}, {lbl})
    end
    espData[p] = {hl = hl, bb = bb, lbl = lbl}
end
local function updateESP()
    local root = getRoot()
    for p, d in pairs(espData) do
        if d.lbl and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            local pr = p.Character:FindFirstChild("HumanoidRootPart")
            local dist = (root and pr) and math.floor((root.Position - pr.Position).Magnitude) or 0
            d.lbl.Text = p.DisplayName .. "\n[" .. dist .. "م]  ❤ " .. (h and math.floor(h.Health) or 0)
        end
    end
end
function Feat.setESP(on)
    for p in pairs(espData) do removeESP(p) end
    if on then for _, p in ipairs(Players:GetPlayers()) do addESP(p) end end
end
Apply.esp = Feat.setESP
local function hookPlayer(p)
    track(p.CharacterAdded:Connect(function() task.wait(1) if S.esp then addESP(p) end end))
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
track(Players.PlayerAdded:Connect(hookPlayer))
track(Players.PlayerRemoving:Connect(function(p) removeESP(p) if S.follow == p then S.follow = nil end end))

-- الإضاءة والعالم
Apply.fullbright = function(on)
    if on then
        origLight = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient}
        Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.FogEnd = 1e6 Lighting.GlobalShadows = false Lighting.Ambient = Color3.fromRGB(178, 178, 178)
    else
        for k, v in pairs(origLight) do pcall(function() Lighting[k] = v end) end
    end
end
Apply.nofog = function(on)
    if on then
        origFog = Lighting.FogEnd Lighting.FogEnd = 9e9
        for _, a in ipairs(Lighting:GetChildren()) do if a:IsA("Atmosphere") then a:SetAttribute("LA_D", a.Density) a.Density = 0 end end
    else
        if origFog then Lighting.FogEnd = origFog end
        for _, a in ipairs(Lighting:GetChildren()) do if a:IsA("Atmosphere") and a:GetAttribute("LA_D") then a.Density = a:GetAttribute("LA_D") end end
    end
end
Apply.noshadows = function(on) Lighting.GlobalShadows = not on end
Apply.timelock = function(on) if on then S.lockTime = Lighting.ClockTime end end
Apply.unlockzoom = function(on)
    LP.CameraMaxZoomDistance = on and 100000 or 128
    LP.CameraMinZoomDistance = 0.5
end
Apply.xray = function(on)
    task.spawn(function()
        local n = 0
        for _, p in ipairs(Workspace:GetDescendants()) do
            if p:IsA("BasePart") then
                local m = p:FindFirstAncestorOfClass("Model")
                if not (m and Players:GetPlayerFromCharacter(m)) then
                    p.LocalTransparencyModifier = on and 0.6 or 0
                end
            end
            n += 1 if n % 800 == 0 then task.wait() end
        end
    end)
end
Apply.freeze = function(on) local r = getRoot() if r then r.Anchored = on end end
Apply.invis = function(on)
    if not on and getChar() then for _, p in ipairs(getChar():GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end end end
end
Apply.airwalk = function(on)
    if airPlat then airPlat:Destroy() airPlat = nil end
    local root = getRoot()
    if on and root then
        airY = root.Position.Y - 3.5
        airPlat = new("Part", {Name = HttpService:GenerateGUID(false), Anchored = true, Size = Vector3.new(14, 1, 14), Transparency = 1, CanCollide = true, Parent = Workspace, CFrame = CFrame.new(root.Position.X, airY, root.Position.Z)})
    end
end

function Feat.fpsBoost()
    notify("تحسين الأداء", "جاري تخفيف الرسوميات...", "info")
    task.spawn(function()
        Lighting.GlobalShadows = false
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") then e.Enabled = false elseif e:IsA("Atmosphere") then e.Density = 0 end
        end
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic v.CastShadow = false
            elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then v.Enabled = false end
            n += 1 if n % 600 == 0 then task.wait() end
        end
        pcall(function() settings().Rendering.QualityLevel = 1 end)
        notify("تحسين الأداء", "تم! الأداء أصبح أخف", "good")
    end)
end

function Feat.teleportTo(p)
    local r, tr = getRoot(), p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 3) return true end
end
function Feat.view(p)
    if p and p.Character then cam().CameraSubject = p.Character:FindFirstChildOfClass("Humanoid") return true end
end
function Feat.unview() local h = getHum() if h then cam().CameraSubject = h end end
function Feat.rejoin()
    if #Players:GetPlayers() <= 1 then LP:Kick("\nإعادة الدخول...") task.wait() TeleportService:Teleport(game.PlaceId, LP)
    else TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end
end
function Feat.serverhop()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if ok and res and res.data then
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP) return end
        end
    end
    notify("تبديل السيرفر", "ما لقيت سيرفر مناسب", "bad")
end
function Feat.setSpeed(v) S.speed = v S.speedSet = true local h = getHum() if h then h.WalkSpeed = v end end
function Feat.setJump(v) S.jump = v S.jumpSet = true local h = getHum() if h then h.UseJumpPower = true h.JumpPower = v end end

-- الحلقات الرئيسية
track(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.E then vertical = 1 elseif i.KeyCode == Enum.KeyCode.Q then vertical = -1 end
end))
track(UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.E or i.KeyCode == Enum.KeyCode.Q then vertical = 0 end
end))

track(RunService.RenderStepped:Connect(function()
    local root, hum, ch = getRoot(), getHum(), getChar()
    if S.fly and root and hum and flyObjs[1] and flyObjs[1].Parent then
        local c = cam()
        local md, look, right = hum.MoveDirection, c.CFrame.LookVector, c.CFrame.RightVector
        local fl, fr = Vector3.new(look.X, 0, look.Z), Vector3.new(right.X, 0, right.Z)
        local vel = Vector3.zero
        if md.Magnitude > 0 then
            local f = fl.Magnitude > 0 and md:Dot(fl.Unit) or 0
            local r = fr.Magnitude > 0 and md:Dot(fr.Unit) or 0
            vel = look * f + right * r
        end
        flyObjs[1].Velocity = (vel + Vector3.new(0, vertical, 0)) * S.flySpeed
        flyObjs[2].CFrame = c.CFrame
    end
    if hum and not S.fly then
        if S.speedSet or S.sprint then
            local mul = (S.sprint and UIS:IsKeyDown(Enum.KeyCode.LeftShift)) and 2 or 1
            local want = (S.speedSet and S.speed or 16) * mul
            if hum.WalkSpeed ~= want then hum.WalkSpeed = want end
        end
        if S.jumpSet then
            pcall(function() hum.UseJumpPower = true end)
            if hum.JumpPower ~= S.jump then hum.JumpPower = S.jump end
        end
    end
    if S.invis and ch then
        for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end
    end
end))

track(RunService.Stepped:Connect(function()
    if S.noclip and getChar() then
        for _, p in ipairs(getChar():GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end
    end
end))

local acc = 0
track(RunService.Heartbeat:Connect(function(dt)
    local root, hum = getRoot(), getHum()
    if S.god and hum then pcall(function() hum.MaxHealth = math.huge hum.Health = math.huge end) end
    if S.timelock then Lighting.ClockTime = S.lockTime end
    if S.follow and hum then
        local tr = S.follow.Character and S.follow.Character:FindFirstChild("HumanoidRootPart")
        if tr then hum:MoveTo(tr.Position) end
    end
    if S.airwalk and root and airPlat then
        airY += vertical * dt * 30
        airPlat.CFrame = CFrame.new(root.Position.X, airY, root.Position.Z)
    end
    acc += dt
    if acc >= 0.25 then acc = 0 if S.esp then updateESP() end end
end))

track(UIS.JumpRequest:Connect(function()
    if S.infjump then local h = getHum() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end))

local mouse = LP:GetMouse()
track(mouse.Button1Down:Connect(function()
    if S.clicktp and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local r = getRoot()
        if r and mouse.Hit then r.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 4, 0)) end
    end
    if S.deleteclick and UIS:IsKeyDown(Enum.KeyCode.LeftAlt) then
        local t = mouse.Target
        if t and t:IsA("BasePart") and not t:IsA("Terrain") and not (getChar() and t:IsDescendantOf(getChar())) then
            table.insert(deleted, {t, t.Parent}) t.Parent = nil
        end
    end
end))

track(LP.Idled:Connect(function()
    if S.antiafk then
        local vu = game:GetService("VirtualUser")
        vu:CaptureController() vu:ClickButton2(Vector2.new())
    end
end))

track(LP.CharacterAdded:Connect(function()
    task.wait(0.7)
    if S.fly then Feat.setFly(true) end
    if S.spin then Feat.setSpin(true) end
    if S.freeze then Apply.freeze(true) end
    if S.airwalk then Apply.airwalk(true) end
end))

------------------------------------------------------------
-- الأوامر
------------------------------------------------------------
local Commands, cmdList, allNames = {}, {}, {}
local function cmd(name, usage, desc, fn, aliases)
    local c = {name = name, usage = PREFIX .. usage, desc = desc, fn = fn}
    Commands[name] = c
    table.insert(cmdList, c)
    table.insert(allNames, {name, c})
    for _, a in ipairs(aliases or {}) do Commands[a] = c table.insert(allNames, {a, c}) end
end
local function parseBool(a)
    if a == "on" or a == "1" or a == "true" or a == "تشغيل" then return true end
    if a == "off" or a == "0" or a == "false" or a == "ايقاف" then return false end
    return nil
end
local function flagCmd(name, key, desc, aliases)
    cmd(name, name .. " [on/off]", desc, function(a) setFlag(key, parseBool(a[1])) end, aliases)
end
local WP = {}

cmd("speed", "speed <رقم>", "تغيير سرعة المشي", function(a) Feat.setSpeed(tonumber(a[1]) or 16) notify("السرعة", tostring(S.speed), "good") end, {"ws", "سرعة"})
cmd("jump", "jump <رقم>", "تغيير قوة القفز", function(a) Feat.setJump(tonumber(a[1]) or 50) notify("القفز", tostring(S.jump), "good") end, {"jp", "قفز"})
cmd("flyspeed", "flyspeed <رقم>", "سرعة الطيران", function(a) S.flySpeed = tonumber(a[1]) or 60 notify("سرعة الطيران", tostring(S.flySpeed), "good") end, {"fs", "سرعة_الطيران"})
cmd("gravity", "gravity <رقم>", "تغيير الجاذبية", function(a) Workspace.Gravity = tonumber(a[1]) or origGravity notify("الجاذبية", tostring(Workspace.Gravity), "good") end, {"جاذبية"})
cmd("fov", "fov <رقم>", "مجال الرؤية", function(a) cam().FieldOfView = tonumber(a[1]) or 70 notify("مجال الرؤية", tostring(cam().FieldOfView), "good") end, {"مجال_الرؤية"})
cmd("time", "time <0-24>", "تغيير وقت اليوم", function(a) Lighting.ClockTime = tonumber(a[1]) or 14 S.lockTime = Lighting.ClockTime notify("الوقت", tostring(Lighting.ClockTime), "good") end, {"وقت"})
flagCmd("fly", "fly", "تشغيل/إيقاف الطيران (E صعود، Q نزول)", {"طيران"})
flagCmd("noclip", "noclip", "اختراق الجدران", {"nc", "اختراق"})
flagCmd("infjump", "infjump", "قفز لا نهائي", {"ij", "قفز_لانهائي"})
flagCmd("god", "god", "وضع الخلود (محلي)", {"خلود"})
flagCmd("esp", "esp", "كشف اللاعبين بالأسماء والمسافة", {"كشف"})
flagCmd("fullbright", "fullbright", "إضاءة كاملة", {"fb", "اضاءة"})
flagCmd("nofog", "nofog", "إزالة الضباب", {"ازالة_الضباب"})
flagCmd("noshadows", "noshadows", "إيقاف الظلال", {"ظلال"})
flagCmd("xray", "xray", "رؤية شعاعية للجدران", {"اشعة"})
flagCmd("spin", "spin", "دوران الشخصية", {"دوران"})
flagCmd("clicktp", "clicktp", "انتقال بالنقر (Ctrl + نقر)", {"ctp", "نقر_انتقال"})
flagCmd("deleteclick", "deleteclick", "حذف الأجزاء بالنقر (Alt + نقر)", {"dc", "حذف_بالنقر"})
flagCmd("sprint", "sprint", "ركض سريع بالضغط على Shift", {"ركض"})
flagCmd("invis", "invis", "إخفاء شخصيتك (محلي)", {"اخفاء"})
flagCmd("freeze", "freeze", "تجميد شخصيتك", {"تجميد"})
flagCmd("airwalk", "airwalk", "المشي في الهواء", {"هواء"})
flagCmd("unlockzoom", "unlockzoom", "فك حد الزوم", {"زوم"})
flagCmd("timelock", "timelock", "تثبيت الوقت الحالي", {"تثبيت_الوقت"})
flagCmd("antiafk", "antiafk", "منع الطرد بسبب الخمول", {"خمول"})
cmd("undelete", "undelete", "استرجاع آخر جزء محذوف", function() local d = table.remove(deleted) if d then d[1].Parent = d[2] notify("استرجاع", "تم استرجاع الجزء", "good") else notify("استرجاع", "لا يوجد شيء", "warn") end end, {"استرجاع"})
cmd("goto", "goto <لاعب>", "الانتقال إلى لاعب", function(a) local p = findPlayer(a[1]) if p and Feat.teleportTo(p) then notify("انتقال", "تم الانتقال إلى " .. p.DisplayName, "good") else notify("انتقال", "اللاعب غير موجود", "bad") end end, {"tp", "to", "انتقال"})
cmd("follow", "follow <لاعب>", "مرافقة لاعب تلقائياً", function(a) local p = findPlayer(a[1]) if p and p ~= LP then S.follow = p notify("مرافقة", "ترافق " .. p.DisplayName, "good") else notify("مرافقة", "اللاعب غير موجود", "bad") end end, {"مرافقة"})
cmd("unfollow", "unfollow", "إيقاف المرافقة", function() S.follow = nil notify("مرافقة", "تم الإيقاف", "bad") end, {"ايقاف_المرافقة"})
cmd("view", "view <لاعب>", "مراقبة لاعب", function(a) local p = findPlayer(a[1]) if p and Feat.view(p) then notify("مراقبة", p.DisplayName, "good") else notify("مراقبة", "اللاعب غير موجود", "bad") end end, {"spectate", "مراقبة"})
cmd("unview", "unview", "إيقاف المراقبة", function() Feat.unview() notify("مراقبة", "تم الإيقاف", "bad") end, {"unspectate", "ايقاف_المراقبة"})
cmd("save", "save <اسم>", "حفظ موقعك الحالي", function(a) local r = getRoot() if r then WP[a[1] or "default"] = r.CFrame notify("حفظ الموقع", a[1] or "default", "good") end end, {"حفظ"})
cmd("load", "load <اسم>", "الانتقال لموقع محفوظ", function(a) local r, w = getRoot(), WP[a[1] or "default"] if r and w then r.CFrame = w notify("الموقع", "تم الانتقال", "good") else notify("الموقع", "غير محفوظ", "bad") end end, {"موقع"})
cmd("spawn", "spawn", "الانتقال إلى نقطة الظهور", function() local s, r = Workspace:FindFirstChildWhichIsA("SpawnLocation", true), getRoot() if s and r then r.CFrame = s.CFrame + Vector3.new(0, 5, 0) notify("نقطة الظهور", "تم", "good") else notify("نقطة الظهور", "غير موجودة", "bad") end end, {"سبون"})
cmd("coords", "coords", "نسخ إحداثياتك", function() local r = getRoot() if r then local p = r.Position local s = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z) notify("الإحداثيات", s .. (copy(s) and "  (تم النسخ)" or ""), "info") end end, {"احداثيات"})
cmd("sit", "sit", "الجلوس", function() local h = getHum() if h then h.Sit = true end end, {"جلوس"})
cmd("heal", "heal", "شفاء كامل", function() local h = getHum() if h then h.Health = h.MaxHealth end notify("شفاء", "تم", "good") end, {"شفاء"})
cmd("reset", "reset", "إعادة إحياء الشخصية", function() local h = getHum() if h then h.Health = 0 end end, {"re", "respawn", "موت"})
cmd("fpsboost", "fpsboost", "تحسين الأداء وتقليل اللاق", function() Feat.fpsBoost() end, {"تحسين_الاداء"})
cmd("rejoin", "rejoin", "إعادة الدخول للسيرفر", function() Feat.rejoin() end, {"rj", "اعادة"})
cmd("serverhop", "serverhop", "الانتقال لسيرفر آخر", function() notify("تبديل السيرفر", "جاري البحث...", "info") Feat.serverhop() end, {"shop", "تبديل"})
cmd("cmds", "cmds", "عرض عدد الأوامر", function() notify("الأوامر", #cmdList .. " أمر — افتح تبويب الأوامر", "info") end, {"الاوامر"})
cmd("close", "close", "إغلاق السكربت وإزالته", function() env.LegendAdminUnload() end, {"exit", "اغلاق"})

local function runCommand(text)
    text = text:gsub("^%s+", "")
    if text:sub(1, #PREFIX) == PREFIX then text = text:sub(#PREFIX + 1) end
    local args = {}
    for w in text:gmatch("%S+") do table.insert(args, w) end
    local name = table.remove(args, 1)
    if not name then return end
    local c = Commands[name:lower()]
    if c then
        local ok, err = pcall(c.fn, args)
        if not ok then notify("خطأ", tostring(err), "bad") end
    else
        notify("أمر غير معروف", "'" .. name .. "' غير موجود", "bad")
    end
end
track(LP.Chatted:Connect(function(m) if m:sub(1, #PREFIX) == PREFIX then runCommand(m) end end))

------------------------------------------------------------
-- شاشة التحميل
------------------------------------------------------------
local function runLoading(onReveal)
    local loadAlive = true
    local spinners, shimmers = {}, {}
    local root = new("Frame", {Name = "Loading", Parent = Gui, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 100, ClipsDescendants = true})
    local dark = Color3.fromRGB(6, 6, 12)
    local topH = new("Frame", {Parent = root, Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = dark, BorderSizePixel = 0, ZIndex = 1})
    local botH = new("Frame", {Parent = root, Size = UDim2.new(1, 0, 0.5, 0), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = dark, BorderSizePixel = 0, ZIndex = 1})
    local fx = new("Frame", {Parent = root, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 2, ClipsDescendants = true})
    local content = new("Frame", {Parent = root, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 3})

    -- هالات ضوئية متحركة
    for i, col in ipairs({T.a, T.b, Color3.fromRGB(255, 80, 190)}) do
        local blob = new("Frame", {Parent = fx, Size = UDim2.new(0, 620, 0, 620), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(math.random(), 0, math.random(), 0), BackgroundColor3 = col, BackgroundTransparency = 0.9, BorderSizePixel = 0}, {cr(310)})
        task.spawn(function()
            while loadAlive and blob.Parent do
                tween(blob, 5, {Position = UDim2.new(math.random(), 0, math.random(), 0), BackgroundTransparency = 0.86 + math.random() * 0.06}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
            end
        end)
    end
    -- جسيمات صاعدة
    for i = 1, 45 do
        task.spawn(function()
            task.wait(math.random() * 4)
            local s = math.random(2, 6)
            local d = new("Frame", {Parent = fx, Size = UDim2.new(0, s, 0, s), BackgroundColor3 = (i % 2 == 0) and T.a or T.b, BackgroundTransparency = 1, BorderSizePixel = 0}, {cr(6)})
            while loadAlive and d.Parent do
                local x = math.random()
                d.Position = UDim2.new(x, 0, 1.05, 0)
                local dur = math.random(40, 90) / 10
                tween(d, dur, {Position = UDim2.new(x + (math.random() - 0.5) * 0.12, 0, -0.05, 0)}, Enum.EasingStyle.Linear)
                tween(d, 1, {BackgroundTransparency = 0.35})
                task.wait(dur - 1)
                tween(d, 1, {BackgroundTransparency = 1})
                task.wait(1)
            end
        end)
    end

    -- الشعار
    local emblem = new("Frame", {Parent = content, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.36, 0), Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1})
    local function ring(scale, speed, thickness, tail)
        local r = new("Frame", {Parent = emblem, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(scale, 0, scale, 0), BackgroundTransparency = 1}, {cr(500)})
        local st = new("UIStroke", {Parent = r, Thickness = thickness, Color = Color3.new(1, 1, 1)})
        new("UIGradient", {Parent = st, Color = ColorSequence.new(T.a, T.b), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(tail, 0.15), NumberSequenceKeypoint.new(math.min(tail + 0.02, 1), 1), NumberSequenceKeypoint.new(1, 1)})})
        table.insert(spinners, {r, speed})
        return r
    end
    ring(1, 1.6, 4, 0.7) ring(0.8, -2.4, 3, 0.55) ring(0.6, 3.6, 3, 0.4)
    local dia = new("Frame", {Parent = emblem, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.42, 0, 0.42, 0), BackgroundTransparency = 1, Rotation = 45}, {cr(8), new("UIStroke", {Color = T.b, Thickness = 2, Transparency = 0.3})})
    table.insert(spinners, {dia, -1})
    for k = 0, 2 do
        local orb = new("Frame", {Parent = emblem, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1.12, 0, 1.12, 0), BackgroundTransparency = 1, Rotation = k * 120}, {
            new("Frame", {Size = UDim2.new(0, 9, 0, 9), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, {cr(5)})
        })
        table.insert(spinners, {orb, 2.2})
    end
    local glow = new("Frame", {Parent = emblem, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.4, 0, 0.4, 0), BackgroundColor3 = T.a, BackgroundTransparency = 0.7, BorderSizePixel = 0}, {cr(200)})
    task.spawn(function()
        while loadAlive and glow.Parent do
            tween(glow, 0.9, {Size = UDim2.new(0.55, 0, 0.55, 0), BackgroundTransparency = 0.85}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
            tween(glow, 0.9, {Size = UDim2.new(0.4, 0, 0.4, 0), BackgroundTransparency = 0.7}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
        end
    end)
    local crown = new("TextLabel", {Parent = emblem, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.4, 0, 0.4, 0), BackgroundTransparency = 1, Text = "👑", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1)})
    tween(emblem, 1, {Size = UDim2.new(0, 190, 0, 190)}, Enum.EasingStyle.Back)

    -- العنوان
    local title = new("TextLabel", {Parent = content, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.62, 20), Size = UDim2.new(0, 500, 0, 70), BackgroundTransparency = 1, Text = "الأسطورة", Font = Enum.Font.GothamBlack, TextSize = 60, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1})
    local tg = new("UIGradient", {Parent = title, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.a), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(1, T.b)})})
    table.insert(shimmers, tg)
    local tst = new("UIStroke", {Parent = title, Color = T.a, Thickness = 2, Transparency = 1})
    local eng = new("TextLabel", {Parent = content, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.62, 62), Size = UDim2.new(0, 500, 0, 22), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.dim})
    local sub = new("TextLabel", {Parent = content, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.62, 88), Size = UDim2.new(0, 500, 0, 20), BackgroundTransparency = 1, Text = "لوحة التحكم الأسطورية • أقوى سكربت أدمن", Font = Enum.Font.Gotham, TextSize = 15, TextColor3 = T.dim, TextTransparency = 1})

    -- شريط التقدم
    local grp = new("Frame", {Parent = content, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.62, 122), Size = UDim2.new(0, 460, 0, 50), BackgroundTransparency = 1})
    local status = new("TextLabel", {Parent = grp, BackgroundTransparency = 1, Size = UDim2.new(0.7, 0, 0, 22), Position = UDim2.new(0.3, 0, 0, 0), Text = "جاري التهيئة...", Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right})
    local pct = new("TextLabel", {Parent = grp, BackgroundTransparency = 1, Size = UDim2.new(0.3, 0, 0, 22), Text = "0%", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = T.b, TextXAlignment = Enum.TextXAlignment.Left})
    local barBg = new("Frame", {Parent = grp, Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = Color3.fromRGB(24, 24, 40), BorderSizePixel = 0, ClipsDescendants = true}, {cr(8), new("UIStroke", {Color = T.a, Thickness = 1, Transparency = 0.6})})
    local fill = new("Frame", {Parent = barBg, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, {cr(8), new("UIGradient", {Color = ColorSequence.new(T.a, T.b)})})
    local shine = new("Frame", {Parent = barBg, Size = UDim2.new(0.18, 0, 1, 0), Position = UDim2.new(-0.3, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 2}, {new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})})})
    task.spawn(function()
        while loadAlive and shine.Parent do
            shine.Position = UDim2.new(-0.3, 0, 0, 0)
            tween(shine, 1.1, {Position = UDim2.new(1.2, 0, 0, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
            task.wait(0.3)
        end
    end)
    local tip = new("TextLabel", {Parent = content, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28), Size = UDim2.new(0, 600, 0, 22), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = T.dim, TextTransparency = 1})
    local tips = {"💡 اضغط RightShift لإظهار أو إخفاء اللوحة", "💡 اكتب ; ثم اسم الأمر في الشات لتنفيذه بسرعة", "💡 اضغط F للطيران و N لاختراق الجدران", "💡 Ctrl + نقر = انتقال فوري لأي مكان", "💡 غيّر ألوان اللوحة من تبويب الإعدادات"}
    task.spawn(function()
        local k = 1
        while loadAlive and tip.Parent do
            tip.Text = tips[k] k = k % #tips + 1
            tween(tip, 0.4, {TextTransparency = 0.1}) task.wait(2.2)
            tween(tip, 0.4, {TextTransparency = 1}) task.wait(0.45)
        end
    end)

    local spinConn = RunService.RenderStepped:Connect(function()
        for _, s in ipairs(spinners) do s[1].Rotation = s[1].Rotation + s[2] end
        for _, g in ipairs(shimmers) do g.Offset = Vector2.new(math.sin(os.clock() * 1.3) * 0.8, 0) end
    end)

    -- ظهور العنوان
    task.wait(0.5)
    tween(title, 0.9, {Position = UDim2.new(0.5, 0, 0.62, 0), TextTransparency = 0}, Enum.EasingStyle.Back)
    tween(tst, 0.9, {Transparency = 0.6})
    task.wait(0.4)
    local name = "LEGEND ADMIN"
    for i = 1, #name do eng.Text = name:sub(1, i) task.wait(0.05) end
    tween(sub, 0.6, {TextTransparency = 0})

    local steps = {
        {"جاري تهيئة النواة...", 18}, {"تحميل الأوامر الأسطورية...", 42}, {"بناء الواجهة الرئيسية...", 66},
        {"تجهيز الأنميشن والمؤثرات...", 88}, {"اكتمل التحميل — أهلاً بك!", 100},
    }
    local cur = 0
    for _, st in ipairs(steps) do
        status.Text = st[1]
        status.TextTransparency = 1 tween(status, 0.3, {TextTransparency = 0})
        tween(fill, 0.8, {Size = UDim2.new(st[2] / 100, 0, 1, 0)})
        for v = cur, st[2] do pct.Text = v .. "%" task.wait(0.014) end
        cur = st[2]
        task.wait(0.22)
    end
    task.wait(0.5)

    -- الخاتمة السينمائية
    local flash = new("Frame", {Parent = root, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6})
    tween(flash, 0.12, {BackgroundTransparency = 0.5}) task.wait(0.12) tween(flash, 0.5, {BackgroundTransparency = 1})
    tween(emblem, 0.7, {Size = UDim2.new(0, 460, 0, 460)}, Enum.EasingStyle.Quint)
    fadeAll(content, 0.6)
    task.wait(0.6)
    local slit = new("Frame", {Parent = root, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7}, {new("UIGradient", {Color = ColorSequence.new(T.a, T.b)})})
    tween(slit, 0.4, {Size = UDim2.new(1, 0, 0, 3)}, Enum.EasingStyle.Quint)
    task.wait(0.4)
    if onReveal then task.spawn(onReveal) end
    fadeAll(fx, 0.4)
    tween(topH, 1, {Position = UDim2.new(0, 0, -0.5, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    tween(botH, 1, {Position = UDim2.new(0, 0, 1, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    tween(slit, 0.9, {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1}, Enum.EasingStyle.Quint)
    task.wait(1.05)
    loadAlive = false
    spinConn:Disconnect()
    root:Destroy()
end

------------------------------------------------------------
-- الواجهة الرئيسية
------------------------------------------------------------
local main, floatBtn

local function buildUI()
    local W, H = 700, 440
    local vp = cam().ViewportSize
    local baseScale = math.clamp(math.min(vp.X / (W + 40), vp.Y / (H + 40)), 0.45, 1)

    main = new("Frame", {Name = "Main", Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true}, {cr(18)})
    new("UIGradient", {Parent = main, Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(17, 15, 30), Color3.fromRGB(8, 8, 15))})
    local uiScale = new("UIScale", {Parent = main, Scale = baseScale})
    local mstroke = new("UIStroke", {Parent = main, Thickness = 2.5, Color = Color3.new(1, 1, 1), Transparency = 0.15})
    local mg = regG(new("UIGradient", {Parent = mstroke}))
    track(RunService.RenderStepped:Connect(function() mg.Rotation = (mg.Rotation + 0.8) % 360 end))
    tween(main, 0.8, {Size = UDim2.new(0, W, 0, H)}, Enum.EasingStyle.Back)

    -- الرأس
    local header = new("Frame", {Parent = main, Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1})
    new("Frame", {Parent = header, Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.92, BorderSizePixel = 0})
    local logo = new("Frame", {Parent = header, Size = UDim2.new(0, 38, 0, 38), Position = UDim2.new(1, -52, 0.5, -19), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, {cr(12)})
    local lg = regG(new("UIGradient", {Parent = logo, Rotation = 45}))
    new("TextLabel", {Parent = logo, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "👑", TextSize = 20, Font = Enum.Font.GothamBold})
    new("TextLabel", {Parent = header, BackgroundTransparency = 1, Position = UDim2.new(1, -250, 0, 9), Size = UDim2.new(0, 190, 0, 24), Text = "الأسطورة", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right})
    new("TextLabel", {Parent = header, BackgroundTransparency = 1, Position = UDim2.new(1, -250, 0, 32), Size = UDim2.new(0, 190, 0, 16), Text = "لوحة التحكم الأسطورية  •  v2.0", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right})

    local function winBtn(txt, x, col)
        local b = new("TextButton", {Parent = header, Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, x, 0.5, -13), BackgroundColor3 = col, BackgroundTransparency = 0.15, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false}, {cr(13)})
        b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0, Size = UDim2.new(0, 29, 0, 29), Position = UDim2.new(0, x - 1.5, 0.5, -14.5)}) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.15, Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, x, 0.5, -13)}) end)
        return b
    end
    local closeB = winBtn("✕", 14, T.bad)
    local miniB = winBtn("–", 46, T.warn)

    local function chip(x, w)
        local c = new("Frame", {Parent = header, Size = UDim2.new(0, w, 0, 26), Position = UDim2.new(0, x, 0.5, -13), BackgroundColor3 = T.card, BorderSizePixel = 0}, {cr(13), sk(Color3.new(1, 1, 1), 1, 0.92)})
        return new("TextLabel", {Parent = c, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text})
    end
    local fpsChip, pingChip, plrChip = chip(86, 78), chip(170, 92), chip(268, 70)

    do -- سحب النافذة
        local dragging, ds, sp
        track(header.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, ds, sp = true, i.Position, main.Position
                i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
            end
        end))
        track(UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - ds
                main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end
        end))
    end

    -- القائمة الجانبية (يمين) + المحتوى (يسار)
    local side = new("ScrollingFrame", {Parent = main, Position = UDim2.new(1, -164, 0, 66), Size = UDim2.new(0, 154, 1, -76), BackgroundColor3 = T.panel, BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, {
        cr(12), new("UIListLayout", {Padding = UDim.new(0, 5)}), new("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}),
    })
    local content = new("Frame", {Parent = main, Position = UDim2.new(0, 10, 0, 66), Size = UDim2.new(1, -184, 1, -76), BackgroundTransparency = 1})
    local pagesHolder = new("Frame", {Parent = content, Size = UDim2.new(1, 0, 1, -66), BackgroundTransparency = 1, ClipsDescendants = true})

    -- شريط الأوامر
    local hint = new("TextLabel", {Parent = content, Position = UDim2.new(0, 4, 1, -62), Size = UDim2.new(1, -8, 0, 18), BackgroundTransparency = 1, Text = "اكتب أمراً ثم Enter — مثال: speed 100  أو  طيران", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
    local bar = new("Frame", {Parent = content, Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.panel, BorderSizePixel = 0}, {cr(12), sk(Color3.new(1, 1, 1), 1, 0.9)})
    local badge = new("Frame", {Parent = bar, Size = UDim2.new(0, 28, 0, 26), Position = UDim2.new(1, -36, 0.5, -13), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, {cr(8)})
    regG(new("UIGradient", {Parent = badge}))
    new("TextLabel", {Parent = badge, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ";", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = Color3.new(1, 1, 1)})
    local cmdBox = new("TextBox", {Parent = bar, BackgroundTransparency = 1, Position = UDim2.new(0, 84, 0, 0), Size = UDim2.new(1, -128, 1, 0), Text = "", PlaceholderText = "اكتب الأمر هنا...", PlaceholderColor3 = T.dim, Font = Enum.Font.Code, TextSize = 15, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false})
    local runB = new("TextButton", {Parent = bar, Size = UDim2.new(0, 66, 0, 26), Position = UDim2.new(0, 8, 0.5, -13), BackgroundColor3 = T.card2, Text = "تنفيذ", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.text, AutoButtonColor = true}, {cr(8)})
    local function exec() if cmdBox.Text ~= "" then runCommand(cmdBox.Text) cmdBox.Text = "" end end
    track(cmdBox.FocusLost:Connect(function(enter) if enter then exec() end end))
    runB.MouseButton1Click:Connect(exec)
    track(cmdBox:GetPropertyChangedSignal("Text"):Connect(function()
        local w = (cmdBox.Text:match("^%s*;?(%S*)") or ""):lower()
        if w == "" then hint.Text = "اكتب أمراً ثم Enter — مثال: speed 100  أو  طيران" return end
        for _, e in ipairs(allNames) do
            if e[1]:sub(1, #w) == w then hint.Text = e[2].usage .. "   —   " .. e[2].desc hint.TextColor3 = T.good return end
        end
        hint.Text = "لا يوجد أمر مطابق" hint.TextColor3 = T.bad
    end))
    track(cmdBox.Focused:Connect(function() hint.TextColor3 = T.dim end))

    ----------------------------------------------------------------
    -- مكونات الواجهة
    ----------------------------------------------------------------
    local tabs, pageList, tabOrder = {}, {}, {}
    local currentTab
    local function selectTab(name)
        if currentTab == name then return end
        currentTab = name
        for n, t in pairs(tabs) do
            local on = n == name
            tween(t.bg, 0.25, {BackgroundTransparency = on and 0.05 or 1})
            tween(t.txt, 0.25, {TextColor3 = on and Color3.new(1, 1, 1) or T.dim})
            tween(t.ind, 0.25, {BackgroundTransparency = on and 0 or 1})
            local pg = pageList[n]
            if on then
                pg.Visible = true pg.Position = UDim2.new(0, 0, 0, 18)
                tween(pg, 0.35, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quint)
            else pg.Visible = false end
        end
    end
    local function addTab(name, icon)
        local bg = new("TextButton", {Parent = side, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, {cr(10)})
        regG(new("UIGradient", {Parent = bg, Rotation = 0}))
        local txt = new("TextLabel", {Parent = bg, BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 0, 0, 0), Text = icon .. "  " .. name, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right})
        local ind = new("Frame", {Parent = bg, Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(1, -3, 0.5, -9), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0}, {cr(2)})
        bg.MouseEnter:Connect(function() if currentTab ~= name then tween(bg, 0.15, {BackgroundTransparency = 0.88}) end end)
        bg.MouseLeave:Connect(function() if currentTab ~= name then tween(bg, 0.15, {BackgroundTransparency = 1}) end end)
        local pg = new("ScrollingFrame", {Parent = pagesHolder, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.a, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, {
            new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}), new("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8)}),
        })
        tabs[name] = {bg = bg, txt = txt, ind = ind}
        pageList[name] = pg
        table.insert(tabOrder, name)
        bg.MouseButton1Click:Connect(function() selectTab(name) end)
        return pg
    end

    local function card(parent, h)
        return new("Frame", {Parent = parent, Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.card, BorderSizePixel = 0}, {cr(10), sk(Color3.new(1, 1, 1), 1, 0.94)})
    end
    local function section(pg, txt)
        local f = new("Frame", {Parent = pg, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1})
        local b = new("Frame", {Parent = f, Size = UDim2.new(0, 4, 0, 16), Position = UDim2.new(1, -4, 0.5, -8), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, {cr(2)})
        regG(new("UIGradient", {Parent = b, Rotation = 90}))
        new("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.new(1, -14, 1, 0), Text = txt, Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right})
    end
    local function rowText(c, text, desc, rightPad)
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, rightPad or 74, 0, desc and 7 or 0), Size = UDim2.new(1, -((rightPad or 74) + 14), 0, desc and 20 or c.Size.Y.Offset), Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right})
        if desc then new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, rightPad or 74, 0, 27), Size = UDim2.new(1, -((rightPad or 74) + 14), 0, 16), Text = desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right}) end
    end
    local function toggle(pg, text, desc, key)
        local c = card(pg, desc and 52 or 40)
        rowText(c, text, desc)
        local trk = new("Frame", {Parent = c, Size = UDim2.new(0, 46, 0, 24), Position = UDim2.new(0, 14, 0.5, -12), BackgroundColor3 = T.card2, BorderSizePixel = 0}, {cr(12)})
        local fill = new("Frame", {Parent = trk, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0}, {cr(12)})
        regG(new("UIGradient", {Parent = fill}))
        local knob = new("Frame", {Parent = trk, Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 3, 0.5, -9), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2}, {cr(9)})
        local btn = new("TextButton", {Parent = c, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 3})
        syncers[key] = syncers[key] or {}
        table.insert(syncers[key], function()
            local on = S[key]
            tween(knob, 0.22, {Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)}, Enum.EasingStyle.Back)
            tween(fill, 0.22, {BackgroundTransparency = on and 0 or 1})
        end)
        btn.MouseButton1Click:Connect(function() setFlag(key, nil) end)
        syncFlag(key)
    end
    local function button(parent, text, fn, h)
        local c = new("Frame", {Parent = parent, Size = UDim2.new(1, 0, 0, h or 38), BackgroundColor3 = T.card, BorderSizePixel = 0}, {cr(10), sk(Color3.new(1, 1, 1), 1, 0.94)})
        local glow = new("Frame", {Parent = c, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0}, {cr(10)})
        regG(new("UIGradient", {Parent = glow}))
        new("TextLabel", {Parent = c, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, ZIndex = 2})
        local b = new("TextButton", {Parent = c, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 3})
        b.MouseEnter:Connect(function() tween(glow, 0.2, {BackgroundTransparency = 0.6}) end)
        b.MouseLeave:Connect(function() tween(glow, 0.2, {BackgroundTransparency = 0.9}) end)
        b.MouseButton1Click:Connect(function()
            tween(glow, 0.08, {BackgroundTransparency = 0.2}).Completed:Connect(function() tween(glow, 0.3, {BackgroundTransparency = 0.6}) end)
            fn()
        end)
        return c
    end
    local function slider(pg, text, min, max, default, fn)
        local c = card(pg, 58)
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 7), Size = UDim2.new(1, -28, 0, 20), Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right})
        local val = new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 7), Size = UDim2.new(0, 80, 0, 20), Text = tostring(default), Font = Enum.Font.GothamBlack, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left})
        regC(val, "TextColor3", "b")
        local br = new("Frame", {Parent = c, Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 8), BackgroundColor3 = T.card2, BorderSizePixel = 0}, {cr(4)})
        local fill = new("Frame", {Parent = br, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, {cr(4)})
        regG(new("UIGradient", {Parent = fill}))
        local knob = new("Frame", {Parent = br, Size = UDim2.new(0, 16, 0, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2}, {cr(8), sk(T.a, 2, 0.2)})
        local function setAlpha(a)
            fill.Size = UDim2.new(a, 0, 1, 0) knob.Position = UDim2.new(a, 0, 0.5, 0)
        end
        setAlpha((default - min) / (max - min))
        local hit = new("TextButton", {Parent = c, Position = UDim2.new(0, 8, 0, 28), Size = UDim2.new(1, -16, 0, 28), BackgroundTransparency = 1, Text = "", ZIndex = 3})
        local dragging = false
        local function upd(x)
            local a = math.clamp((x - br.AbsolutePosition.X) / math.max(br.AbsoluteSize.X, 1), 0, 1)
            local v = math.floor(min + (max - min) * a + 0.5)
            val.Text = tostring(v) setAlpha(a) fn(v)
        end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true upd(i.Position.X)
                tween(knob, 0.15, {Size = UDim2.new(0, 20, 0, 20)})
            end
        end)
        track(UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
        end))
        track(UIS.InputEnded:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false tween(knob, 0.15, {Size = UDim2.new(0, 16, 0, 16)})
            end
        end))
    end
    local function input(pg, text, placeholder, fn)
        local c = card(pg, 42)
        rowText(c, text, nil, 140)
        local tb = new("TextBox", {Parent = c, Size = UDim2.new(0, 120, 0, 28), Position = UDim2.new(0, 10, 0.5, -14), BackgroundColor3 = T.bg, Text = "", PlaceholderText = placeholder or "", PlaceholderColor3 = T.dim, Font = Enum.Font.Code, TextSize = 13, ClearTextOnFocus = false}, {cr(8), sk(T.a, 1, 0.6)})
        regC(tb, "TextColor3", "b")
        tb.FocusLost:Connect(function() fn(tb.Text) end)
        return tb
    end
    local function grid(pg, cols, cellH)
        return new("Frame", {Parent = pg, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, {
            new("UIGridLayout", {CellSize = UDim2.new(1 / cols, -8 * (cols - 1) / cols, 0, cellH), CellPadding = UDim2.new(0, 8, 0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder}),
        })
    end

    ----------------------------------------------------------------
    -- 🏠 الرئيسية
    ----------------------------------------------------------------
    local pgH = addTab("الرئيسية", "🏠")
    local hero = new("Frame", {Parent = pgH, Size = UDim2.new(1, 0, 0, 96), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8, BorderSizePixel = 0}, {cr(14), sk(T.a, 1.5, 0.5)})
    regG(new("UIGradient", {Parent = hero, Rotation = 20}))
    local avatar = new("ImageLabel", {Parent = hero, Size = UDim2.new(0, 70, 0, 70), Position = UDim2.new(1, -86, 0.5, -35), BackgroundColor3 = T.card, BorderSizePixel = 0, Image = ""}, {cr(35), sk(Color3.new(1, 1, 1), 2, 0.3)})
    task.spawn(function()
        local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
        if ok and avatar.Parent then avatar.Image = img end
    end)
    new("TextLabel", {Parent = hero, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 14), Size = UDim2.new(1, -112, 0, 26), Text = "أهلاً، " .. LP.DisplayName .. " 👋", Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Right})
    new("TextLabel", {Parent = hero, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 42), Size = UDim2.new(1, -112, 0, 18), Text = "@" .. LP.Name .. "  •  عمر الحساب: " .. LP.AccountAge .. " يوم", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.fromRGB(225, 225, 245), TextXAlignment = Enum.TextXAlignment.Right})
    local gameLbl = new("TextLabel", {Parent = hero, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 64), Size = UDim2.new(1, -112, 0, 20), Text = "🎮 جاري تحميل اسم اللعبة...", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Color3.fromRGB(225, 225, 245), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
    task.spawn(function()
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if gameLbl.Parent then gameLbl.Text = "🎮 " .. ((ok and info and info.Name) or "ماب غير معروف") end
    end)

    section(pgH, "إحصائيات مباشرة")
    local statLabels = {}
    local sg = grid(pgH, 3, 62)
    local function stat(key, title, init, order)
        local c = new("Frame", {Parent = sg, BackgroundColor3 = T.card, BorderSizePixel = 0, LayoutOrder = order}, {cr(10), sk(Color3.new(1, 1, 1), 1, 0.94)})
        local v = new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, 0, 0, 26), Text = init, Font = Enum.Font.GothamBlack, TextSize = 19})
        regC(v, "TextColor3", "b")
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 0, 18), Text = title, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim})
        statLabels[key] = v
    end
    stat("plr", "اللاعبون", "0", 1) stat("ping", "البنق", "0", 2) stat("fps", "الإطارات", "0", 3)
    stat("time", "مدة الجلسة", "00:00", 4) stat("place", "رقم الماب", tostring(game.PlaceId), 5) stat("ver", "عدد الأوامر", tostring(#cmdList), 6)
    section(pgH, "أدوات سريعة")
    local qg = grid(pgH, 2, 38)
    button(qg, "📋 نسخ رقم الماب", function() notify("نسخ", copy(tostring(game.PlaceId)) and "تم نسخ رقم الماب" or "المحاكي لا يدعم النسخ", "info") end)
    button(qg, "🆔 نسخ رقم السيرفر", function() notify("نسخ", copy(game.JobId) and "تم نسخ رقم السيرفر" or "المحاكي لا يدعم النسخ", "info") end)
    button(qg, "🔄 إعادة الدخول", function() Feat.rejoin() end)
    button(qg, "🎲 تبديل السيرفر", function() runCommand("serverhop") end)

    ----------------------------------------------------------------
    -- 👤 اللاعب
    ----------------------------------------------------------------
    local pgP = addTab("اللاعب", "👤")
    section(pgP, "القيم الأساسية")
    slider(pgP, "سرعة المشي", 16, 300, 16, function(v) Feat.setSpeed(v) end)
    slider(pgP, "قوة القفز", 50, 300, 50, function(v) Feat.setJump(v) end)
    section(pgP, "القدرات")
    toggle(pgP, "وضع الخلود", "حماية من الضرر (محلي)", "god")
    toggle(pgP, "القفز اللانهائي", "اقفز في الهواء بدون حدود", "infjump")
    toggle(pgP, "الركض السريع", "اضغط Shift لمضاعفة السرعة", "sprint")
    toggle(pgP, "الدوران", "تدور شخصيتك بسرعة", "spin")
    toggle(pgP, "إخفاء الشخصية", "تختفي عندك فقط", "invis")
    toggle(pgP, "تجميد الشخصية", "تثبيتك في مكانك", "freeze")
    section(pgP, "إجراءات")
    local pg2 = grid(pgP, 2, 38)
    button(pg2, "💚 شفاء كامل", function() runCommand("heal") end)
    button(pg2, "💀 إعادة إحياء", function() runCommand("reset") end)
    button(pg2, "🪑 جلوس", function() runCommand("sit") end)
    button(pg2, "🏁 نقطة الظهور", function() runCommand("spawn") end)

    ----------------------------------------------------------------
    -- 🚀 الحركة
    ----------------------------------------------------------------
    local pgM = addTab("الحركة", "🚀")
    section(pgM, "الطيران والاختراق")
    toggle(pgM, "الطيران", "E صعود • Q نزول • F اختصار", "fly")
    slider(pgM, "سرعة الطيران", 10, 300, 60, function(v) S.flySpeed = v end)
    toggle(pgM, "اختراق الجدران", "N اختصار", "noclip")
    toggle(pgM, "المشي في الهواء", "منصة تحتك — E/Q لتغيير الارتفاع", "airwalk")
    toggle(pgM, "الانتقال بالنقر", "اضغط Ctrl ثم انقر على المكان", "clicktp")
    section(pgM, "المواقع المحفوظة")
    local wpName = "default"
    input(pgM, "اسم الموقع", "default", function(v) wpName = (v ~= "" and v or "default") end)
    local wg = grid(pgM, 2, 38)
    button(wg, "💾 حفظ الموقع", function() runCommand("save " .. wpName) end)
    button(wg, "📍 الانتقال للموقع", function() runCommand("load " .. wpName) end)

    ----------------------------------------------------------------
    -- 👁 المرئيات
    ----------------------------------------------------------------
    local pgV = addTab("المرئيات", "👁")
    section(pgV, "كشف وإضاءة")
    toggle(pgV, "كشف اللاعبين", "تظليل + اسم + مسافة + صحة", "esp")
    toggle(pgV, "الإضاءة الكاملة", "مكان مضيء دائماً", "fullbright")
    toggle(pgV, "الرؤية الشعاعية", "تشوف من خلال الجدران", "xray")
    toggle(pgV, "فك حد الزوم", "ابعد الكاميرا قد ما تريد", "unlockzoom")
    section(pgV, "الكاميرا")
    slider(pgV, "مجال الرؤية (FOV)", 30, 120, math.floor(origFOV), function(v) cam().FieldOfView = v end)

    ----------------------------------------------------------------
    -- 🌍 العالم
    ----------------------------------------------------------------
    local pgW = addTab("العالم", "🌍")
    section(pgW, "الوقت والجو")
    slider(pgW, "وقت اليوم", 0, 24, math.floor(Lighting.ClockTime), function(v) Lighting.ClockTime = v S.lockTime = v end)
    toggle(pgW, "تثبيت الوقت", "يمنع تغيّر الوقت", "timelock")
    toggle(pgW, "إزالة الضباب", nil, "nofog")
    toggle(pgW, "إيقاف الظلال", "يرفع الإطارات", "noshadows")
    section(pgW, "الفيزياء")
    slider(pgW, "الجاذبية", 0, 400, math.floor(origGravity), function(v) Workspace.Gravity = v end)
    section(pgW, "الأداء")
    button(pgW, "⚡ تحسين الأداء (تقليل اللاق)", function() Feat.fpsBoost() end)

    ----------------------------------------------------------------
    -- 🌐 اللاعبين
    ----------------------------------------------------------------
    local pgL = addTab("اللاعبين", "🌐")
    local selected = nil
    section(pgL, "اللاعب المحدد")
    local selCard = card(pgL, 40)
    local selLbl = new("TextLabel", {Parent = selCard, BackgroundTransparency = 1, Size = UDim2.new(1, -28, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = "لم يتم اختيار أحد — اضغط على لاعب من القائمة", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right})
    local lg2 = grid(pgL, 2, 38)
    local function needSel(fn) return function() if selected and selected.Parent then fn(selected.Name) else notify("اللاعبين", "اختر لاعباً أولاً", "warn") end end end
    button(lg2, "🚪 انتقال إليه", needSel(function(n) runCommand("goto " .. n) end))
    button(lg2, "📷 مراقبته", needSel(function(n) runCommand("view " .. n) end))
    button(lg2, "🛑 إيقاف المراقبة", function() runCommand("unview") end)
    button(lg2, "🏃 مرافقته", needSel(function(n) runCommand("follow " .. n) end))
    button(lg2, "✋ إيقاف المرافقة", function() runCommand("unfollow") end)
    button(lg2, "📋 نسخ اسمه", needSel(function(n) notify("نسخ", copy(n) and "تم نسخ الاسم" or "غير مدعوم", "info") end))
    section(pgL, "اللاعبون في السيرفر")
    local searchBox = input(pgL, "بحث", "اسم اللاعب...", function() end)
    local listFrame = new("Frame", {Parent = pgL, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, {new("UIListLayout", {Padding = UDim.new(0, 6)})})
    local function refreshList()
        for _, c in ipairs(listFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local q = searchBox.Text:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if q == "" or p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true) then
                local on = selected == p
                local b = new("TextButton", {Parent = listFrame, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = on and T.card2 or T.card, Text = "", AutoButtonColor = false}, {cr(10), sk(on and T.a or Color3.new(1, 1, 1), 1, on and 0.3 or 0.94)})
                new("TextLabel", {Parent = b, BackgroundTransparency = 1, Size = UDim2.new(1, -28, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = p.DisplayName .. "  (@" .. p.Name .. ")" .. (p == LP and "  • أنت" or ""), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = on and T.text or T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
                b.MouseButton1Click:Connect(function()
                    selected = p selLbl.Text = "🎯 " .. p.DisplayName .. "  (@" .. p.Name .. ")" selLbl.TextColor3 = T.text refreshList()
                end)
            end
        end
    end
    track(searchBox:GetPropertyChangedSignal("Text"):Connect(refreshList))
    track(Players.PlayerAdded:Connect(function() task.wait(0.3) refreshList() end))
    track(Players.PlayerRemoving:Connect(function() task.wait(0.3) refreshList() end))
    refreshList()

    ----------------------------------------------------------------
    -- 🧰 الأدوات
    ----------------------------------------------------------------
    local pgT = addTab("الأدوات", "🧰")
    section(pgT, "أدوات مفيدة")
    toggle(pgT, "منع الطرد (AFK)", "يمنع الخروج بسبب الخمول", "antiafk")
    toggle(pgT, "الحذف بالنقر", "اضغط Alt ثم انقر على أي جزء (محلي)", "deleteclick")
    local tg2 = grid(pgT, 2, 38)
    button(tg2, "↩️ استرجاع المحذوف", function() runCommand("undelete") end)
    button(tg2, "📌 نسخ إحداثياتي", function() runCommand("coords") end)
    button(tg2, "🔄 إعادة الدخول", function() Feat.rejoin() end)
    button(tg2, "🎲 تبديل السيرفر", function() runCommand("serverhop") end)

    ----------------------------------------------------------------
    -- ⌨ الأوامر
    ----------------------------------------------------------------
    local pgC = addTab("الأوامر", "⌨")
    local cSearch = input(pgC, "بحث", "ابحث عن أمر...", function() end)
    local cList = new("Frame", {Parent = pgC, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, {new("UIListLayout", {Padding = UDim.new(0, 6)})})
    local cRows = {}
    for _, c in ipairs(cmdList) do
        local r = card(cList, 36)
        local u = new("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0.42, 0, 1, 0), Text = c.usage, Font = Enum.Font.Code, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
        regC(u, "TextColor3", "b")
        new("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.new(0.42, 0, 0, 0), Size = UDim2.new(0.58, -12, 1, 0), Text = c.desc, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
        local b = new("TextButton", {Parent = r, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ""})
        b.MouseButton1Click:Connect(function() cmdBox.Text = c.name .. " " cmdBox:CaptureFocus() end)
        cRows[r] = c
    end
    track(cSearch:GetPropertyChangedSignal("Text"):Connect(function()
        local q = cSearch.Text:lower()
        for r, c in pairs(cRows) do
            local hit = q == "" or c.name:find(q, 1, true) or c.desc:find(q, 1, true)
            if not hit then for k, v in pairs(Commands) do if v == c and k:find(q, 1, true) then hit = true break end end end
            r.Visible = hit and true or false
        end
    end))

    ----------------------------------------------------------------
    -- ⚙ الإعدادات
    ----------------------------------------------------------------
    local pgS = addTab("الإعدادات", "⚙")
    section(pgS, "الثيم والألوان")
    local th = card(pgS, 64)
    new("TextLabel", {Parent = th, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(1, -28, 0, 18), Text = "اختر لون اللوحة", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right})
    local sw = new("Frame", {Parent = th, BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 28), Size = UDim2.new(1, -20, 0, 30)}, {new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8)})})
    local swatches = {}
    local function markTheme(sel)
        for i, s in ipairs(swatches) do tween(s.stroke, 0.2, {Transparency = i == sel and 0 or 1}) end
    end
    for i, t in ipairs(THEMES) do
        local b = new("TextButton", {Parent = sw, Size = UDim2.new(0, 30, 0, 30), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false, LayoutOrder = i}, {cr(15), new("UIGradient", {Rotation = 45, Color = ColorSequence.new(t.a, t.b)})})
        local st = new("UIStroke", {Parent = b, Color = Color3.new(1, 1, 1), Thickness = 2.5, Transparency = i == 1 and 0 or 1})
        swatches[i] = {stroke = st}
        b.MouseButton1Click:Connect(function() applyTheme(i) markTheme(i) notify("الثيم", "تم اختيار اللون " .. t.name, "good") end)
    end
    section(pgS, "حجم الواجهة")
    slider(pgS, "حجم اللوحة %", 50, 120, math.floor(baseScale * 100), function(v) uiScale.Scale = v / 100 end)
    section(pgS, "الاختصارات")
    local kc = card(pgS, 128)
    new("TextLabel", {Parent = kc, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 1, -16), Text = "RightShift  ←  إظهار / إخفاء اللوحة\n;  ←  فتح شريط الأوامر\nF  ←  الطيران      N  ←  اختراق الجدران\nE / Q  ←  صعود / نزول أثناء الطيران\nCtrl + نقر  ←  انتقال      Alt + نقر  ←  حذف", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.3})
    section(pgS, "إدارة السكربت")
    button(pgS, "🗑 إغلاق وإزالة السكربت", function() env.LegendAdminUnload() end)

    selectTab("الرئيسية")

    ----------------------------------------------------------------
    -- فتح / إغلاق / تصغير
    ----------------------------------------------------------------
    local open, minimized = true, false
    local function setOpen(v)
        open = v
        if v then
            main.Visible = true
            tween(main, 0.5, {Size = UDim2.new(0, W, 0, minimized and 56 or H)}, Enum.EasingStyle.Back)
        else
            tween(main, 0.35, {Size = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Connect(function() if not open then main.Visible = false end end)
        end
    end
    closeB.MouseButton1Click:Connect(function() setOpen(false) end)
    miniB.MouseButton1Click:Connect(function()
        minimized = not minimized
        tween(main, 0.4, {Size = UDim2.new(0, W, 0, minimized and 56 or H)}, Enum.EasingStyle.Quint)
    end)

    floatBtn = new("TextButton", {Parent = Gui, Size = UDim2.new(0, 50, 0, 50), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 38, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), Text = "👑", TextSize = 24, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 20}, {cr(25), sk(Color3.new(1, 1, 1), 2, 0.4)})
    local fg = regG(new("UIGradient", {Parent = floatBtn, Rotation = 45}))
    floatBtn.MouseButton1Click:Connect(function() setOpen(not open) end)
    task.spawn(function()
        while alive and floatBtn.Parent do
            tween(floatBtn, 1.3, {Size = UDim2.new(0, 56, 0, 56)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
            tween(floatBtn, 1.3, {Size = UDim2.new(0, 48, 0, 48)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
        end
    end)
    track(RunService.RenderStepped:Connect(function() fg.Rotation = (fg.Rotation + 1.5) % 360 lg.Rotation = (lg.Rotation + 0.5) % 360 end))

    track(UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.RightShift then setOpen(not open)
        elseif i.KeyCode == Enum.KeyCode.F then setFlag("fly", nil)
        elseif i.KeyCode == Enum.KeyCode.N then setFlag("noclip", nil)
        elseif i.KeyCode == Enum.KeyCode.Semicolon then
            task.spawn(function() RunService.RenderStepped:Wait() if not open then setOpen(true) end cmdBox:CaptureFocus() cmdBox.Text = "" end)
        end
    end))

    ----------------------------------------------------------------
    -- تحديث الإحصائيات الحية
    ----------------------------------------------------------------
    local frames, lastT = 0, os.clock()
    track(RunService.RenderStepped:Connect(function() frames += 1 end))
    task.spawn(function()
        while alive and main.Parent do
            local now = os.clock()
            local fps = math.floor(frames / math.max(now - lastT, 0.001) + 0.5)
            frames, lastT = 0, now
            local ping = 0
            pcall(function() ping = math.floor(LP:GetNetworkPing() * 1000) end)
            local up = math.floor(now - startClock)
            fpsChip.Text = "⚡ " .. fps .. " FPS"
            fpsChip.TextColor3 = fps >= 50 and T.good or (fps >= 30 and T.warn or T.bad)
            pingChip.Text = "📶 " .. ping .. " ms"
            pingChip.TextColor3 = ping <= 80 and T.good or (ping <= 160 and T.warn or T.bad)
            plrChip.Text = "👥 " .. #Players:GetPlayers()
            statLabels.plr.Text = tostring(#Players:GetPlayers())
            statLabels.ping.Text = ping .. "ms"
            statLabels.fps.Text = tostring(fps)
            statLabels.time.Text = string.format("%02d:%02d", math.floor(up / 60), up % 60)
            task.wait(0.5)
        end
    end)
end

------------------------------------------------------------
-- الإزالة
------------------------------------------------------------
env.LegendAdminUnload = function()
    alive = false
    for key in pairs(FlagNames) do
        if S[key] and key ~= "antiafk" then pcall(setFlag, key, false, true) end
    end
    S.follow = nil
    pcall(function()
        local h = getHum()
        if h then h.WalkSpeed = 16 h.JumpPower = 50 end
        Workspace.Gravity = origGravity
        cam().FieldOfView = origFOV
        Feat.unview()
    end)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() Gui:Destroy() end)
    env.LegendAdminUnload = nil
end

------------------------------------------------------------
-- التشغيل
------------------------------------------------------------
runLoading(function()
    buildUI()
    task.wait(0.6)
    notify("أهلاً بك أيها الأسطورة 👑", "تم تحميل السكربت بنجاح — " .. #cmdList .. " أمر جاهز", "good")
end)
