--[[
    ╔══════════════════════════════════════════════════╗
    ║   👑  الأسطورة  |  LEGEND ADMIN  v3.0             ║
    ║   واجهة جديدة بالكامل • أوامر عربي/إنجليزي         ║
    ╚══════════════════════════════════════════════════╝
    اختصارات (قابلة للتغيير من الإعدادات):
      RightShift إظهار/إخفاء • ; شريط الأوامر • F طيران • N اختراق
      Y كاميرا حرة • H وضع التصوير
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
-- الإعدادات المحفوظة
------------------------------------------------------------
local FILE = "LegendAdmin_v3.json"
local Settings = {
    theme = 1, scale = 0, notes = "", notifs = true, joinnotif = false, chatcmds = false,
    crossStyle = 1, crossSize = 12,
    binds = {menu = "RightShift", fly = "F", noclip = "N", freecam = "Y", photo = "H"},
    wps = {},
}
pcall(function()
    if isfile and readfile and isfile(FILE) then
        local d = HttpService:JSONDecode(readfile(FILE))
        for k, v in pairs(d) do
            if k == "binds" and type(v) == "table" then
                for bk, bv in pairs(v) do Settings.binds[bk] = bv end
            else
                Settings[k] = v
            end
        end
    end
end)
local saveQueued = false
local function saveSettings()
    if saveQueued then return end
    saveQueued = true
    task.delay(1, function()
        saveQueued = false
        if writefile then pcall(function() writefile(FILE, HttpService:JSONEncode(Settings)) end) end
    end)
end
local function keyFromName(n)
    local ok, k = pcall(function() return Enum.KeyCode[n] end)
    return ok and k or Enum.KeyCode.Unknown
end
local Binds = {}
for k, v in pairs(Settings.binds) do Binds[k] = keyFromName(v) end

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
    {name = "ملكي", a = Color3.fromRGB(70, 90, 255), b = Color3.fromRGB(255, 205, 90)},
    {name = "غروب", a = Color3.fromRGB(255, 95, 120), b = Color3.fromRGB(255, 170, 60)},
}
local T = {
    bg = Color3.fromRGB(10, 10, 20), panel = Color3.fromRGB(16, 16, 30),
    card = Color3.fromRGB(22, 22, 40), card2 = Color3.fromRGB(34, 34, 58),
    text = Color3.fromRGB(242, 242, 255), dim = Color3.fromRGB(135, 135, 172),
    good = Color3.fromRGB(70, 225, 135), bad = Color3.fromRGB(255, 80, 100), warn = Color3.fromRGB(255, 190, 60),
    gold = Color3.fromRGB(255, 205, 90),
}
do
    local th = THEMES[Settings.theme] or THEMES[1]
    T.a, T.b = th.a, th.b
end
local colorReg, gradReg = {}, {}
local function regC(inst, prop, which)
    inst[prop] = T[which]
    colorReg[#colorReg + 1] = {inst, prop, which}
end
local function regG(g)
    g.Color = ColorSequence.new(T.a, T.b)
    gradReg[#gradReg + 1] = g
    return g
end
local function applyTheme(i)
    local th = THEMES[i]
    if not th then return end
    Settings.theme = i
    saveSettings()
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
local function track(c) connections[#connections + 1] = c return c end

local function new(class, props, kids)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end
local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function loop(o, t, props)
    local tw = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    tw:Play()
    return tw
end
local function cr(r) return new("UICorner", {CornerRadius = UDim.new(0, r or 8)}) end
local function sk(c, th, tr)
    return new("UIStroke", {Color = c or Color3.new(1, 1, 1), Thickness = th or 1, Transparency = tr or 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end
local function fadeAll(c, t)
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then tween(d, t, {TextTransparency = 1}) end
        if d:IsA("GuiObject") and d.BackgroundTransparency < 1 then tween(d, t, {BackgroundTransparency = 1}) end
        if d:IsA("UIStroke") then tween(d, t, {Transparency = 1}) end
        if d:IsA("ImageLabel") then tween(d, t, {ImageTransparency = 1}) end
    end
end
-- توهج دائري (طبقات دوائر شفافة)
local function orb(parent, col, size, pos, layers, tr, z)
    local h = new("Frame", {Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = z or 1})
    for i = 1, layers do
        local s = 1 - (i - 1) / layers * 0.85
        new("Frame", {Parent = h, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(s, s), BackgroundColor3 = col, BackgroundTransparency = tr, BorderSizePixel = 0, ZIndex = z or 1}, {cr(1000)})
    end
    return h
end

local function getChar() return LP.Character end
local function getHum() local c = getChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function copy(txt)
    local f = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if f then return (pcall(f, txt)) end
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
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok = pcall(function() return game:GetService("CoreGui"):GetChildren() end)
    if ok then return game:GetService("CoreGui") end
    return LP:WaitForChild("PlayerGui")
end
local Gui = new("ScreenGui", {
    Name = "LegendAdmin", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 9999,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = getParent()

------------------------------------------------------------
-- الإشعارات
------------------------------------------------------------
local notifHolder = new("Frame", {
    Parent = Gui, BackgroundTransparency = 1, Size = UDim2.new(0, 300, 1, -30), Position = UDim2.new(0, 15, 0, 15), ZIndex = 200,
}, {new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})})

local function notify(title, msg, kind)
    if not alive or Settings.notifs == false then return end
    local map = {good = {T.good, "✅"}, bad = {T.bad, "⛔"}, warn = {T.warn, "⚠️"}, info = {T.a, "ℹ️"}}
    local m = map[kind or "info"]
    local col, icon = m[1], m[2]
    local kids = notifHolder:GetChildren()
    local count = 0
    for _, k in ipairs(kids) do if k:IsA("Frame") then count += 1 end end
    if count >= 4 then
        for _, k in ipairs(kids) do if k:IsA("Frame") then k:Destroy() break end end
    end
    local slot = new("Frame", {Parent = notifHolder, Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, ZIndex = 200})
    local c = new("Frame", {Parent = slot, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(-1.3, 0, 0, 0), BackgroundColor3 = T.panel, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 200}, {cr(12), sk(col, 1.5, 0.35)})
    new("TextLabel", {Parent = c, BackgroundColor3 = col, BackgroundTransparency = 0.82, Size = UDim2.new(0, 36, 0, 36), Position = UDim2.new(1, -48, 0.5, -18), Text = icon, TextSize = 19, Font = Enum.Font.GothamBold, TextColor3 = T.text, ZIndex = 201}, {cr(18)})
    new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 8), Size = UDim2.new(1, -66, 0, 20), Text = title, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 201})
    new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 29), Size = UDim2.new(1, -66, 0, 22), Text = msg, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201})
    local bar = new("Frame", {Parent = c, Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 202})
    tween(c, 0.5, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Back)
    tween(bar, 3.2, {Size = UDim2.new(0, 0, 0, 3)}, Enum.EasingStyle.Linear)
    task.delay(3.3, function()
        if not c.Parent then return end
        tween(c, 0.4, {Position = UDim2.new(-1.3, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        task.wait(0.45)
        if slot.Parent then slot:Destroy() end
    end)
end

------------------------------------------------------------
-- الحالة والميزات
------------------------------------------------------------
local S = {
    speed = 16, jump = 50, flySpeed = 60, camSpeed = 40, speedSet = false, jumpSet = false, lockTime = 12, follow = nil,
    fly = false, noclip = false, infjump = false, god = false, esp = false, fullbright = false, nofog = false,
    noshadows = false, xray = false, spin = false, clicktp = false, deleteclick = false, antiafk = true,
    sprint = false, invis = false, freeze = false, airwalk = false, unlockzoom = false, timelock = false,
    freecam = false, crosshair = false, colorgrade = false, cleanfx = false,
    notifs = Settings.notifs, joinnotif = Settings.joinnotif, chatcmds = Settings.chatcmds,
}
local FlagNames = {
    fly = "الطيران", noclip = "اختراق الجدران", infjump = "القفز اللانهائي", god = "وضع الخلود", esp = "كشف اللاعبين",
    fullbright = "الإضاءة الكاملة", nofog = "إزالة الضباب", noshadows = "إيقاف الظلال", xray = "الرؤية الشعاعية",
    spin = "الدوران", clicktp = "الانتقال بالنقر", deleteclick = "الحذف بالنقر", antiafk = "منع الطرد (AFK)",
    sprint = "الركض السريع", invis = "الإخفاء", freeze = "التجميد", airwalk = "المشي في الهواء",
    unlockzoom = "فك حد الزوم", timelock = "تثبيت الوقت", freecam = "الكاميرا الحرة", crosshair = "الكروس هير",
    colorgrade = "تدريج الألوان", cleanfx = "إزالة المؤثرات", notifs = "الإشعارات", joinnotif = "إشعار الدخول والخروج",
    chatcmds = "أوامر الشات",
}
local Feat, Apply, syncers = {}, {}, {}
local flyObjs, espData, origLight, spinAV, airPlat = {}, {}, {}, nil, nil
local airY, vertical, deleted = 0, 0, {}
local origFog
local orig = {walk = 16, jump = 50}
local charParts, charConn = {}, nil
local sliderSet = {}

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
    if on and root then
        spinAV = new("BodyAngularVelocity", {MaxTorque = Vector3.new(0, 1e9, 0), AngularVelocity = Vector3.new(0, 20, 0), Parent = root})
    end
end
Apply.spin = Feat.setSpin

-- كشف اللاعبين
local function removeESP(p)
    local d = espData[p]
    if d then
        for _, o in pairs(d) do if typeof(o) == "Instance" then pcall(function() o:Destroy() end) end end
        espData[p] = nil
    end
end
local function addESP(p)
    removeESP(p)
    if p == LP or not p.Character then return end
    local ch = p.Character
    local col = (p.Team and p.TeamColor and p.TeamColor.Color) or T.a
    local hl = new("Highlight", {Parent = ch, FillColor = col, OutlineColor = Color3.new(1, 1, 1), FillTransparency = 0.65, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop})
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
    track(p.CharacterAdded:Connect(function() task.wait(1) if S.esp and alive then addESP(p) end end))
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
track(Players.PlayerAdded:Connect(function(p)
    hookPlayer(p)
    if S.joinnotif then notify("لاعب جديد", p.DisplayName .. " دخل السيرفر", "info") end
end))
track(Players.PlayerRemoving:Connect(function(p)
    removeESP(p)
    if S.follow == p then S.follow = nil end
    if S.joinnotif then notify("لاعب غادر", p.DisplayName .. " خرج من السيرفر", "warn") end
end))

-- الإضاءة والعالم
Apply.fullbright = function(on)
    if on then
        origLight = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient}
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
    else
        for k, v in pairs(origLight) do pcall(function() Lighting[k] = v end) end
    end
end
Apply.nofog = function(on)
    if on then
        origFog = Lighting.FogEnd
        Lighting.FogEnd = 9e9
        for _, a in ipairs(Lighting:GetChildren()) do
            if a:IsA("Atmosphere") then a:SetAttribute("LA_D", a.Density) a.Density = 0 end
        end
    else
        if origFog then Lighting.FogEnd = origFog end
        for _, a in ipairs(Lighting:GetChildren()) do
            if a:IsA("Atmosphere") and a:GetAttribute("LA_D") then a.Density = a:GetAttribute("LA_D") end
        end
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
            n += 1
            if n % 800 == 0 then task.wait() end
        end
    end)
end
Apply.freeze = function(on) local r = getRoot() if r then r.Anchored = on end end
Apply.invis = function(on)
    if not on then for p in pairs(charParts) do if p.Parent then p.LocalTransparencyModifier = 0 end end end
end
Apply.airwalk = function(on)
    if airPlat then airPlat:Destroy() airPlat = nil end
    local root = getRoot()
    if on and root then
        airY = root.Position.Y - 3.5
        airPlat = new("Part", {Name = "LA_Air", Anchored = true, Size = Vector3.new(14, 1, 14), Transparency = 1, CanCollide = true, Parent = Workspace, CFrame = CFrame.new(root.Position.X, airY, root.Position.Z)})
    end
end
Apply.notifs = function(on) Settings.notifs = on saveSettings() end
Apply.joinnotif = function(on) Settings.joinnotif = on saveSettings() end
Apply.chatcmds = function(on) Settings.chatcmds = on saveSettings() end

-- الكاميرا الحرة
local fc = {yaw = 0, pitch = 0, pos = Vector3.zero}
Apply.freecam = function(on)
    local c = cam()
    if on then
        local cf = c.CFrame
        fc.pos = cf.Position
        local rx, ry = cf:ToOrientation()
        fc.pitch, fc.yaw = rx, ry
        fc.prevType = c.CameraType
        c.CameraType = Enum.CameraType.Scriptable
        local r = getRoot()
        if r then fc.wasAnch = r.Anchored r.Anchored = true end
    else
        c.CameraType = fc.prevType or Enum.CameraType.Custom
        local h = getHum()
        if h then c.CameraSubject = h end
        local r = getRoot()
        if r then r.Anchored = fc.wasAnch or false end
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end
end
track(UIS.TouchMoved:Connect(function(t, gp)
    if S.freecam and not gp then
        fc.yaw -= t.Delta.X * 0.004
        fc.pitch = math.clamp(fc.pitch - t.Delta.Y * 0.004, -1.5, 1.5)
    end
end))

-- تدريج الألوان
local cc
local grade = {bright = 0, contrast = 0, sat = 0}
local function updateGrade()
    if not cc then return end
    cc.Brightness = grade.bright / 100
    cc.Contrast = grade.contrast / 100
    cc.Saturation = grade.sat / 100
end
Apply.colorgrade = function(on)
    if on then
        cc = cc or new("ColorCorrectionEffect", {Name = "LegendCC", Parent = Lighting})
        cc.Enabled = true
        updateGrade()
    elseif cc then
        cc.Enabled = false
    end
end

-- إزالة المؤثرات
local fxSaved = {}
Apply.cleanfx = function(on)
    if on then
        fxSaved = {}
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") and e.Name ~= "LegendCC" then fxSaved[e] = e.Enabled e.Enabled = false end
        end
        for _, e in ipairs(cam():GetChildren()) do
            if e:IsA("PostEffect") then fxSaved[e] = e.Enabled e.Enabled = false end
        end
    else
        for e, v in pairs(fxSaved) do if e.Parent then e.Enabled = v end end
        fxSaved = {}
    end
end

-- الكروس هير
local crossFrame
local function buildCross()
    if crossFrame then crossFrame:Destroy() crossFrame = nil end
    if not S.crosshair then return end
    local sz, st = Settings.crossSize or 12, Settings.crossStyle or 1
    crossFrame = new("Frame", {Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(sz * 3, sz * 3), BackgroundTransparency = 1, ZIndex = 5})
    local function bar(w, h, x, y)
        local b = new("Frame", {Parent = crossFrame, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(w, h), BorderSizePixel = 0}, {})
        regC(b, "BackgroundColor3", "b")
        return b
    end
    if st == 1 then
        local len, gap = sz * 0.7, 3
        bar(2, len, 0, -(gap + len / 2)) bar(2, len, 0, gap + len / 2)
        bar(len, 2, -(gap + len / 2), 0) bar(len, 2, gap + len / 2, 0)
    elseif st == 2 then
        local d = bar(6, 6, 0, 0)
        cr(3).Parent = d
    else
        local ring = new("Frame", {Parent = crossFrame, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(sz * 1.4, sz * 1.4), BackgroundTransparency = 1}, {cr(500), new("UIStroke", {Color = T.b, Thickness = 2})})
        local d = bar(3, 3, 0, 0)
        cr(2).Parent = d
    end
end
Apply.crosshair = function() buildCross() end

function Feat.fpsBoost()
    notify("تحسين الأداء", "جاري تخفيف الرسوميات...", "info")
    task.spawn(function()
        Lighting.GlobalShadows = false
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") and e.Name ~= "LegendCC" then e.Enabled = false
            elseif e:IsA("Atmosphere") then e.Density = 0 end
        end
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic v.CastShadow = false
            elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then v.Enabled = false end
            n += 1
            if n % 600 == 0 then task.wait() end
        end
        pcall(function() settings().Rendering.QualityLevel = 1 end)
        notify("تحسين الأداء", "تم! الأداء أصبح أخف", "good")
    end)
end
function Feat.setFpsCap(v)
    if setfpscap then pcall(setfpscap, v) return true end
    return false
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
    if #Players:GetPlayers() <= 1 then
        LP:Kick("\nإعادة الدخول...")
        task.wait()
        TeleportService:Teleport(game.PlaceId, LP)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
    end
end
function Feat.serverhop()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if ok and res and res.data then
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
                return
            end
        end
    end
    notify("تبديل السيرفر", "ما لقيت سيرفر مناسب", "bad")
end
function Feat.setSpeed(v) S.speed = v S.speedSet = true local h = getHum() if h then h.WalkSpeed = v end if sliderSet.speed then sliderSet.speed(v) end end
function Feat.setJump(v)
    S.jump = v S.jumpSet = true
    local h = getHum()
    if h then pcall(function() h.UseJumpPower = true end) h.JumpPower = v end
    if sliderSet.jump then sliderSet.jump(v) end
end
function Feat.resetMove()
    S.speedSet, S.jumpSet = false, false
    local h = getHum()
    if h then h.WalkSpeed = orig.walk pcall(function() h.UseJumpPower = true end) h.JumpPower = orig.jump end
    if sliderSet.speed then sliderSet.speed(math.floor(orig.walk)) end
    if sliderSet.jump then sliderSet.jump(math.floor(orig.jump)) end
end

-- المواقع المحفوظة
local function wpList()
    local k = tostring(game.PlaceId)
    Settings.wps[k] = Settings.wps[k] or {}
    return Settings.wps[k]
end
local wpRefreshFn
function Feat.wpAdd(name)
    local r = getRoot()
    if not r then return false end
    name = (name and name ~= "") and name or "موقعي"
    local list = wpList()
    local p = r.Position
    local entry = {n = name, x = p.X, y = p.Y, z = p.Z}
    local found = false
    for i, w in ipairs(list) do if w.n == name then list[i] = entry found = true break end end
    if not found then list[#list + 1] = entry end
    saveSettings()
    if wpRefreshFn then wpRefreshFn() end
    return true
end
function Feat.wpGo(name)
    local r = getRoot()
    name = (name and name ~= "") and name or "موقعي"
    for _, w in ipairs(wpList()) do
        if w.n == name and r then r.CFrame = CFrame.new(w.x, w.y + 3, w.z) return true end
    end
    return false
end
function Feat.wpDel(name)
    local list = wpList()
    for i, w in ipairs(list) do
        if w.n == name then table.remove(list, i) saveSettings() if wpRefreshFn then wpRefreshFn() end return true end
    end
    return false
end

-- تحديث بيانات الشخصية
local function onChar(c)
    charParts = {}
    for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then charParts[d] = true end end
    if charConn then charConn:Disconnect() end
    charConn = c.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then charParts[d] = true end end)
    local h = c:WaitForChild("Humanoid", 10)
    c:WaitForChild("HumanoidRootPart", 10)
    if not alive then return end
    if h then
        orig.walk = h.WalkSpeed
        orig.jump = h.JumpPower
    end
    task.wait(0.4)
    if S.fly then Feat.setFly(true) end
    if S.spin then Feat.setSpin(true) end
    if S.freeze or S.freecam then local r = getRoot() if r then r.Anchored = true end end
    if S.airwalk then Apply.airwalk(true) end
end
if LP.Character then task.spawn(onChar, LP.Character) end
track(LP.CharacterAdded:Connect(onChar))

-- الحلقات الرئيسية
track(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.E then vertical = 1 elseif i.KeyCode == Enum.KeyCode.Q then vertical = -1 end
end))
track(UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.E or i.KeyCode == Enum.KeyCode.Q then vertical = 0 end
end))

local function moveVector(hum, look, right)
    local md = hum.MoveDirection
    if md.Magnitude <= 0 then return Vector3.zero end
    local fl, fr = Vector3.new(look.X, 0, look.Z), Vector3.new(right.X, 0, right.Z)
    local f = fl.Magnitude > 0 and md:Dot(fl.Unit) or 0
    local r = fr.Magnitude > 0 and md:Dot(fr.Unit) or 0
    return look * f + right * r
end

track(RunService.RenderStepped:Connect(function(dt)
    local root, hum = getRoot(), getHum()
    if S.freecam and hum then
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
            local d = UIS:GetMouseDelta()
            fc.yaw -= d.X * 0.0035
            fc.pitch = math.clamp(fc.pitch - d.Y * 0.0035, -1.5, 1.5)
        else
            UIS.MouseBehavior = Enum.MouseBehavior.Default
        end
        local rot = CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
        local vel = moveVector(hum, rot.LookVector, rot.RightVector) + Vector3.new(0, vertical, 0)
        fc.pos += vel * S.camSpeed * dt
        local c = cam()
        c.CameraType = Enum.CameraType.Scriptable
        c.CFrame = CFrame.new(fc.pos) * rot
    elseif S.fly and root and hum and flyObjs[1] and flyObjs[1].Parent then
        local c = cam()
        local vel = moveVector(hum, c.CFrame.LookVector, c.CFrame.RightVector)
        flyObjs[1].Velocity = (vel + Vector3.new(0, vertical, 0)) * S.flySpeed
        flyObjs[2].CFrame = c.CFrame
    end
    if hum and not S.fly and not S.freecam then
        if S.speedSet or S.sprint then
            local base = S.speedSet and S.speed or orig.walk
            local want = base * ((S.sprint and UIS:IsKeyDown(Enum.KeyCode.LeftShift)) and 2 or 1)
            if hum.WalkSpeed ~= want then hum.WalkSpeed = want end
        end
        if S.jumpSet then
            pcall(function() hum.UseJumpPower = true end)
            if hum.JumpPower ~= S.jump then hum.JumpPower = S.jump end
        end
    end
    if S.invis then
        for p in pairs(charParts) do if p.Parent then p.LocalTransparencyModifier = 1 end end
    end
end))

track(RunService.Stepped:Connect(function()
    if S.noclip then
        for p in pairs(charParts) do
            if p.Parent then
                if p.CanCollide then p.CanCollide = false end
            else
                charParts[p] = nil
            end
        end
    end
end))

local acc = 0
track(RunService.Heartbeat:Connect(function(dt)
    local root, hum = getRoot(), getHum()
    if S.god and hum and hum.Health > 0 and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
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
    if acc >= 0.25 then
        acc = 0
        if S.esp then updateESP() end
    end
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
            deleted[#deleted + 1] = {t, t.Parent}
            t.Parent = nil
        end
    end
end))

track(LP.Idled:Connect(function()
    if S.antiafk then
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end
end))

------------------------------------------------------------
-- الأوامر
------------------------------------------------------------
local Commands, cmdList, allNames = {}, {}, {}
local function cmd(name, usage, desc, fn, aliases)
    local c = {name = name, usage = PREFIX .. usage, desc = desc, fn = fn}
    Commands[name] = c
    cmdList[#cmdList + 1] = c
    allNames[#allNames + 1] = {name, c}
    for _, a in ipairs(aliases or {}) do
        Commands[a] = c
        allNames[#allNames + 1] = {a, c}
    end
end
local function parseBool(a)
    if a == "on" or a == "1" or a == "true" or a == "تشغيل" then return true end
    if a == "off" or a == "0" or a == "false" or a == "ايقاف" then return false end
    return nil
end
local function flagCmd(name, key, desc, aliases)
    cmd(name, name .. " [on/off]", desc, function(a) setFlag(key, parseBool(a[1])) end, aliases)
end
local photoFn

cmd("speed", "speed <رقم>", "تغيير سرعة المشي (بدون رقم = إرجاع الافتراضي)", function(a)
    if a[1] then Feat.setSpeed(tonumber(a[1]) or 16) notify("السرعة", tostring(S.speed), "good")
    else Feat.resetMove() notify("السرعة", "تم الإرجاع للافتراضي", "info") end
end, {"ws", "سرعة"})
cmd("jump", "jump <رقم>", "تغيير قوة القفز", function(a) Feat.setJump(tonumber(a[1]) or 50) notify("القفز", tostring(S.jump), "good") end, {"jp", "قفز"})
cmd("flyspeed", "flyspeed <رقم>", "سرعة الطيران", function(a) S.flySpeed = tonumber(a[1]) or 60 notify("سرعة الطيران", tostring(S.flySpeed), "good") end, {"fs", "سرعة_الطيران"})
cmd("gravity", "gravity <رقم>", "تغيير الجاذبية", function(a) Workspace.Gravity = tonumber(a[1]) or origGravity notify("الجاذبية", tostring(Workspace.Gravity), "good") end, {"جاذبية"})
cmd("fov", "fov <رقم>", "مجال الرؤية", function(a) cam().FieldOfView = tonumber(a[1]) or 70 notify("مجال الرؤية", tostring(cam().FieldOfView), "good") end, {"مجال_الرؤية"})
cmd("time", "time <0-24>", "تغيير وقت اليوم", function(a) Lighting.ClockTime = tonumber(a[1]) or 14 S.lockTime = Lighting.ClockTime notify("الوقت", tostring(Lighting.ClockTime), "good") end, {"وقت"})
cmd("fps", "fps <رقم>", "تحديد سقف الإطارات (إن كان المحاكي يدعم)", function(a)
    local v = tonumber(a[1]) or 60
    notify("سقف الإطارات", Feat.setFpsCap(v) and tostring(v) or "المحاكي لا يدعم هذه الميزة", Feat.setFpsCap(v) and "good" or "bad")
end, {"fpscap"})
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
flagCmd("freecam", "freecam", "الكاميرا الحرة", {"fc", "كاميرا"})
flagCmd("crosshair", "crosshair", "إظهار كروس هير في المنتصف", {"ch", "كروس"})
flagCmd("colorgrade", "colorgrade", "تدريج الألوان", {"cg", "الوان"})
flagCmd("cleanfx", "cleanfx", "إزالة مؤثرات الإضاءة (بلوم/ضبابية)", {"clean", "تنظيف"})
cmd("photo", "photo", "وضع التصوير (إخفاء الواجهة)", function() if photoFn then photoFn(true) end end, {"تصوير"})
cmd("undelete", "undelete", "استرجاع آخر جزء محذوف", function()
    local d = table.remove(deleted)
    if d then d[1].Parent = d[2] notify("استرجاع", "تم استرجاع الجزء", "good") else notify("استرجاع", "لا يوجد شيء", "warn") end
end, {"استرجاع"})
cmd("goto", "goto <لاعب>", "الانتقال إلى لاعب", function(a)
    local p = findPlayer(a[1])
    if p and Feat.teleportTo(p) then notify("انتقال", "تم الانتقال إلى " .. p.DisplayName, "good") else notify("انتقال", "اللاعب غير موجود", "bad") end
end, {"tp", "to", "انتقال"})
cmd("follow", "follow <لاعب>", "مرافقة لاعب تلقائياً", function(a)
    local p = findPlayer(a[1])
    if p and p ~= LP then S.follow = p notify("مرافقة", "ترافق " .. p.DisplayName, "good") else notify("مرافقة", "اللاعب غير موجود", "bad") end
end, {"مرافقة"})
cmd("unfollow", "unfollow", "إيقاف المرافقة", function() S.follow = nil notify("مرافقة", "تم الإيقاف", "bad") end, {"ايقاف_المرافقة"})
cmd("view", "view <لاعب>", "مراقبة لاعب", function(a)
    local p = findPlayer(a[1])
    if p and Feat.view(p) then notify("مراقبة", p.DisplayName, "good") else notify("مراقبة", "اللاعب غير موجود", "bad") end
end, {"spectate", "مراقبة"})
cmd("unview", "unview", "إيقاف المراقبة", function() Feat.unview() notify("مراقبة", "تم الإيقاف", "bad") end, {"unspectate", "ايقاف_المراقبة"})
cmd("save", "save <اسم>", "حفظ موقعك الحالي", function(a)
    if Feat.wpAdd(a[1]) then notify("حفظ الموقع", a[1] or "موقعي", "good") end
end, {"حفظ"})
cmd("load", "load <اسم>", "الانتقال لموقع محفوظ", function(a)
    if Feat.wpGo(a[1]) then notify("الموقع", "تم الانتقال", "good") else notify("الموقع", "غير محفوظ", "bad") end
end, {"موقع"})
cmd("delwp", "delwp <اسم>", "حذف موقع محفوظ", function(a)
    if Feat.wpDel(a[1] or "موقعي") then notify("الموقع", "تم الحذف", "good") else notify("الموقع", "غير موجود", "bad") end
end, {"حذف_موقع"})
cmd("spawn", "spawn", "الانتقال إلى نقطة الظهور", function()
    local s, r = Workspace:FindFirstChildWhichIsA("SpawnLocation", true), getRoot()
    if s and r then r.CFrame = s.CFrame + Vector3.new(0, 5, 0) notify("نقطة الظهور", "تم", "good") else notify("نقطة الظهور", "غير موجودة", "bad") end
end, {"سبون"})
cmd("coords", "coords", "نسخ إحداثياتك", function()
    local r = getRoot()
    if r then
        local p = r.Position
        local s = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
        notify("الإحداثيات", s .. (copy(s) and "  (تم النسخ)" or ""), "info")
    end
end, {"احداثيات"})
cmd("sit", "sit", "الجلوس", function() local h = getHum() if h then h.Sit = true end end, {"جلوس"})
cmd("heal", "heal", "شفاء كامل", function() local h = getHum() if h then h.Health = h.MaxHealth end notify("شفاء", "تم", "good") end, {"شفاء"})
cmd("reset", "reset", "إعادة إحياء الشخصية", function() local h = getHum() if h then h.Health = 0 end end, {"re", "respawn", "موت"})
cmd("fpsboost", "fpsboost", "تحسين الأداء وتقليل اللاق", function() Feat.fpsBoost() end, {"تحسين_الاداء"})
cmd("rejoin", "rejoin", "إعادة الدخول للسيرفر", function() Feat.rejoin() end, {"rj", "اعادة"})
cmd("serverhop", "serverhop", "الانتقال لسيرفر آخر", function() notify("تبديل السيرفر", "جاري البحث...", "info") Feat.serverhop() end, {"shop", "تبديل"})
cmd("cmds", "cmds", "عرض عدد الأوامر", function() notify("الأوامر", #cmdList .. " أمر — افتح تبويب الأوامر", "info") end, {"الاوامر"})
cmd("close", "close", "إغلاق السكربت وإزالته", function() if env.LegendAdminUnload then env.LegendAdminUnload() end end, {"exit", "اغلاق"})

local function runCommand(text)
    text = text:gsub("^%s+", "")
    if text:sub(1, #PREFIX) == PREFIX then text = text:sub(#PREFIX + 1) end
    local args = {}
    for w in text:gmatch("%S+") do args[#args + 1] = w end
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
-- أوامر الشات (تظهر رسائلها لباقي اللاعبين، لذلك هي مطفأة افتراضياً)
track(LP.Chatted:Connect(function(m)
    if S.chatcmds and m:sub(1, #PREFIX) == PREFIX then runCommand(m) end
end))

------------------------------------------------------------
-- شاشة التحميل  —  "بوابة الأسطورة"
------------------------------------------------------------
local function runLoading(onReveal)
    local vp = cam().ViewportSize
    local live = true
    local spinners = {}
    local root = new("Frame", {Name = "Loading", Parent = Gui, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, ClipsDescendants = true, Active = true})
    local bg = new("Frame", {Parent = root, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 100}, {
        new("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(4, 4, 10), Color3.fromRGB(22, 9, 40)), Rotation = 90}),
    })
    local fx = new("Frame", {Parent = root, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 101})

    -- سديم متحرك
    local n1 = orb(fx, T.a, 760, UDim2.fromScale(0.22, 0.3), 9, 0.978, 101)
    local n2 = orb(fx, T.gold, 640, UDim2.fromScale(0.8, 0.72), 9, 0.982, 101)
    loop(n1, 7, {Position = UDim2.fromScale(0.3, 0.4)})
    loop(n2, 9, {Position = UDim2.fromScale(0.7, 0.6)})

    -- نجوم
    for i = 1, 70 do
        local s = math.random(1, 3)
        local f = new("Frame", {Parent = fx, Size = UDim2.fromOffset(s, s), Position = UDim2.fromScale(math.random(), math.random()), BackgroundColor3 = (i % 6 == 0) and T.gold or Color3.new(1, 1, 1), BackgroundTransparency = 0.2 + math.random() * 0.4, BorderSizePixel = 0, ZIndex = 102}, {cr(3)})
        loop(f, 0.8 + math.random() * 2, {BackgroundTransparency = 0.95})
    end

    -- شهب تعبر الشاشة
    task.spawn(function()
        while live and root.Parent do
            task.wait(0.4 + math.random() * 1.1)
            if not live then break end
            local m = new("Frame", {
                Parent = fx, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(math.random(80, 140), 2), Rotation = -35,
                Position = UDim2.new(0.3 + math.random() * 0.8, 0, 0, -30), BackgroundColor3 = (math.random() > 0.5) and T.gold or T.b,
                BorderSizePixel = 0, ZIndex = 103,
            }, {new("UIGradient", {Transparency = NumberSequence.new(0, 1)})})
            local sx = m.Position.X.Scale
            tween(m, 1.3, {Position = UDim2.new(sx, -737, 0, 486)}, Enum.EasingStyle.Linear)
            task.delay(1.4, function() m:Destroy() end)
        end
    end)

    -- المسرح
    local stage = new("Frame", {Parent = root, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(760, 580), BackgroundTransparency = 1, ZIndex = 105}, {
        new("UIScale", {Scale = math.min(1, vp.X / 800, vp.Y / 600)}),
    })
    local CX, CY = 380, 215
    local center = UDim2.fromOffset(CX, CY)

    -- أشعة الشمس الذهبية
    local rays = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(560, 560), BackgroundTransparency = 1, ZIndex = 106})
    for i = 0, 11 do
        new("Frame", {Parent = rays, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(560, 3), Rotation = i * 15, BackgroundColor3 = T.gold, BackgroundTransparency = 0.5, BorderSizePixel = 0}, {
            new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})}),
        })
    end
    spinners[#spinners + 1] = {rays, 5}

    local glow = orb(stage, T.gold, 330, center, 8, 0.965, 107)
    loop(glow, 1.4, {Size = UDim2.fromOffset(390, 390)})

    -- حلقات الألماس
    local function diamonds(count, radius, size, speed, col)
        local h = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(radius * 2, radius * 2), BackgroundTransparency = 1, ZIndex = 108})
        for i = 0, count - 1 do
            local a = math.rad(i * 360 / count)
            new("Frame", {Parent = h, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * radius, 0.5, -math.cos(a) * radius), Size = UDim2.fromOffset(size, size), Rotation = 45 + i * 360 / count, BackgroundColor3 = col, BorderSizePixel = 0})
        end
        spinners[#spinners + 1] = {h, speed}
        return h
    end
    diamonds(28, 160, 7, 14, T.gold)
    diamonds(14, 122, 11, -26, T.a)
    diamonds(7, 86, 14, 48, T.b)
    for _, r in ipairs({172, 136, 102}) do
        local c = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(r * 2, r * 2), BackgroundTransparency = 1, ZIndex = 108}, {cr(1000)})
        local st = new("UIStroke", {Parent = c, Thickness = 1.5, Color = Color3.new(1, 1, 1), Transparency = 0.2})
        local g = new("UIGradient", {Parent = st, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.gold), ColorSequenceKeypoint.new(0.5, T.a), ColorSequenceKeypoint.new(1, T.gold)})})
        spinners[#spinners + 1] = {g, 70}
    end

    -- النواة والتاج
    local coreF = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(0, 0), BackgroundColor3 = Color3.fromRGB(14, 10, 26), BorderSizePixel = 0, ZIndex = 110}, {cr(1000)})
    local cst = new("UIStroke", {Parent = coreF, Thickness = 3, Color = Color3.new(1, 1, 1)})
    spinners[#spinners + 1] = {new("UIGradient", {Parent = cst, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.gold), ColorSequenceKeypoint.new(0.5, T.b), ColorSequenceKeypoint.new(1, T.gold)})}), 150}
    local crown = new("TextLabel", {Parent = coreF, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.62, 0.62), BackgroundTransparency = 1, Text = "👑", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), ZIndex = 111})
    tween(coreF, 1.1, {Size = UDim2.fromOffset(110, 110)}, Enum.EasingStyle.Back)

    -- كرات مدارية
    for k = 0, 2 do
        local h = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(372, 372), BackgroundTransparency = 1, Rotation = k * 120, ZIndex = 109})
        orb(h, Color3.new(1, 1, 1), 22, UDim2.new(0.5, 0, 0, 0), 4, 0.6, 109)
        new("Frame", {Parent = h, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 110}, {cr(4)})
        spinners[#spinners + 1] = {h, 90}
    end

    -- العنوان
    local title = new("TextLabel", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, 440), Size = UDim2.fromOffset(600, 80), BackgroundTransparency = 1, Text = "الأسطورة", Font = Enum.Font.GothamBlack, TextSize = 66, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, ZIndex = 112})
    local tg = new("UIGradient", {Parent = title, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.gold), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(1, T.gold)})})
    local tst = new("UIStroke", {Parent = title, Color = T.gold, Thickness = 2, Transparency = 1})
    local eng = new("TextLabel", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CX, 490), Size = UDim2.fromOffset(600, 22), BackgroundTransparency = 1, Text = "L  E  G  E  N  D     A  D  M  I  N", Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = T.dim, TextTransparency = 1, ZIndex = 112})

    -- شريط الطاقة
    local BW = 400
    local status = new("TextLabel", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(CX, 514), Size = UDim2.fromOffset(BW, 20), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 112})
    local pct = new("TextLabel", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(CX, 514), Size = UDim2.fromOffset(BW, 20), BackgroundTransparency = 1, Text = "0%", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = T.gold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 112})
    local barBg = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(CX, 540), Size = UDim2.fromOffset(BW, 6), BackgroundColor3 = Color3.fromRGB(30, 26, 52), BorderSizePixel = 0, ZIndex = 112}, {cr(3)})
    local fill = new("Frame", {Parent = barBg, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 113}, {
        cr(3), new("UIGradient", {Color = ColorSequence.new(T.a, T.gold)}),
    })
    orb(fill, T.gold, 30, UDim2.new(1, 0, 0.5, 0), 5, 0.6, 114)
    new("Frame", {Parent = fill, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 115}, {cr(5)})

    -- نصائح
    local tip = new("TextLabel", {Parent = root, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -22), Size = UDim2.fromOffset(640, 22), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = T.dim, TextTransparency = 1, ZIndex = 112})
    local tips = {"💡 RightShift لإظهار أو إخفاء اللوحة", "💡 اكتب أي أمر بالشريط السفلي وسيظهر لك الاقتراح", "💡 اضغط F للطيران و N لاختراق الجدران", "💡 Y كاميرا حرة • H وضع التصوير", "💡 غيّر الألوان والاختصارات من الإعدادات"}
    task.spawn(function()
        local k = 1
        while live and tip.Parent do
            tip.Text = tips[k]
            k = k % #tips + 1
            tween(tip, 0.4, {TextTransparency = 0.1})
            task.wait(2.2)
            tween(tip, 0.4, {TextTransparency = 1})
            task.wait(0.45)
        end
    end)

    local spinConn = RunService.RenderStepped:Connect(function(dt)
        for _, s in ipairs(spinners) do s[1].Rotation = (s[1].Rotation + s[2] * dt) % 360 end
        tg.Offset = Vector2.new(math.sin(os.clock() * 1.4) * 0.8, 0)
    end)

    -- الظهور
    task.wait(0.5)
    tween(title, 0.9, {TextTransparency = 0}, Enum.EasingStyle.Quint)
    tween(tst, 0.9, {Transparency = 0.6})
    task.wait(0.5)
    tween(eng, 0.8, {TextTransparency = 0})

    local steps = {
        {"إيقاظ النواة الأسطورية...", 16}, {"تحميل الأوامر والقدرات...", 38}, {"نسج الواجهة الرئيسية...", 62},
        {"إضفاء السحر على الأنميشن...", 86}, {"اكتمل — أهلاً بالأسطورة!", 100},
    }
    local cur = 0
    for _, st in ipairs(steps) do
        status.Text = st[1]
        status.TextTransparency = 1
        tween(status, 0.3, {TextTransparency = 0})
        tween(fill, 0.8, {Size = UDim2.new(st[2] / 100, 0, 1, 0)})
        for v = cur, st[2] do
            pct.Text = v .. "%"
            task.wait(0.013)
        end
        cur = st[2]
        task.wait(0.25)
    end
    task.wait(0.4)

    -- الخاتمة: وميض + موجة + تحطّم البلاط
    local flash = new("Frame", {Parent = root, Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.gold, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 130})
    tween(flash, 0.12, {BackgroundTransparency = 0.45})
    local wave = new("Frame", {Parent = stage, AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(200, 200), BackgroundTransparency = 1, ZIndex = 120}, {cr(1000)})
    local ws = new("UIStroke", {Parent = wave, Color = T.gold, Thickness = 5, Transparency = 0})
    tween(wave, 1, {Size = UDim2.fromOffset(2600, 2600)}, Enum.EasingStyle.Quad)
    tween(ws, 1, {Transparency = 1})
    task.wait(0.14)
    tween(flash, 0.5, {BackgroundTransparency = 1})
    fadeAll(stage, 0.5)
    fadeAll(fx, 0.5)
    fadeAll(tip, 0.3)
    task.wait(0.55)
    live = false

    local cols, rows = 12, 7
    for r = 0, rows - 1 do
        for c = 0, cols - 1 do
            local nx, ny = (c + 0.5) / cols, (r + 0.5) / rows
            local t = new("Frame", {Parent = root, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(nx, ny), Size = UDim2.fromScale(1 / cols + 0.003, 1 / rows + 0.004), BackgroundColor3 = Color3.fromRGB(12, 8, 26), BorderSizePixel = 0, ZIndex = 140})
            local d = math.sqrt(((nx - 0.5) * 1.6) ^ 2 + (ny - 0.5) ^ 2)
            task.delay(d * 0.55, function()
                if t.Parent then
                    tween(t, 0.5, {Size = UDim2.fromScale(0, 0), BackgroundTransparency = 0.5}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                end
            end)
        end
    end
    bg.BackgroundTransparency = 1
    if onReveal then task.spawn(onReveal) end
    task.wait(1.4)
    spinConn:Disconnect()
    root:Destroy()
end

------------------------------------------------------------
-- الواجهة الرئيسية
------------------------------------------------------------
local mainRoot, floatBtn
local setOpenFn

local function buildUI()
    local W, H = 720, 460
    local vp = cam().ViewportSize
    local autoScale = math.clamp(math.min(vp.X / (W + 40), vp.Y / (H + 40)), 0.45, 1)
    local baseScale = (Settings.scale and Settings.scale > 0) and Settings.scale / 100 or autoScale

    mainRoot = new("Frame", {Name = "Root", Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1})
    local uiScale = new("UIScale", {Parent = mainRoot, Scale = baseScale * 0.7})

    -- هالة خارجية
    local glows = {}
    for i, ex in ipairs({10, 24, 42}) do
        glows[i] = new("Frame", {Parent = mainRoot, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, ex, 1, ex), BackgroundColor3 = (i == 2) and T.b or T.a, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1}, {cr(18 + ex / 2)})
        regC(glows[i], "BackgroundColor3", (i == 2) and "b" or "a")
    end

    local main = new("CanvasGroup", {Name = "Main", Parent = mainRoot, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 2}, {cr(18)})
    local bgGrad = new("UIGradient", {Parent = main, Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(14, 11, 28), Color3.fromRGB(7, 7, 15))})
    local mstroke = new("UIStroke", {Parent = main, Thickness = 2.5, Color = Color3.new(1, 1, 1), Transparency = 0.1})
    local mg = regG(new("UIGradient", {Parent = mstroke}))
    track(RunService.RenderStepped:Connect(function(dt)
        mg.Rotation = (mg.Rotation + 40 * dt) % 360
        bgGrad.Rotation = (bgGrad.Rotation + 4 * dt) % 360
    end))

    -- غبار متطاير بالخلفية
    for i = 1, 14 do
        task.spawn(function()
            task.wait(math.random() * 5)
            local d = new("Frame", {Parent = main, Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)), BackgroundColor3 = (i % 2 == 0) and T.a or T.b, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1}, {cr(4)})
            regC(d, "BackgroundColor3", (i % 2 == 0) and "a" or "b")
            while alive and main.Parent do
                local x = math.random()
                d.Position = UDim2.fromScale(x, 1.02)
                d.BackgroundTransparency = 0.65
                local t = math.random(60, 110) / 10
                tween(d, t, {Position = UDim2.fromScale(x, -0.05), BackgroundTransparency = 1}, Enum.EasingStyle.Linear)
                task.wait(t)
            end
        end)
    end

    ------------------------------------------------ الرأس
    local header = new("Frame", {Parent = main, Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, ZIndex = 5, ClipsDescendants = true})
    local hline = new("Frame", {Parent = header, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6})
    new("UIGradient", {Parent = hline, Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.a), ColorSequenceKeypoint.new(0.5, T.gold), ColorSequenceKeypoint.new(1, T.b)}), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.2), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1)})})
    local logo = new("Frame", {Parent = header, Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, -54, 0.5, -20), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6}, {cr(13)})
    local lg = regG(new("UIGradient", {Parent = logo, Rotation = 45}))
    new("TextLabel", {Parent = logo, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "👑", TextSize = 22, Font = Enum.Font.GothamBold, ZIndex = 7})
    new("TextLabel", {Parent = header, BackgroundTransparency = 1, Position = UDim2.new(1, -260, 0, 9), Size = UDim2.fromOffset(196, 24), Text = "الأسطورة", Font = Enum.Font.GothamBlack, TextSize = 23, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
    new("TextLabel", {Parent = header, BackgroundTransparency = 1, Position = UDim2.new(1, -260, 0, 34), Size = UDim2.fromOffset(196, 16), Text = "LEGEND ADMIN  •  v3.0", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.gold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})

    local function winBtn(txt, x, col)
        local b = new("TextButton", {Parent = header, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(0, x, 0.5, -13), BackgroundColor3 = col, BackgroundTransparency = 0.15, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 8}, {cr(13)})
        b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0, Size = UDim2.fromOffset(29, 29), Position = UDim2.new(0, x - 1.5, 0.5, -14.5)}) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.15, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(0, x, 0.5, -13)}) end)
        return b
    end
    local closeB = winBtn("✕", 14, T.bad)
    local miniB = winBtn("–", 46, T.warn)

    local function chip(x, w)
        local c = new("Frame", {Parent = header, Size = UDim2.fromOffset(w, 26), Position = UDim2.new(0, x, 0.5, -13), BackgroundColor3 = T.card, BorderSizePixel = 0, ZIndex = 6}, {cr(13), sk(Color3.new(1, 1, 1), 1, 0.92)})
        return new("TextLabel", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.text, ZIndex = 7})
    end
    local fpsChip, pingChip, plrChip, clockChip = chip(84, 74), chip(164, 84), chip(254, 56), chip(316, 62)

    do -- سحب النافذة
        local dragging, ds, sp
        track(header.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, ds, sp = true, i.Position, mainRoot.Position
                i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
            end
        end))
        track(UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - ds
                mainRoot.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end
        end))
    end

    ------------------------------------------------ الجانب والمحتوى
    local side = new("ScrollingFrame", {Parent = main, Position = UDim2.new(1, -166, 0, 66), Size = UDim2.new(0, 156, 1, -76), BackgroundColor3 = T.panel, BackgroundTransparency = 0.1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 4}, {cr(14)})
    local content = new("Frame", {Parent = main, Position = UDim2.fromOffset(10, 66), Size = UDim2.new(1, -188, 1, -76), BackgroundTransparency = 1, ZIndex = 4})
    local pagesHolder = new("Frame", {Parent = content, Size = UDim2.new(1, 0, 1, -50), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4})

    ------------------------------------------------ شريط الأوامر + الاقتراحات
    local bar = new("Frame", {Parent = content, Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = T.panel, BorderSizePixel = 0, ZIndex = 6}, {cr(12), sk(Color3.new(1, 1, 1), 1, 0.9)})
    local barStroke = bar:FindFirstChildOfClass("UIStroke")
    local badge = new("Frame", {Parent = bar, Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -38, 0.5, -14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7}, {cr(9)})
    regG(new("UIGradient", {Parent = badge}))
    new("TextLabel", {Parent = badge, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ";", Font = Enum.Font.GothamBlack, TextSize = 19, TextColor3 = Color3.new(1, 1, 1), ZIndex = 8})
    local cmdBox = new("TextBox", {Parent = bar, BackgroundTransparency = 1, Position = UDim2.fromOffset(84, 0), Size = UDim2.new(1, -130, 1, 0), Text = "", PlaceholderText = "اكتب أمراً… مثال: speed 100", PlaceholderColor3 = T.dim, Font = Enum.Font.Code, TextSize = 15, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 7})
    local runB = new("TextButton", {Parent = bar, Size = UDim2.fromOffset(66, 28), Position = UDim2.new(0, 8, 0.5, -14), BackgroundColor3 = T.card2, Text = "تنفيذ", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.text, AutoButtonColor = true, ZIndex = 7}, {cr(9)})

    local sugg = new("Frame", {Parent = content, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -46), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = T.panel, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 20}, {
        cr(12), sk(Color3.new(1, 1, 1), 1, 0.85), new("UIListLayout", {Padding = UDim.new(0, 0)}),
    })
    local history, histIdx = {}, 0
    local function hideSugg() sugg.Visible = false sugg.Size = UDim2.new(1, 0, 0, 0) end
    local function showSugg(list)
        for _, c in ipairs(sugg:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        if #list == 0 then hideSugg() return end
        for _, c in ipairs(list) do
            local b = new("TextButton", {Parent = sugg, Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.card, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 21})
            local u = new("TextLabel", {Parent = b, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.45, 0, 1, 0), Text = c.usage, Font = Enum.Font.Code, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 22})
            regC(u, "TextColor3", "b")
            new("TextLabel", {Parent = b, BackgroundTransparency = 1, Position = UDim2.new(0.45, 0, 0, 0), Size = UDim2.new(0.55, -12, 1, 0), Text = c.desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 22})
            b.MouseEnter:Connect(function() tween(b, 0.1, {BackgroundTransparency = 0.3}) end)
            b.MouseLeave:Connect(function() tween(b, 0.1, {BackgroundTransparency = 1}) end)
            b.MouseButton1Click:Connect(function() cmdBox.Text = c.name .. " " cmdBox:CaptureFocus() end)
        end
        sugg.Visible = true
        tween(sugg, 0.15, {Size = UDim2.new(1, 0, 0, #list * 30)})
    end
    local function exec()
        local t = cmdBox.Text
        if t ~= "" then
            history[#history + 1] = t
            histIdx = #history + 1
            runCommand(t)
            cmdBox.Text = ""
            hideSugg()
        end
    end
    track(cmdBox.FocusLost:Connect(function(enter)
        if enter then exec() end
        tween(barStroke, 0.2, {Transparency = 0.9})
        task.delay(0.15, hideSugg)
    end))
    track(cmdBox.Focused:Connect(function() tween(barStroke, 0.2, {Transparency = 0.1, Color = T.a}) end))
    runB.MouseButton1Click:Connect(exec)
    track(cmdBox:GetPropertyChangedSignal("Text"):Connect(function()
        local w = (cmdBox.Text:match("^%s*;?(%S*)") or ""):lower()
        if w == "" or cmdBox.Text:find("%s", #w + 1) and cmdBox.Text:match("^%s*;?%S+%s") then hideSugg() return end
        local out, seen = {}, {}
        for _, e in ipairs(allNames) do
            if not seen[e[2]] and e[1]:sub(1, #w) == w then seen[e[2]] = true out[#out + 1] = e[2] end
        end
        for _, e in ipairs(allNames) do
            if not seen[e[2]] and e[1]:find(w, 1, true) then seen[e[2]] = true out[#out + 1] = e[2] end
        end
        while #out > 5 do table.remove(out) end
        showSugg(out)
    end))
    track(UIS.InputBegan:Connect(function(i)
        if not cmdBox:IsFocused() then return end
        if i.KeyCode == Enum.KeyCode.Up and #history > 0 then
            histIdx = math.max(1, histIdx - 1)
            cmdBox.Text = history[histIdx] or ""
            cmdBox.CursorPosition = #cmdBox.Text + 1
        elseif i.KeyCode == Enum.KeyCode.Down and #history > 0 then
            histIdx = math.min(#history + 1, histIdx + 1)
            cmdBox.Text = history[histIdx] or ""
            cmdBox.CursorPosition = #cmdBox.Text + 1
        end
    end))

    ----------------------------------------------------------------
    -- مكونات الواجهة
    ----------------------------------------------------------------
    local TABS = {{"الرئيسية", "🏠"}, {"اللاعب", "👤"}, {"المرئيات", "👁"}, {"العالم", "🌍"}, {"اللاعبين", "🌐"}, {"الأدوات", "🧰"}, {"الأوامر", "⌨"}, {"الإعدادات", "⚙"}}
    local TAB_H, TAB_STEP = 38, 42
    local tabHolder = new("Frame", {Parent = side, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, #TABS * TAB_STEP), BackgroundTransparency = 1, ZIndex = 5})
    local hl = new("Frame", {Parent = tabHolder, Size = UDim2.new(1, 0, 0, TAB_H), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 5}, {cr(11), sk(T.gold, 1, 0.5)})
    regG(new("UIGradient", {Parent = hl}))
    local hlBar = new("Frame", {Parent = hl, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(3, 18), BackgroundColor3 = T.gold, BorderSizePixel = 0, ZIndex = 6}, {cr(2)})

    local tabs, pageList, currentTab = {}, {}, nil
    local function selectTab(name)
        if currentTab == name then return end
        currentTab = name
        for i, t in ipairs(TABS) do
            local on = t[1] == name
            tween(tabs[t[1]], 0.25, {TextColor3 = on and Color3.new(1, 1, 1) or T.dim})
            local pg = pageList[t[1]]
            if on then
                tween(hl, 0.4, {Position = UDim2.fromOffset(0, (i - 1) * TAB_STEP)}, Enum.EasingStyle.Back)
                pg.Visible = true
                pg.Position = UDim2.fromOffset(0, 18)
                pg.GroupTransparency = 1
                tween(pg, 0.4, {Position = UDim2.fromOffset(0, 0), GroupTransparency = 0})
            else
                pg.Visible = false
            end
        end
    end
    local function addTab(i, name, icon)
        local b = new("TextButton", {Parent = tabHolder, Position = UDim2.fromOffset(0, (i - 1) * TAB_STEP), Size = UDim2.new(1, 0, 0, TAB_H), BackgroundTransparency = 1, Text = icon .. "  " .. name, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, AutoButtonColor = false, ZIndex = 7}, {
            new("UIPadding", {PaddingRight = UDim.new(0, 14)}),
        })
        b.MouseEnter:Connect(function() if currentTab ~= name then tween(b, 0.15, {TextColor3 = T.text}) end end)
        b.MouseLeave:Connect(function() if currentTab ~= name then tween(b, 0.15, {TextColor3 = T.dim}) end end)
        b.MouseButton1Click:Connect(function() selectTab(name) end)
        tabs[name] = b
        local cg = new("CanvasGroup", {Parent = pagesHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 4})
        local pg = new("ScrollingFrame", {Parent = cg, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.a, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 4}, {
            new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
            new("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8)}),
        })
        pageList[name] = cg
        return pg
    end
    local P = {}
    for i, t in ipairs(TABS) do P[t[1]] = addTab(i, t[1], t[2]) end

    -- بطاقة المستخدم أسفل القائمة الجانبية
    local uc = new("Frame", {Parent = main, Position = UDim2.new(1, -158, 1, -62), Size = UDim2.fromOffset(140, 44), BackgroundColor3 = T.card, BorderSizePixel = 0, ZIndex = 9}, {cr(12), sk(T.gold, 1, 0.7)})
    local av = new("ImageLabel", {Parent = uc, Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -38, 0.5, -16), BackgroundColor3 = T.card2, BorderSizePixel = 0, Image = "", ZIndex = 10}, {cr(16)})
    new("TextLabel", {Parent = uc, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -52, 0, 18), Text = LP.DisplayName, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 10})
    new("TextLabel", {Parent = uc, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 23), Size = UDim2.new(1, -52, 0, 14), Text = "@" .. LP.Name, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 10})
    side.Size = UDim2.new(0, 156, 1, -134)

    local thumbCache = {}
    local function loadThumb(userId, label)
        if thumbCache[userId] then label.Image = thumbCache[userId] return end
        task.spawn(function()
            local ok, img = pcall(function() return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
            if ok and img then thumbCache[userId] = img if label.Parent then label.Image = img end end
        end)
    end
    loadThumb(LP.UserId, av)

    -- عناصر
    local function card(parent, h)
        return new("Frame", {Parent = parent, Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.card, BorderSizePixel = 0, ZIndex = 5}, {cr(12), sk(Color3.new(1, 1, 1), 1, 0.94)})
    end
    local function hover(c)
        local st = c:FindFirstChildOfClass("UIStroke")
        if not st then return end
        c.MouseEnter:Connect(function() tween(st, 0.2, {Transparency = 0.6, Color = T.a}) end)
        c.MouseLeave:Connect(function() tween(st, 0.2, {Transparency = 0.94, Color = Color3.new(1, 1, 1)}) end)
    end
    local function section(pg, txt)
        local f = new("Frame", {Parent = pg, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, ZIndex = 5})
        local b = new("Frame", {Parent = f, Size = UDim2.fromOffset(4, 16), Position = UDim2.new(1, -4, 0.5, -8), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6}, {cr(2)})
        regG(new("UIGradient", {Parent = b, Rotation = 90}))
        new("TextLabel", {Parent = f, BackgroundTransparency = 1, Size = UDim2.new(1, -14, 1, 0), Text = txt, Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
    end
    local function rowText(c, icon, text, desc, leftPad)
        local rp = icon and 56 or 14
        if icon then
            local ib = new("Frame", {Parent = c, Size = UDim2.fromOffset(34, 34), Position = UDim2.new(1, -46, 0.5, -17), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 6}, {cr(10)})
            regG(new("UIGradient", {Parent = ib, Rotation = 45}))
            new("TextLabel", {Parent = ib, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = icon, TextSize = 17, Font = Enum.Font.GothamBold, ZIndex = 7})
        end
        local left = leftPad or 74
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, left, 0, desc and 7 or 0), Size = UDim2.new(1, -(left + rp), 0, desc and 20 or c.Size.Y.Offset), Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
        if desc then
            new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.new(0, left, 0, 27), Size = UDim2.new(1, -(left + rp), 0, 16), Text = desc, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
        end
    end
    local function toggle(pg, icon, text, desc, key)
        local c = card(pg, 54)
        hover(c)
        rowText(c, icon, text, desc)
        local trk = new("Frame", {Parent = c, Size = UDim2.fromOffset(46, 24), Position = UDim2.new(0, 14, 0.5, -12), BackgroundColor3 = T.card2, BorderSizePixel = 0, ZIndex = 6}, {cr(12)})
        local fill = new("Frame", {Parent = trk, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6}, {cr(12)})
        regG(new("UIGradient", {Parent = fill}))
        local knob = new("Frame", {Parent = trk, Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 3, 0.5, -9), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7}, {cr(9)})
        local btn = new("TextButton", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 9})
        syncers[key] = syncers[key] or {}
        table.insert(syncers[key], function()
            local on = S[key]
            tween(knob, 0.25, {Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)}, Enum.EasingStyle.Back)
            tween(fill, 0.25, {BackgroundTransparency = on and 0 or 1})
        end)
        btn.MouseButton1Click:Connect(function() setFlag(key, nil) end)
        syncFlag(key)
    end
    local function button(parent, text, fn, h)
        local c = new("Frame", {Parent = parent, Size = UDim2.new(1, 0, 0, h or 40), BackgroundColor3 = T.card, BorderSizePixel = 0, ZIndex = 5}, {cr(12), sk(Color3.new(1, 1, 1), 1, 0.94)})
        local glow = new("Frame", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 5}, {cr(12)})
        regG(new("UIGradient", {Parent = glow}))
        local l = new("TextLabel", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, ZIndex = 6})
        local b = new("TextButton", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 7})
        b.MouseEnter:Connect(function() tween(glow, 0.2, {BackgroundTransparency = 0.55}) end)
        b.MouseLeave:Connect(function() tween(glow, 0.2, {BackgroundTransparency = 0.88}) end)
        b.MouseButton1Click:Connect(function()
            tween(glow, 0.08, {BackgroundTransparency = 0.2}).Completed:Connect(function() tween(glow, 0.3, {BackgroundTransparency = 0.55}) end)
            fn()
        end)
        return c, l
    end
    local function slider(pg, icon, text, min, max, default, fn, id)
        local c = card(pg, 62)
        hover(c)
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -28, 0, 20), Text = (icon and (icon .. "  ") or "") .. text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
        local val = new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 7), Size = UDim2.fromOffset(80, 20), Text = tostring(default), Font = Enum.Font.GothamBlack, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6})
        regC(val, "TextColor3", "b")
        local br = new("Frame", {Parent = c, Position = UDim2.fromOffset(14, 42), Size = UDim2.new(1, -28, 0, 8), BackgroundColor3 = T.card2, BorderSizePixel = 0, ZIndex = 6}, {cr(4)})
        local fill = new("Frame", {Parent = br, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7}, {cr(4)})
        regG(new("UIGradient", {Parent = fill}))
        local knob = new("Frame", {Parent = br, Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 8}, {cr(8), sk(T.gold, 2, 0.1)})
        local function setAlpha(a) fill.Size = UDim2.new(a, 0, 1, 0) knob.Position = UDim2.new(a, 0, 0.5, 0) end
        setAlpha(math.clamp((default - min) / (max - min), 0, 1))
        if id then
            sliderSet[id] = function(v)
                v = math.clamp(v, min, max)
                val.Text = tostring(v)
                setAlpha((v - min) / (max - min))
            end
        end
        local hit = new("TextButton", {Parent = c, Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 9})
        local dragging = false
        local function upd(x)
            local a = math.clamp((x - br.AbsolutePosition.X) / math.max(br.AbsoluteSize.X, 1), 0, 1)
            local v = math.floor(min + (max - min) * a + 0.5)
            val.Text = tostring(v)
            setAlpha(a)
            fn(v)
        end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                pg.ScrollingEnabled = false
                upd(i.Position.X)
                tween(knob, 0.15, {Size = UDim2.fromOffset(21, 21)})
            end
        end)
        track(UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
        end))
        track(UIS.InputEnded:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                pg.ScrollingEnabled = true
                tween(knob, 0.15, {Size = UDim2.fromOffset(16, 16)})
            end
        end))
    end
    local function input(pg, text, placeholder, fn)
        local c = card(pg, 44)
        rowText(c, nil, text, nil, 150)
        local tb = new("TextBox", {Parent = c, Size = UDim2.fromOffset(130, 28), Position = UDim2.new(0, 10, 0.5, -14), BackgroundColor3 = T.bg, Text = "", PlaceholderText = placeholder or "", PlaceholderColor3 = T.dim, Font = Enum.Font.Code, TextSize = 13, ClearTextOnFocus = false, ZIndex = 7}, {cr(8), sk(T.a, 1, 0.6)})
        regC(tb, "TextColor3", "b")
        tb.FocusLost:Connect(function() fn(tb.Text) end)
        return tb
    end
    local function grid(pg, cols, cellH)
        return new("Frame", {Parent = pg, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 5}, {
            new("UIGridLayout", {CellSize = UDim2.new(1 / cols, -8 * (cols - 1) / cols, 0, cellH), CellPadding = UDim2.fromOffset(8, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder}),
        })
    end
    local function tile(parent, icon, text, key)
        local c = new("Frame", {Parent = parent, BackgroundColor3 = T.card, BorderSizePixel = 0, ZIndex = 5}, {cr(12), sk(Color3.new(1, 1, 1), 1, 0.94)})
        local glow = new("Frame", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5}, {cr(12)})
        regG(new("UIGradient", {Parent = glow, Rotation = 45}))
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 26), Text = icon, TextSize = 22, Font = Enum.Font.GothamBold, ZIndex = 6})
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 18), Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text, ZIndex = 6})
        local btn = new("TextButton", {Parent = c, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 8})
        syncers[key] = syncers[key] or {}
        table.insert(syncers[key], function() tween(glow, 0.25, {BackgroundTransparency = S[key] and 0.25 or 1}) end)
        btn.MouseButton1Click:Connect(function() setFlag(key, nil) end)
        syncFlag(key)
    end

    ----------------------------------------------------------------
    -- 🏠 الرئيسية
    ----------------------------------------------------------------
    local pgH = P["الرئيسية"]
    local hero = new("Frame", {Parent = pgH, Size = UDim2.new(1, 0, 0, 104), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 5, ClipsDescendants = true}, {cr(16), sk(T.gold, 1.5, 0.45)})
    local heroG = regG(new("UIGradient", {Parent = hero, Rotation = 20}))
    track(RunService.RenderStepped:Connect(function(dt) heroG.Rotation = (heroG.Rotation + 12 * dt) % 360 end))
    local avatar = new("ImageLabel", {Parent = hero, Size = UDim2.fromOffset(76, 76), Position = UDim2.new(1, -92, 0.5, -38), BackgroundColor3 = T.card, BorderSizePixel = 0, Image = "", ZIndex = 7}, {cr(38), sk(T.gold, 2.5, 0.1)})
    loadThumb(LP.UserId, avatar)
    new("TextLabel", {Parent = hero, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -116, 0, 28), Text = "أهلاً، " .. LP.DisplayName .. " 👋", Font = Enum.Font.GothamBlack, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7})
    new("TextLabel", {Parent = hero, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 43), Size = UDim2.new(1, -116, 0, 18), Text = "@" .. LP.Name .. "  •  عمر الحساب: " .. LP.AccountAge .. " يوم", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.fromRGB(230, 230, 250), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7})
    local gameLbl = new("TextLabel", {Parent = hero, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 68), Size = UDim2.new(1, -116, 0, 20), Text = "🎮 جاري تحميل اسم اللعبة...", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Color3.fromRGB(230, 230, 250), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7})
    task.spawn(function()
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if gameLbl.Parent then gameLbl.Text = "🎮 " .. ((ok and info and info.Name) or "ماب غير معروف") end
    end)

    section(pgH, "إحصائيات مباشرة")
    local statLabels = {}
    local sg = grid(pgH, 4, 62)
    local function stat(key, title, init, order)
        local c = new("Frame", {Parent = sg, BackgroundColor3 = T.card, BorderSizePixel = 0, LayoutOrder = order, ZIndex = 5}, {cr(12), sk(Color3.new(1, 1, 1), 1, 0.94)})
        local v = new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 26), Text = init, Font = Enum.Font.GothamBlack, TextSize = 19, ZIndex = 6})
        regC(v, "TextColor3", "b")
        new("TextLabel", {Parent = c, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 18), Text = title, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.dim, ZIndex = 6})
        statLabels[key] = v
    end
    stat("plr", "اللاعبون", "0", 1) stat("ping", "البنق", "0", 2) stat("fps", "الإطارات", "0", 3) stat("time", "مدة الجلسة", "00:00", 4)

    local gcard = card(pgH, 80)
    new("TextLabel", {Parent = gcard, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 16), Text = "📈 رسم الإطارات", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
    local gb = new("Frame", {Parent = gcard, Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -24, 0, 48), BackgroundTransparency = 1, ZIndex = 6})
    local bars, BN = {}, 40
    for i = 1, BN do
        local b = new("Frame", {Parent = gb, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / BN, 1, 1, 0), Size = UDim2.new(1 / BN, -2, 0.08, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7}, {cr(2)})
        regG(new("UIGradient", {Parent = b, Rotation = 90}))
        bars[i] = b
    end
    local fpsHist = {}

    section(pgH, "تشغيل سريع")
    local tg = grid(pgH, 4, 64)
    tile(tg, "🕊", "طيران", "fly") tile(tg, "👻", "اختراق", "noclip") tile(tg, "🦘", "قفز لانهائي", "infjump") tile(tg, "🛡", "خلود", "god")
    tile(tg, "👁", "كشف", "esp") tile(tg, "💡", "إضاءة", "fullbright") tile(tg, "🏃", "ركض", "sprint") tile(tg, "🎥", "كاميرا حرة", "freecam")
    section(pgH, "أدوات سريعة")
    local qg = grid(pgH, 2, 40)
    button(qg, "📋 نسخ رقم الماب", function() notify("نسخ", copy(tostring(game.PlaceId)) and "تم نسخ رقم الماب" or "المحاكي لا يدعم النسخ", "info") end)
    button(qg, "🆔 نسخ رقم السيرفر", function() notify("نسخ", copy(game.JobId) and "تم نسخ رقم السيرفر" or "المحاكي لا يدعم النسخ", "info") end)
    button(qg, "🔄 إعادة الدخول", function() Feat.rejoin() end)
    button(qg, "🎲 تبديل السيرفر", function() runCommand("serverhop") end)

    ----------------------------------------------------------------
    -- 👤 اللاعب
    ----------------------------------------------------------------
    local pgP = P["اللاعب"]
    section(pgP, "القيم الأساسية")
    slider(pgP, "🏃", "سرعة المشي", 16, 300, 16, function(v) Feat.setSpeed(v) end, "speed")
    slider(pgP, "🦘", "قوة القفز", 50, 300, 50, function(v) Feat.setJump(v) end, "jump")
    button(pgP, "↺ إرجاع السرعة والقفز للافتراضي", function() Feat.resetMove() notify("اللاعب", "تم الإرجاع للافتراضي", "info") end, 38)
    section(pgP, "الطيران والحركة")
    toggle(pgP, "🕊", "الطيران", "E صعود • Q نزول • F اختصار", "fly")
    slider(pgP, nil, "سرعة الطيران", 10, 300, 60, function(v) S.flySpeed = v end)
    toggle(pgP, "👻", "اختراق الجدران", "N اختصار", "noclip")
    toggle(pgP, "🪽", "المشي في الهواء", "منصة تحتك — E/Q لتغيير الارتفاع", "airwalk")
    toggle(pgP, "🖱", "الانتقال بالنقر", "اضغط Ctrl ثم انقر على المكان", "clicktp")
    toggle(pgP, "🦘", "القفز اللانهائي", "اقفز في الهواء بدون حدود", "infjump")
    toggle(pgP, "🏃", "الركض السريع", "اضغط Shift لمضاعفة السرعة", "sprint")
    section(pgP, "قدرات أخرى")
    toggle(pgP, "🛡", "وضع الخلود", "حماية من الضرر (محلي)", "god")
    toggle(pgP, "🌀", "الدوران", "تدور شخصيتك بسرعة", "spin")
    toggle(pgP, "🫥", "إخفاء الشخصية", "تختفي عندك فقط", "invis")
    toggle(pgP, "🧊", "تجميد الشخصية", "تثبيتك في مكانك", "freeze")
    section(pgP, "إجراءات")
    local pg2 = grid(pgP, 2, 40)
    button(pg2, "💚 شفاء كامل", function() runCommand("heal") end)
    button(pg2, "💀 إعادة إحياء", function() runCommand("reset") end)
    button(pg2, "🪑 جلوس", function() runCommand("sit") end)
    button(pg2, "🏁 نقطة الظهور", function() runCommand("spawn") end)

    ----------------------------------------------------------------
    -- 👁 المرئيات
    ----------------------------------------------------------------
    local pgV = P["المرئيات"]
    section(pgV, "كشف وإضاءة")
    toggle(pgV, "👁", "كشف اللاعبين", "تظليل + اسم + مسافة + صحة", "esp")
    toggle(pgV, "💡", "الإضاءة الكاملة", "مكان مضيء دائماً", "fullbright")
    toggle(pgV, "🔍", "الرؤية الشعاعية", "تشوف من خلال الجدران", "xray")
    toggle(pgV, "🔭", "فك حد الزوم", "ابعد الكاميرا قد ما تريد", "unlockzoom")
    section(pgV, "الكاميرا")
    slider(pgV, "🎞", "مجال الرؤية (FOV)", 30, 120, math.clamp(math.floor(origFOV), 30, 120), function(v) cam().FieldOfView = v end)
    toggle(pgV, "🎥", "الكاميرا الحرة", "Y اختصار • WASD/عصا الحركة + E/Q • زر الماوس الأيمن للتدوير", "freecam")
    slider(pgV, nil, "سرعة الكاميرا الحرة", 5, 200, 40, function(v) S.camSpeed = v end)
    local ph = grid(pgV, 2, 40)
    button(ph, "📸 وضع التصوير", function() if photoFn then photoFn(true) end end)
    button(ph, "🎯 تبديل شكل الكروس هير", function()
        Settings.crossStyle = (Settings.crossStyle or 1) % 3 + 1
        saveSettings()
        if not S.crosshair then setFlag("crosshair", true) else buildCross() end
    end)
    toggle(pgV, "➕", "الكروس هير", "علامة تصويب في منتصف الشاشة", "crosshair")
    slider(pgV, nil, "حجم الكروس هير", 6, 30, Settings.crossSize or 12, function(v) Settings.crossSize = v saveSettings() if S.crosshair then buildCross() end end)
    section(pgV, "الألوان والمؤثرات")
    toggle(pgV, "🎨", "تدريج الألوان", "تحكم بالسطوع والتباين والتشبع", "colorgrade")
    slider(pgV, nil, "السطوع", -50, 50, 0, function(v) grade.bright = v updateGrade() end)
    slider(pgV, nil, "التباين", -50, 100, 0, function(v) grade.contrast = v updateGrade() end)
    slider(pgV, nil, "التشبع", -100, 100, 0, function(v) grade.sat = v updateGrade() end)
    toggle(pgV, "🧼", "إزالة المؤثرات", "يطفي البلوم والضبابية وأشعة الشمس", "cleanfx")

    ----------------------------------------------------------------
    -- 🌍 العالم
    ----------------------------------------------------------------
    local pgW = P["العالم"]
    section(pgW, "الوقت والجو")
    slider(pgW, "🕒", "وقت اليوم", 0, 24, math.clamp(math.floor(Lighting.ClockTime), 0, 24), function(v) Lighting.ClockTime = v S.lockTime = v end)
    toggle(pgW, "🔒", "تثبيت الوقت", "يمنع تغيّر الوقت", "timelock")
    toggle(pgW, "🌫", "إزالة الضباب", nil, "nofog")
    toggle(pgW, "🌑", "إيقاف الظلال", "يرفع الإطارات", "noshadows")
    section(pgW, "الفيزياء")
    slider(pgW, "🪐", "الجاذبية", 0, 400, math.clamp(math.floor(origGravity), 0, 400), function(v) Workspace.Gravity = v end)
    section(pgW, "الأداء")
    button(pgW, "⚡ تحسين الأداء (تقليل اللاق)", function() Feat.fpsBoost() end)
    slider(pgW, "🎚", "سقف الإطارات", 30, 360, 60, function(v) if not Feat.setFpsCap(v) then notify("سقف الإطارات", "المحاكي لا يدعم هذه الميزة", "bad") end end)
    button(pgW, "♾ فك سقف الإطارات", function() notify("سقف الإطارات", Feat.setFpsCap(0) and "تم فك السقف" or "المحاكي لا يدعم هذه الميزة", "info") end, 38)

    ----------------------------------------------------------------
    -- 🌐 اللاعبين
    ----------------------------------------------------------------
    local pgL = P["اللاعبين"]
    local selected
    section(pgL, "اللاعب المحدد")
    local sc = card(pgL, 90)
    local sAv = new("ImageLabel", {Parent = sc, Size = UDim2.fromOffset(64, 64), Position = UDim2.new(1, -76, 0.5, -32), BackgroundColor3 = T.card2, BorderSizePixel = 0, Image = "", ZIndex = 6}, {cr(32), sk(T.a, 2, 0.3)})
    local sName = new("TextLabel", {Parent = sc, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -100, 0, 22), Text = "لم يتم اختيار أحد", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6})
    local sSub = new("TextLabel", {Parent = sc, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 34), Size = UDim2.new(1, -100, 0, 18), Text = "اضغط على لاعب من القائمة بالأسفل", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6})
    local sLive = new("TextLabel", {Parent = sc, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 56), Size = UDim2.new(1, -100, 0, 18), Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.good, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
    local lg2 = grid(pgL, 2, 40)
    local function needSel(fn) return function() if selected and selected.Parent then fn(selected) else notify("اللاعبين", "اختر لاعباً أولاً", "warn") end end end
    button(lg2, "🚪 انتقال إليه", needSel(function(p) runCommand("goto " .. p.Name) end))
    button(lg2, "📷 مراقبته", needSel(function(p) runCommand("view " .. p.Name) end))
    button(lg2, "🛑 إيقاف المراقبة", function() runCommand("unview") end)
    button(lg2, "🏃 مرافقته", needSel(function(p) runCommand("follow " .. p.Name) end))
    button(lg2, "✋ إيقاف المرافقة", function() runCommand("unfollow") end)
    button(lg2, "📋 نسخ اسمه", needSel(function(p) notify("نسخ", copy(p.Name) and "تم نسخ الاسم" or "غير مدعوم", "info") end))
    button(lg2, "🆔 نسخ معرّفه", needSel(function(p) notify("نسخ", copy(tostring(p.UserId)) and "تم نسخ المعرّف" or "غير مدعوم", "info") end))
    button(lg2, "🔗 نسخ رابط حسابه", needSel(function(p) notify("نسخ", copy("https://www.roblox.com/users/" .. p.UserId .. "/profile") and "تم نسخ الرابط" or "غير مدعوم", "info") end))
    toggle(pgL, "🔔", "إشعار الدخول والخروج", "ينبهك عند دخول أو خروج لاعب", "joinnotif")
    section(pgL, "اللاعبون في السيرفر")
    local searchBox = input(pgL, "بحث", "اسم اللاعب...", function() end)
    local listFrame = new("Frame", {Parent = pgL, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 5}, {new("UIListLayout", {Padding = UDim.new(0, 6)})})
    local function refreshList()
        for _, c in ipairs(listFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local q = searchBox.Text:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if q == "" or p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true) then
                local on = selected == p
                local b = new("TextButton", {Parent = listFrame, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = on and T.card2 or T.card, Text = "", AutoButtonColor = false, ZIndex = 6}, {cr(10), sk(on and T.a or Color3.new(1, 1, 1), 1, on and 0.3 or 0.94)})
                new("TextLabel", {Parent = b, BackgroundTransparency = 1, Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(14, 0), Text = p.DisplayName .. "  (@" .. p.Name .. ")" .. (p == LP and "  • أنت" or ""), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = on and T.text or T.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7})
                b.MouseButton1Click:Connect(function()
                    selected = p
                    sName.Text = p.DisplayName
                    sName.TextColor3 = T.text
                    sSub.Text = "@" .. p.Name .. "  •  عمر الحساب " .. p.AccountAge .. " يوم"
                    loadThumb(p.UserId, sAv)
                    refreshList()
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
    local pgT = P["الأدوات"]
    section(pgT, "معلومات السيرفر")
    local sinfo = card(pgT, 110)
    local infoLbls = {}
    local infoRows = {{"players", "👥 اللاعبون"}, {"uptime", "⏱ عمر السيرفر"}, {"ver", "🧩 نسخة الماب"}, {"job", "🆔 رقم السيرفر"}}
    for i, r in ipairs(infoRows) do
        new("TextLabel", {Parent = sinfo, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 6 + (i - 1) * 25), Size = UDim2.new(0.5, 0, 0, 22), Text = "", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.b, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6})
        infoLbls[r[1]] = sinfo:GetChildren()[#sinfo:GetChildren()]
        new("TextLabel", {Parent = sinfo, BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0, 6 + (i - 1) * 25), Size = UDim2.new(0.5, -14, 0, 22), Text = r[2], Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
    end

    section(pgT, "ساعة التوقيت")
    local swCard = card(pgT, 96)
    local swLbl = new("TextLabel", {Parent = swCard, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 40), Text = "00:00.0", Font = Enum.Font.GothamBlack, TextSize = 30, ZIndex = 6})
    regC(swLbl, "TextColor3", "b")
    local sw = {running = false, acc = 0, start = 0}
    local swb = new("Frame", {Parent = swCard, Position = UDim2.fromOffset(10, 50), Size = UDim2.new(1, -20, 0, 36), BackgroundTransparency = 1, ZIndex = 6}, {
        new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8)}),
    })
    local function smallBtn(parent, text, col, fn)
        local b = new("TextButton", {Parent = parent, Size = UDim2.new(1 / 3, -6, 1, 0), BackgroundColor3 = col, BackgroundTransparency = 0.2, Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 7}, {cr(10)})
        b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0}) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundTransparency = 0.2}) end)
        b.MouseButton1Click:Connect(fn)
        return b
    end
    smallBtn(swb, "▶ ابدأ", T.good, function() if not sw.running then sw.running = true sw.start = os.clock() end end)
    smallBtn(swb, "⏸ إيقاف", T.warn, function() if sw.running then sw.acc += os.clock() - sw.start sw.running = false end end)
    smallBtn(swb, "↺ تصفير", T.bad, function() sw.running = false sw.acc = 0 swLbl.Text = "00:00.0" end)

    section(pgT, "المواقع المحفوظة")
    local wpName = "موقعي"
    input(pgT, "اسم الموقع", "موقعي", function(v) wpName = (v ~= "" and v or "موقعي") end)
    button(pgT, "💾 حفظ موقعي الحالي", function()
        if Feat.wpAdd(wpName) then notify("حفظ الموقع", wpName, "good") end
    end, 38)
    local wpFrame = new("Frame", {Parent = pgT, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 5}, {new("UIListLayout", {Padding = UDim.new(0, 6)})})
    wpRefreshFn = function()
        for _, c in ipairs(wpFrame:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = wpList()
        if #list == 0 then
            local e = card(wpFrame, 34)
            new("TextLabel", {Parent = e, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "لا توجد مواقع محفوظة في هذا الماب", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.dim, ZIndex = 6})
            return
        end
        for _, w in ipairs(list) do
            local r = card(wpFrame, 40)
            new("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.fromOffset(84, 0), Size = UDim2.new(1, -98, 1, 0), Text = "📍 " .. w.n, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6})
            local function mini(txt, x, col, fn)
                local b = new("TextButton", {Parent = r, Size = UDim2.fromOffset(32, 28), Position = UDim2.new(0, x, 0.5, -14), BackgroundColor3 = col, BackgroundTransparency = 0.25, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 7}, {cr(8)})
                b.MouseButton1Click:Connect(fn)
            end
            mini("🗑", 8, T.bad, function() Feat.wpDel(w.n) end)
            mini("🚀", 44, T.good, function() if Feat.wpGo(w.n) then notify("الموقع", "تم الانتقال إلى " .. w.n, "good") end end)
        end
    end
    wpRefreshFn()

    section(pgT, "ملاحظات")
    local nc = card(pgT, 120)
    local notes = new("TextBox", {Parent = nc, Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 1, -16), BackgroundTransparency = 1, Text = Settings.notes or "", PlaceholderText = "اكتب ملاحظاتك هنا… تُحفظ تلقائياً", PlaceholderColor3 = T.dim, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, MultiLine = true, TextWrapped = true, ClearTextOnFocus = false, ZIndex = 6})
    notes.FocusLost:Connect(function() Settings.notes = notes.Text saveSettings() end)

    section(pgT, "أدوات مفيدة")
    toggle(pgT, "💤", "منع الطرد (AFK)", "يمنع الخروج بسبب الخمول", "antiafk")
    toggle(pgT, "✂️", "الحذف بالنقر", "اضغط Alt ثم انقر على أي جزء (محلي)", "deleteclick")
    local tg2 = grid(pgT, 2, 40)
    button(tg2, "↩️ استرجاع المحذوف", function() runCommand("undelete") end)
    button(tg2, "📌 نسخ إحداثياتي", function() runCommand("coords") end)

    ----------------------------------------------------------------
    -- ⌨ الأوامر
    ----------------------------------------------------------------
    local pgC = P["الأوامر"]
    local cSearch = input(pgC, "بحث", "ابحث عن أمر...", function() end)
    local cList = new("Frame", {Parent = pgC, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 5}, {new("UIListLayout", {Padding = UDim.new(0, 6)})})
    local cRows = {}
    for _, c in ipairs(cmdList) do
        local r = card(cList, 38)
        hover(r)
        local u = new("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.42, 0, 1, 0), Text = c.usage, Font = Enum.Font.Code, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6})
        regC(u, "TextColor3", "b")
        new("TextLabel", {Parent = r, BackgroundTransparency = 1, Position = UDim2.fromScale(0.42, 0), Size = UDim2.new(0.58, -12, 1, 0), Text = c.desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6})
        local b = new("TextButton", {Parent = r, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 8})
        b.MouseButton1Click:Connect(function() cmdBox.Text = c.name .. " " cmdBox:CaptureFocus() end)
        cRows[r] = c
    end
    track(cSearch:GetPropertyChangedSignal("Text"):Connect(function()
        local q = cSearch.Text:lower()
        for r, c in pairs(cRows) do
            local hit = q == "" or c.name:find(q, 1, true) or c.desc:find(q, 1, true)
            if not hit then
                for k, v in pairs(Commands) do if v == c and k:find(q, 1, true) then hit = true break end end
            end
            r.Visible = hit and true or false
        end
    end))

    ----------------------------------------------------------------
    -- ⚙ الإعدادات
    ----------------------------------------------------------------
    local pgS = P["الإعدادات"]
    section(pgS, "الثيم والألوان")
    local th = card(pgS, 76)
    new("TextLabel", {Parent = th, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 20), Text = "اختر لون اللوحة", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.text, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6})
    local swH = new("Frame", {Parent = th, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 34), Size = UDim2.new(1, -20, 0, 34), ZIndex = 6}, {
        new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8)}),
    })
    local swatches = {}
    local function markTheme(sel)
        for i, s in ipairs(swatches) do tween(s, 0.2, {Transparency = i == sel and 0 or 1}) end
    end
    for i, t in ipairs(THEMES) do
        local b = new("TextButton", {Parent = swH, Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 7}, {cr(16), new("UIGradient", {Rotation = 45, Color = ColorSequence.new(t.a, t.b)})})
        swatches[i] = new("UIStroke", {Parent = b, Color = Color3.new(1, 1, 1), Thickness = 2.5, Transparency = i == (Settings.theme or 1) and 0 or 1})
        b.MouseButton1Click:Connect(function() applyTheme(i) markTheme(i) notify("الثيم", "تم اختيار اللون " .. t.name, "good") end)
    end
    section(pgS, "الواجهة")
    slider(pgS, "📐", "حجم اللوحة %", 50, 120, math.floor(baseScale * 100), function(v) uiScale.Scale = v / 100 Settings.scale = v saveSettings() end)
    toggle(pgS, "🔔", "الإشعارات", "إظهار الإشعارات المنبثقة", "notifs")
    toggle(pgS, "💬", "أوامر الشات", "تنفيذ ;أمر من الشات (رسالتك تظهر للجميع)", "chatcmds")
    section(pgS, "الاختصارات (اضغط الزر ثم الحرف الجديد)")
    local bindLabels, rebinding = {}, nil
    local BIND_ROWS = {{"menu", "إظهار / إخفاء اللوحة"}, {"fly", "الطيران"}, {"noclip", "اختراق الجدران"}, {"freecam", "الكاميرا الحرة"}, {"photo", "وضع التصوير"}}
    for _, r in ipairs(BIND_ROWS) do
        local c = card(pgS, 42)
        rowText(c, nil, r[2], nil, 120)
        local b = new("TextButton", {Parent = c, Size = UDim2.fromOffset(100, 28), Position = UDim2.new(0, 10, 0.5, -14), BackgroundColor3 = T.card2, Text = Binds[r[1]].Name, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text, AutoButtonColor = false, ZIndex = 7}, {cr(8), sk(T.a, 1, 0.5)})
        bindLabels[r[1]] = b
        b.MouseButton1Click:Connect(function()
            rebinding = r[1]
            b.Text = "اضغط زراً..."
        end)
    end
    section(pgS, "إدارة السكربت")
    button(pgS, "🗑 إغلاق وإزالة السكربت", function() if env.LegendAdminUnload then env.LegendAdminUnload() end end)

    ----------------------------------------------------------------
    -- فتح / إغلاق / تصغير / وضع التصوير
    ----------------------------------------------------------------
    local open, minimized, photoOn = true, false, false
    local function setOpen(v)
        open = v
        if v then
            mainRoot.Visible = true
            tween(uiScale, 0.5, {Scale = uiScale.Scale}, Enum.EasingStyle.Back)
            tween(main, 0.35, {GroupTransparency = 0})
            for i, g in ipairs(glows) do tween(g, 0.5, {BackgroundTransparency = 0.92 + i * 0.015}) end
        else
            tween(main, 0.25, {GroupTransparency = 1})
            for _, g in ipairs(glows) do tween(g, 0.25, {BackgroundTransparency = 1}) end
            task.delay(0.27, function() if not open and mainRoot.Parent then mainRoot.Visible = false end end)
        end
    end
    setOpenFn = setOpen
    closeB.MouseButton1Click:Connect(function() setOpen(false) end)
    miniB.MouseButton1Click:Connect(function()
        minimized = not minimized
        tween(mainRoot, 0.4, {Size = UDim2.fromOffset(W, minimized and 58 or H)}, Enum.EasingStyle.Quint)
    end)

    floatBtn = new("TextButton", {Parent = Gui, Size = UDim2.fromOffset(50, 50), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 38, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), Text = "👑", TextSize = 24, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 20}, {cr(25), sk(Color3.new(1, 1, 1), 2, 0.4)})
    local fg = regG(new("UIGradient", {Parent = floatBtn, Rotation = 45}))
    floatBtn.MouseButton1Click:Connect(function() if not photoOn then setOpen(not open) end end)
    loop(floatBtn, 1.3, {Size = UDim2.fromOffset(56, 56)})
    track(RunService.RenderStepped:Connect(function(dt)
        fg.Rotation = (fg.Rotation + 90 * dt) % 360
        lg.Rotation = (lg.Rotation + 30 * dt) % 360
    end))

    local restoreBtn = new("TextButton", {Parent = Gui, Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10), BackgroundColor3 = T.panel, BackgroundTransparency = 0.6, Text = "👁", TextSize = 16, Font = Enum.Font.GothamBold, TextTransparency = 0.4, Visible = false, AutoButtonColor = false, ZIndex = 30}, {cr(17)})
    photoFn = function(on)
        photoOn = on
        restoreBtn.Visible = on
        floatBtn.Visible = not on
        notifHolder.Visible = not on
        if on then setOpen(false) else setOpen(true) end
    end
    restoreBtn.MouseButton1Click:Connect(function() photoFn(false) end)

    -- أزرار الصعود والنزول للجوال
    if UIS.TouchEnabled then
        local vb = new("Frame", {Parent = Gui, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -110), Size = UDim2.fromOffset(56, 120), BackgroundTransparency = 1, Visible = false, ZIndex = 25}, {
            new("UIListLayout", {Padding = UDim.new(0, 8)}),
        })
        local function vbtn(txt, val)
            local b = new("TextButton", {Parent = vb, Size = UDim2.fromOffset(56, 56), BackgroundColor3 = T.card, BackgroundTransparency = 0.15, Text = txt, Font = Enum.Font.GothamBlack, TextSize = 24, TextColor3 = T.text, AutoButtonColor = false, ZIndex = 26}, {cr(28), sk(T.a, 2, 0.2)})
            b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then vertical = val end end)
            b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then vertical = 0 end end)
        end
        vbtn("▲", 1) vbtn("▼", -1)
        track(RunService.Heartbeat:Connect(function() vb.Visible = (S.fly or S.airwalk or S.freecam) and not photoOn end))
    end

    -- الاختصارات
    track(UIS.InputBegan:Connect(function(i, gp)
        if rebinding and i.UserInputType == Enum.UserInputType.Keyboard then
            if i.KeyCode ~= Enum.KeyCode.Backspace then
                Binds[rebinding] = i.KeyCode
                Settings.binds[rebinding] = i.KeyCode.Name
                saveSettings()
            end
            bindLabels[rebinding].Text = Binds[rebinding].Name
            rebinding = nil
            return
        end
        if gp then return end
        local k = i.KeyCode
        if k == Binds.menu then
            if photoOn then photoFn(false) else setOpen(not open) end
        elseif k == Binds.fly then setFlag("fly", nil)
        elseif k == Binds.noclip then setFlag("noclip", nil)
        elseif k == Binds.freecam then setFlag("freecam", nil)
        elseif k == Binds.photo then photoFn(not photoOn)
        elseif k == Enum.KeyCode.Semicolon then
            task.spawn(function()
                RunService.RenderStepped:Wait()
                if not open and not photoOn then setOpen(true) end
                cmdBox:CaptureFocus()
                cmdBox.Text = ""
            end)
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
            local plrs = #Players:GetPlayers()
            fpsChip.Text = "⚡ " .. fps .. " FPS"
            fpsChip.TextColor3 = fps >= 50 and T.good or (fps >= 30 and T.warn or T.bad)
            pingChip.Text = "📶 " .. ping .. " ms"
            pingChip.TextColor3 = ping <= 80 and T.good or (ping <= 160 and T.warn or T.bad)
            plrChip.Text = "👥 " .. plrs
            clockChip.Text = "🕒 " .. os.date("%H:%M")
            statLabels.plr.Text = tostring(plrs)
            statLabels.ping.Text = ping .. "ms"
            statLabels.fps.Text = tostring(fps)
            statLabels.time.Text = string.format("%02d:%02d", math.floor(up / 60), up % 60)

            fpsHist[#fpsHist + 1] = fps
            if #fpsHist > BN then table.remove(fpsHist, 1) end
            for i = 1, BN do
                local v = fpsHist[i - BN + #fpsHist]
                if v then tween(bars[i], 0.4, {Size = UDim2.new(1 / BN, -2, math.clamp(v / 120, 0.06, 1), 0)}) end
            end

            local maxP = Players.MaxPlayers
            infoLbls.players.Text = plrs .. " / " .. maxP
            local sUp = math.floor(Workspace.DistributedGameTime)
            infoLbls.uptime.Text = string.format("%02d:%02d:%02d", math.floor(sUp / 3600), math.floor(sUp % 3600 / 60), sUp % 60)
            infoLbls.ver.Text = tostring(game.PlaceVersion)
            infoLbls.job.Text = game.JobId ~= "" and game.JobId:sub(1, 8) .. "…" or "—"

            if sw.running then
                local t = sw.acc + (os.clock() - sw.start)
                swLbl.Text = string.format("%02d:%04.1f", math.floor(t / 60), t % 60)
            end

            if selected and selected.Parent then
                local ch = selected.Character
                local r, h = ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
                local mr = getRoot()
                if r and mr then
                    sLive.Text = string.format("📏 %dم  •  ❤ %d  •  الفريق: %s", (r.Position - mr.Position).Magnitude, h and h.Health or 0, selected.Team and selected.Team.Name or "—")
                else
                    sLive.Text = "الشخصية غير محمّلة"
                end
            elseif selected then
                selected = nil
                sName.Text = "غادر اللاعب"
                sLive.Text = ""
            end
            task.wait(0.5)
        end
    end)

    -- الإظهار الأولي
    selectTab("الرئيسية")
    markTheme(Settings.theme or 1)
    mainRoot.Visible = true
    tween(uiScale, 0.7, {Scale = baseScale}, Enum.EasingStyle.Back)
    tween(main, 0.5, {GroupTransparency = 0})
    for i, g in ipairs(glows) do tween(g, 0.7, {BackgroundTransparency = 0.92 + i * 0.015}) end
    buildCross()
end

------------------------------------------------------------
-- الإزالة
------------------------------------------------------------
env.LegendAdminUnload = function()
    alive = false
    for key in pairs(FlagNames) do
        if S[key] and key ~= "antiafk" and key ~= "notifs" and key ~= "joinnotif" and key ~= "chatcmds" then
            pcall(setFlag, key, false, true)
        end
    end
    S.follow = nil
    pcall(function()
        local h = getHum()
        if h then h.WalkSpeed = orig.walk h.JumpPower = orig.jump end
        Workspace.Gravity = origGravity
        cam().FieldOfView = origFOV
        Feat.unview()
        UIS.MouseBehavior = Enum.MouseBehavior.Default
        for p in pairs(charParts) do if p.Parent then p.LocalTransparencyModifier = 0 end end
        if cc then cc:Destroy() end
        if airPlat then airPlat:Destroy() end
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
    task.wait(0.8)
    notify("أهلاً بك أيها الأسطورة 👑", "تم تحميل السكربت بنجاح — " .. #cmdList .. " أمر جاهز", "good")
end)
