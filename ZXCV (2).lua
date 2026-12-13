--[[
    ╔════════════════════════════════════════════════════╗
    ║                 Z   X   C   V   v6.0               ║
    ║        النسخة الخرافية — حماية على جهازك فقط       ║
    ╚════════════════════════════════════════════════════╝
    • RightShift أو زر Z العائم لفتح / إخفاء القائمة
    • زر P = وضع الطوارئ (يفعّل الحمايات ويرجعك لمكان آمن)
    • TikTok: w.w.aah   |   Roblox: SJJ_ATRpzx
    • يعمل على جهازك فقط: لا يرسل Remotes ولا يعمل Hooks ولا تزوير.
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LP               = Players.LocalPlayer

local TIKTOK_USER = "w.w.aah"
local ROBLOX_USER = "SJJ_ATRpzx"

---------------------------------------------------------------------
-- Single instance guard
---------------------------------------------------------------------
local env = (getgenv and getgenv()) or _G
if env.__ZXCVUnload then pcall(env.__ZXCVUnload) end

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local FONTMAP = {
    [Enum.Font.Gotham]       = Enum.Font.SourceSansSemibold,
    [Enum.Font.GothamMedium] = Enum.Font.SourceSansSemibold,
    [Enum.Font.GothamBold]   = Enum.Font.SourceSansBold,
    [Enum.Font.GothamBlack]  = Enum.Font.SourceSansBold,
    [Enum.Font.Code]         = Enum.Font.SourceSansSemibold,
}

local function new(class, props, parent)
    local o = Instance.new(class)
    props = props or {}
    if class == "TextLabel" or class == "TextButton" then
        if props.Font then props.Font = FONTMAP[props.Font] or props.Font end
        if props.TextSize then props.TextSize = math.floor(props.TextSize * 1.18 + 0.5) end
    end
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function loop(o, t, props, style)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    tw:Play()
    return tw
end

local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function round(o) return new("UICorner", { CornerRadius = UDim.new(1, 0) }, o) end
local function stroke(o, col, th, tr)
    return new("UIStroke", { Color = col, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function lbl(parent, t)
    local d = {
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = "",
    }
    for k, v in pairs(t) do d[k] = v end
    return new("TextLabel", d, parent)
end
local function RGB(r, g, b) return Color3.fromRGB(r, g, b) end
local function KP(t, c) return ColorSequenceKeypoint.new(t, c) end
local function NK(t, v) return NumberSequenceKeypoint.new(t, v) end

local C = {
    bg     = RGB(66, 54, 170),
    panel  = RGB(104, 92, 218),
    panel2 = RGB(150, 138, 244),
    accent = RGB(196, 148, 255),
    accent2= RGB(64, 242, 255),
    gold   = RGB(255, 222, 112),
    good   = RGB(84, 255, 178),
    bad    = RGB(255, 98, 128),
    warn   = RGB(255, 208, 88),
    text   = RGB(255, 255, 255),
    dim    = RGB(228, 224, 255),
    off    = RGB(116, 110, 182),
}

local conns = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    conns[#conns + 1] = c
    return c
end

---------------------------------------------------------------------
-- State
---------------------------------------------------------------------
local S = {
    Master = true, AntiFling = true, AntiFlinger = true, AntiCollide = true, AntiBang = true, AntiAttach = true,
    AntiBodyMover = true, AntiTrip = true, AntiSit = true, AntiVoid = true, AntiAnchor = true,
    AntiFreeze = false, AntiTeleport = false, AntiCamera = false, AntiBangAnim = true, VoidPrison = true,
}
local T = { FlingVel = 120, SpinVel = 50, BangTime = 1, BangDist = 5, Escape = 14, TpDist = 80, FlingerVel = 160 }
local stats = { blocked = 0, start = os.clock(), last = -100 }
local counts = {}
local recent = {}
local UI = { modLabels = {}, renderers = {}, sliders = {} }

local KIND_AR = {
    ["Anti-Fling"] = "مضاد القذف", ["Anti-Flinger"] = "مضاد القاذفين", ["Anti-Bang"] = "مضاد المضايقة",
    ["Anti-Attach"] = "مضاد الالتصاق", ["Anti-BodyMover"] = "مضاد المحركات", ["Anti-Sit"] = "مضاد الجلوس",
    ["Anti-Void"] = "مضاد الهاوية", ["Anti-Anchor"] = "مضاد التجميد", ["Anti-Freeze"] = "مضاد الشلل",
    ["Anti-Teleport"] = "مضاد النقل", ["Anti-Camera"] = "مضاد خطف الكاميرا", ["Anti-Anim"] = "حارس الأنيميشن",
}

---------------------------------------------------------------------
-- GUI root
---------------------------------------------------------------------
local gui = new("ScreenGui", {
    Name = "ZXCV", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true, DisplayOrder = 999,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okParent or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local rotors = {}
local function spin(o, speed) rotors[#rotors + 1] = { o = o, s = speed } end
bind(RunService.RenderStepped, function(dt)
    for i = #rotors, 1, -1 do
        local r = rotors[i]
        if r.o.Parent then r.o.Rotation = (r.o.Rotation + r.s * dt) % 360
        else table.remove(rotors, i) end
    end
end)

local function glowStroke(parent, thickness, speed)
    local s = new("UIStroke", { Thickness = thickness or 2, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
    local g = new("UIGradient", {
        Color = ColorSequence.new({ KP(0, C.accent), KP(0.33, C.accent2), KP(0.66, C.gold), KP(1, C.accent) }),
    }, s)
    spin(g, speed or 120)
    return s
end

-- fake radial glow = concentric translucent circles
local function orb(parent, col, size, pos, layers, tr, z)
    local h = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1, ZIndex = z or 1,
    }, parent)
    local list = {}
    for i = 1, layers do
        local s = 1 - (i - 1) / layers * 0.85
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(s, s),
            BackgroundColor3 = col, BackgroundTransparency = tr, BorderSizePixel = 0, ZIndex = z or 1,
        }, h)
        round(f)
        list[i] = f
    end
    return h, list
end

local function makeDraggable(handle, target)
    local dragging, dStart, tStart
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dStart, tStart = true, i.Position, target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            target.Position = UDim2.new(tStart.X.Scale, tStart.X.Offset + d.X, tStart.Y.Scale, tStart.Y.Offset + d.Y)
        end
    end)
end

---------------------------------------------------------------------
-- Roblox account avatar (retried until it loads)
---------------------------------------------------------------------
local avatarImages, avatarUrl = {}, nil
local function bindAvatar(img)
    avatarImages[#avatarImages + 1] = img
    local ph = lbl(img, {
        Name = "ph", Size = UDim2.fromScale(1, 1), Text = "S", Font = Enum.Font.GothamBlack, TextSize = 26,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = (img.ZIndex or 1) + 1,
    })
    if avatarUrl then img.Image = avatarUrl; ph:Destroy() end
end
task.spawn(function()
    for _ = 1, 8 do
        local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(ROBLOX_USER) end)
        if ok and id then
            local ok2, url = pcall(function()
                return (Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
            end)
            if not (ok2 and url) then url = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end
            avatarUrl = url
            for _, img in ipairs(avatarImages) do
                if img.Parent then
                    img.Image = url
                    local ph = img:FindFirstChild("ph")
                    if ph then ph:Destroy() end
                end
            end
            return
        end
        task.wait(2)
    end
end)

---------------------------------------------------------------------
-- Toasts
---------------------------------------------------------------------
local toastHolder = new("Frame", {
    BackgroundTransparency = 1, Size = UDim2.new(0, 280, 1, -20), Position = UDim2.new(1, -290, 0, 10), ZIndex = 50,
}, gui)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)

-- shockwave ring / spark burst helpers (coordinates are in gui space)
local function shockwave(parent, cx, cy, col, maxSize, th, z)
    local w = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(20, 20),
        BackgroundTransparency = 1, ZIndex = z or 9,
    }, parent)
    round(w)
    local st = stroke(w, col, th or 3, 0)
    tween(w, 0.9, { Size = UDim2.fromOffset(maxSize, maxSize) }, Enum.EasingStyle.Quad)
    tween(st, 0.9, { Transparency = 1 })
    task.delay(1, function() w:Destroy() end)
end

local function sparkBurst(parent, cx, cy, count, dist, z)
    local cols = { C.gold, Color3.new(1, 1, 1), C.accent2, C.accent }
    for k = 1, count do
        local a = (k / count) * 6.283 + math.random() * 0.3
        local d = dist * (0.5 + math.random() * 0.5)
        local sz = math.random(5, 10)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(sz, sz),
            Rotation = 45, BackgroundColor3 = cols[(k % #cols) + 1], BorderSizePixel = 0, ZIndex = z or 9,
        }, parent)
        tween(f, 0.8, { Position = UDim2.fromOffset(cx + math.cos(a) * d, cy + math.sin(a) * d), BackgroundTransparency = 1, Rotation = 225, Size = UDim2.fromOffset(2, 2) }, Enum.EasingStyle.Quad)
        task.delay(0.9, function() f:Destroy() end)
    end
end

-- red/green flash around the screen edges
local vignette = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, gui)
local vStroke = new("UIStroke", { Color = C.bad, Thickness = 16, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, vignette)
local function edgeFlash(col)
    vStroke.Color = col
    vStroke.Transparency = 0.35
    tween(vStroke, 0.8, { Transparency = 1 })
end

local function notify(title, text, col)
    if not gui.Parent then return end
    col = col or C.accent2
    local t = new("CanvasGroup", {
        Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = C.panel, GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 51,
    }, toastHolder)
    corner(t, 10)
    stroke(t, col, 1.5, 0.05)
    local sc = new("UIScale", { Scale = 0.7 }, t)
    new("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 52 }, t)
    lbl(t, { Position = UDim2.fromOffset(14, 5), Size = UDim2.new(1, -20, 0, 20), Text = title, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = col, ZIndex = 52 })
    lbl(t, { Position = UDim2.fromOffset(14, 27), Size = UDim2.new(1, -20, 0, 30), Text = text, TextSize = 11, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 52 })
    local bar = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 53 }, t)
    local sh = new("Frame", { Size = UDim2.new(0, 44, 1, 0), Position = UDim2.new(0, -60, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 54 }, t)
    new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0), NK(1, 1) }) }, sh)
    tween(t, 0.35, { GroupTransparency = 0 })
    tween(sc, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
    tween(sh, 0.9, { Position = UDim2.new(1, 20, 0, 0) }, Enum.EasingStyle.Sine)
    tween(bar, 3.5, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
    task.delay(3.5, function()
        if t.Parent then
            tween(sc, 0.4, { Scale = 0.85 })
            local tw = tween(t, 0.4, { GroupTransparency = 1 })
            tw.Completed:Wait()
            t:Destroy()
        end
    end)
end

---------------------------------------------------------------------
-- DETECTION / LOGGING
---------------------------------------------------------------------
local lastDet = {}
local function addLog(kind, msg, col)
    local page = UI.logs
    if not page then return end
    local row = new("Frame", {
        Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel,
        BackgroundTransparency = 0.15, LayoutOrder = -math.floor(os.clock() * 100), BorderSizePixel = 0,
    }, page)
    corner(row, 8)
    new("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = col or C.bad, BorderSizePixel = 0 }, row)
    local t = lbl(row, {
        Size = UDim2.new(1, -16, 0, 0), Position = UDim2.fromOffset(12, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Text = string.format("[%s]  %s — %s", os.date("%H:%M:%S"), KIND_AR[kind] or kind, msg), Font = Enum.Font.Code, TextSize = 11,
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
    })
    new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, t)
end

local function detect(kind, msg)
    stats.blocked += 1
    stats.last = os.clock()
    counts[kind] = (counts[kind] or 0) + 1
    if UI.modLabels[kind] then UI.modLabels[kind].Text = "×" .. counts[kind] end
    local now = os.clock()
    recent[#recent + 1] = now
    if now - (lastDet[kind] or 0) < 1.5 then return end
    lastDet[kind] = now
    addLog(kind, msg)
    notify(KIND_AR[kind] or kind, msg, C.bad)
    edgeFlash(C.bad)
end

---------------------------------------------------------------------
-- SAVED SETTINGS (only if the executor supports files)
---------------------------------------------------------------------
local HttpService = game:GetService("HttpService")
local CFG_FILE = "ZXCV_Config.json"
local canFS = (typeof(writefile) == "function") and (typeof(readfile) == "function") and (typeof(isfile) == "function")

if canFS then
    pcall(function()
        if isfile(CFG_FILE) then
            local data = HttpService:JSONDecode(readfile(CFG_FILE))
            if type(data) == "table" then
                for k, v in pairs(data.S or {}) do if type(S[k]) == "boolean" and type(v) == "boolean" then S[k] = v end end
                for k, v in pairs(data.T or {}) do if type(T[k]) == "number" and type(v) == "number" then T[k] = v end end
            end
        end
    end)
    S.Master = true
    task.spawn(function()
        local last = ""
        while gui.Parent do
            task.wait(3)
            pcall(function()
                local a = {}
                for k, v in pairs(S) do a[#a + 1] = k .. "=" .. tostring(v) end
                for k, v in pairs(T) do a[#a + 1] = k .. "=" .. tostring(v) end
                table.sort(a)
                local sig = table.concat(a, ";")
                if sig ~= last then
                    last = sig
                    writefile(CFG_FILE, HttpService:JSONEncode({ S = S, T = T }))
                end
            end)
        end
    end)
end

---------------------------------------------------------------------
-- PROTECTION ENGINE v5
---------------------------------------------------------------------
local char, hrp, hum
local lastSafe, calmCF, lastPos, prevV
local spawnTime, safeTimer, sitT, scanT = 0, 0, 0, 0
local origWS = 16
local charConn
local bangT, bangData, lastRoot = {}, {}, {}
local ghostUntil, ghosted = {}, {}   -- ghostUntil[p] = math.huge  => hidden manually
local partsOf = {}
local flingLog = {}
local jailUntil, jailed = {}, {}
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local BODYMOVERS = {
    BodyVelocity = true, BodyPosition = true, BodyGyro = true, BodyThrust = true, BodyAngularVelocity = true,
    BodyForce = true, RocketPropulsion = true, AlignPosition = true, AlignOrientation = true, LinearVelocity = true,
    VectorForce = true, AngularVelocity = true, LineForce = true, Torque = true,
}

local function applyTrip()
    if not hum or not hum.Parent then return end
    local en = not (S.Master and S.AntiTrip)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, en)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, en)
    end)
end

local function isForeign(part)
    if not part or not part:IsA("BasePart") then return false end
    if char and part:IsDescendantOf(char) then return false end
    local m = part:FindFirstAncestorOfClass("Model")
    return m ~= nil and Players:GetPlayerFromCharacter(m) ~= nil
end

local function jointParts(d)
    if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
        return d.Part0, d.Part1
    elseif d:IsA("Constraint") then
        return d.Attachment0 and d.Attachment0.Parent, d.Attachment1 and d.Attachment1.Parent
    end
end

local function inspectLink(d)
    if not d.Parent or not char then return end
    if not (S.Master and S.AntiAttach) then return end
    local p0, p1 = jointParts(d)
    if not p0 and not p1 then return end
    local mine = (p0 and p0:IsDescendantOf(char)) or (p1 and p1:IsDescendantOf(char))
    if mine and (isForeign(p0) or isForeign(p1)) then
        local cls = d.ClassName
        d:Destroy()
        detect("Anti-Attach", "تم قطع وصلة (" .. cls .. ") تربطك بلاعب آخر")
    end
end

local function scanLinks()
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then inspectLink(d) end
    end
end

local function findGround(pos)
    local filter = { char }
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then filter[#filter + 1] = p.Character end
    end
    rayParams.FilterDescendantsInstances = filter
    local hit = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -100, 0), rayParams)
    if hit then return hit.Position + Vector3.new(0, 3.5, 0) end
    return pos
end

-- closest other player to a point (used to blame the attacker)
local function nearestPlayer(pos, maxD)
    local best, bd = nil, maxD
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (r.Position - pos).Magnitude
                if d < bd then best, bd = p, d end
            end
        end
    end
    return best
end

local function hide(p, secs)
    if ghostUntil[p] ~= math.huge then ghostUntil[p] = os.clock() + secs end
end

-- VOID PRISON: on YOUR screen the offender is dropped under the map and pinned there
-- (anchored + re-pinned every frame). He can no longer touch, follow or overlap your character.
local function jail(p, secs)
    if S.VoidPrison then
        local u = os.clock() + secs
        if (jailUntil[p] or 0) < u then jailUntil[p] = u end
    else
        hide(p, secs)
    end
end

local function voidY()
    local fh = workspace.FallenPartsDestroyHeight
    if fh > -1e5 then return fh + 150 end
    return -1500
end

local function enforceJail()
    local now = os.clock()
    for p, untilT in pairs(jailUntil) do
        local c = p.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        if untilT > now then
            if r then
                jailed[p] = true
                r.Anchored = true
                r.CFrame = CFrame.new((p.UserId % 50) * 8, voidY(), 0)
            end
        else
            jailUntil[p] = nil
            if jailed[p] then
                jailed[p] = nil
                if r then r.Anchored = false end
            end
        end
    end
end

local function watchOther(p)
    if p == LP then return end
    local function hook(c)
        local set = {}
        partsOf[p] = set
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then set[d] = true end
        end
        bind(c.DescendantAdded, function(d)
            if d:IsA("BasePart") then set[d] = true end
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
                task.delay(0.1, inspectLink, d)
            end
        end)
        bind(c.DescendantRemoving, function(d) set[d] = nil end)
    end
    if p.Character then hook(p.Character) end
    bind(p.CharacterAdded, hook)
end

local function bindChar(c)
    char = c
    hrp = c:WaitForChild("HumanoidRootPart", 10)
    hum = c:WaitForChild("Humanoid", 10)
    spawnTime = os.clock()
    sitT, prevV = 0, nil
    if hrp then lastSafe = hrp.CFrame; calmCF = hrp.CFrame; lastPos = hrp.Position end
    if hum then origWS = hum.WalkSpeed end
    applyTrip()
    if charConn then charConn:Disconnect() end
    charConn = c.DescendantAdded:Connect(function(d)
        if os.clock() - spawnTime < 2 or not S.Master then return end
        if S.AntiBodyMover and BODYMOVERS[d.ClassName] and not d:FindFirstAncestorOfClass("Tool") then
            local cls = d.ClassName
            task.defer(function()
                if d.Parent then
                    d:Destroy()
                    detect("Anti-BodyMover", "تم حظر محرك (" .. cls .. ") مفروض عليك")
                end
            end)
        elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
            task.delay(0.1, inspectLink, d)
        end
    end)
    conns[#conns + 1] = charConn
end

if LP.Character then task.spawn(bindChar, LP.Character) end
bind(LP.CharacterAdded, bindChar)
for _, p in ipairs(Players:GetPlayers()) do watchOther(p) end
bind(Players.PlayerAdded, watchOther)
bind(Players.PlayerRemoving, function(p)
    jailUntil[p] = nil; jailed[p] = nil; bangT[p] = nil; bangData[p] = nil; lastRoot[p] = nil; ghostUntil[p] = nil; ghosted[p] = nil; partsOf[p] = nil
    if UI.radarDots and UI.radarDots[p] then UI.radarDots[p]:Destroy(); UI.radarDots[p] = nil end
end)

-- collisions + ghosting. Runs BEFORE physics (Stepped) and again after it (Heartbeat)
-- so other players' parts can never push you, even for one frame.
local function applyCollisions()
    local now = os.clock()
    local collide = S.Master and S.AntiCollide
    for p, set in pairs(partsOf) do
        local gh = ghostUntil[p] and ghostUntil[p] > now
        for part in pairs(set) do
            if part.Parent then
                if collide or gh then part.CanCollide = false end
                if gh then part.LocalTransparencyModifier = 1
                elseif ghosted[p] then part.LocalTransparencyModifier = 0 end
            end
        end
        if gh ~= (ghosted[p] or false) then
            local c = p.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function()
                    h.DisplayDistanceType = gh and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
                end)
            end
        end
        ghosted[p] = gh or nil
    end
end
bind(RunService.Stepped, applyCollisions)
bind(RunService.Heartbeat, applyCollisions)
bind(RunService.Stepped, enforceJail)
bind(RunService.Heartbeat, enforceJail)
bind(RunService.RenderStepped, enforceJail)

local function engineStep(dt)
    if not (S.Master and char and hrp and hrp.Parent and hum and hum.Health > 0 and lastSafe) then return end
    local now = os.clock()
    local sp = now - spawnTime
    local v, w = hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity
    if sp < 1.2 then prevV = v; calmCF = hrp.CFrame; return end

    local fh = workspace.FallenPartsDestroyHeight
    local vFlat = Vector3.new(v.X, math.max(v.Y, 0), v.Z).Magnitude
    local seated = hum.SeatPart ~= nil
    local limit = seated and T.FlingVel * 2.5 or T.FlingVel
    local spike = prevV ~= nil and (v - prevV).Magnitude > T.FlingVel * 0.8 and vFlat > T.FlingVel * 0.4
    prevV = v
    local flung = vFlat > limit or w.Magnitude > T.SpinVel or spike

    -------------------------------------------------- Anti-Fling
    if S.AntiFling and flung then
        local attacker = nearestPlayer(hrp.Position, 35)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = calmCF or lastSafe
        prevV = Vector3.zero
        if not seated then hum.PlatformStand = false end
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)

        -- repeated flings => hide the likely attacker for longer and jump to the safe spot
        flingLog[#flingLog + 1] = now
        for i = #flingLog, 1, -1 do if now - flingLog[i] > 5 then table.remove(flingLog, i) end end
        local who = ""
        if attacker then
            jail(attacker, (#flingLog >= 2) and 60 or 30)
            who = " — المشتبه: " .. attacker.DisplayName
        end
        if #flingLog >= 3 then
            hrp.CFrame = lastSafe + Vector3.new(0, 3, 0)
            flingLog = {}
        end
        detect("Anti-Fling", string.format("تم إيقاف قذفة بسرعة %.0f%s", vFlat, who))
    else
        if not flung then calmCF = hrp.CFrame end
        safeTimer += dt
        if safeTimer > 0.2 and vFlat < 40 and w.Magnitude < 20 and hum.FloorMaterial ~= Enum.Material.Air then
            if not (fh > -1e5 and hrp.Position.Y < fh + 150) then
                lastSafe = hrp.CFrame
                safeTimer = 0
            end
        end
    end

    -------------------------------------------------- Anti-Void
    if S.AntiVoid and fh > -1e5 and hrp.Position.Y < fh + 60 then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = lastSafe + Vector3.new(0, 3, 0)
        detect("Anti-Void", "تم سحبك من الهاوية")
    end

    -------------------------------------------------- Anti-Teleport
    if S.AntiTeleport and lastPos and (hrp.Position - lastPos).Magnitude > T.TpDist then
        hrp.CFrame = CFrame.new(lastPos)
        detect("Anti-Teleport", "تم التراجع عن نقل مفاجئ")
    end
    lastPos = hrp.Position

    -------------------------------------------------- Anti-Anchor
    if S.AntiAnchor and sp > 3 and hrp.Anchored then
        hrp.Anchored = false
        detect("Anti-Anchor", "تم فك تثبيت شخصيتك")
    end

    -------------------------------------------------- Anti-Freeze
    if S.AntiFreeze then
        if hum.PlatformStand and not hum.SeatPart then
            hum.PlatformStand = false
            detect("Anti-Freeze", "تم إلغاء الشلل الإجباري")
        end
        if hum.WalkSpeed > 0 then origWS = hum.WalkSpeed
        elseif origWS > 0 and sp > 3 then
            hum.WalkSpeed = origWS
            detect("Anti-Freeze", "تمت استعادة سرعة مشيك")
        end
    end

    -------------------------------------------------- Anti-Sit
    if S.AntiSit and hum.Sit and not hum.SeatPart then
        sitT += dt
        if sitT > 0.6 then
            sitT = 0
            hum.Sit = false
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            detect("Anti-Sit", "تم إلغاء جلوس إجباري")
        end
    else
        sitT = 0
    end

    -------------------------------------------------- Anti-Camera
    if S.AntiCamera and not seated then
        local cam = workspace.CurrentCamera
        local sub = cam and cam.CameraSubject
        if sub and sub ~= hum then
            local m = sub:FindFirstAncestorOfClass("Model")
            local pl = m and Players:GetPlayerFromCharacter(m)
            if pl and pl ~= LP then
                cam.CameraSubject = hum
                detect("Anti-Camera", "تم إرجاع كاميرتك بعد أن خطفها " .. pl.DisplayName)
            end
        end
    end

    -------------------------------------------------- Anti-Attach (periodic scan)
    scanT += dt
    if scanT > 0.5 then
        scanT = 0
        if S.AntiAttach then scanLinks() end
    end

    -------------------------------------------------- other players: flingers + bangers
    local mySpeed = v.Magnitude
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local pos = r.Position
                local prevPos = lastRoot[p]
                lastRoot[p] = pos
                local moveSpeed = (prevPos and dt > 0) and (pos - prevPos).Magnitude / dt or 0
                local prevDist = prevPos and (prevPos - hrp.Position).Magnitude or math.huge
                local rel = hrp.CFrame:PointToObjectSpace(pos)
                local dist = rel.Magnitude

                -- Anti-Flinger: fast / spinning / teleporting-at-you players
                if S.AntiFlinger and dist < 80 then
                    local rv = r.AssemblyLinearVelocity
                    local rs = Vector3.new(rv.X, math.max(rv.Y, 0), rv.Z).Magnitude
                    local fast = rs > T.FlingerVel
                    local spinning = r.AssemblyAngularVelocity.Magnitude > T.FlingerVel * 0.6
                    local dash = moveSpeed > T.FlingerVel * 1.5 and dist < 30 and prevDist < 45
                    if fast or spinning or dash then
                        if not (ghostUntil[p] and ghostUntil[p] > now) then
                            detect("Anti-Flinger", p.DisplayName .. " يحاول قذفك — تم رميه في الهاوية")
                        end
                        jail(p, 25)
                        r.AssemblyLinearVelocity = Vector3.zero
                        r.AssemblyAngularVelocity = Vector3.zero
                    end
                end

                -- Anti-Bang: oscillation in my face, glued behind me, or CFrame-attached follower
                if S.AntiBang then
                    local st = bangData[p]
                    if not st then
                        st = { t = 0, flips = 0, sign = 0, win = now, prevD = dist, behind = 0, strikes = 0, lastStrike = -100 }
                        bangData[p] = st
                    end
                    local dd = (dt > 0) and (dist - st.prevD) / dt or 0
                    st.prevD = dist
                    if now - st.win > 1.5 then st.win = now; st.flips = 0 end

                    local trigger, why = false, ""
                    if dist < T.BangDist then
                        st.t += dt
                        local sg = (dd > 4 and 1) or (dd < -4 and -1) or 0
                        if sg ~= 0 and sg ~= st.sign then st.flips += 1; st.sign = sg end
                        if rel.Z > 0.2 and math.abs(rel.X) < 1.6 and dist < 3.2 and mySpeed < 10 then
                            st.behind += dt
                        else
                            st.behind = math.max(0, st.behind - dt)
                        end
                        if st.t >= T.BangTime and st.flips >= 3 then
                            trigger, why = true, "حركة ترددية"
                        elseif st.behind >= T.BangTime then
                            trigger, why = true, "لاصق بظهرك"
                        end
                    else
                        st.t = math.max(0, st.t - dt * 2)
                        st.behind = math.max(0, st.behind - dt * 2)
                    end

                    if dist < 9 and mySpeed > 5 then
                        local g = st.glue
                        if not g or (rel - g.rel).Magnitude > 1.4 then
                            st.glue = { rel = rel, pos = hrp.Position, t = now }
                        elseif now - g.t >= 1.2 and (hrp.Position - g.pos).Magnitude >= 8 then
                            trigger, why = true, "ملتصق فيك أثناء حركتك"
                        end
                    else
                        st.glue = nil
                    end

                    if trigger then
                        st.t, st.behind, st.flips, st.glue = 0, 0, 0, nil
                        st.strikes = (now - st.lastStrike < 60) and (st.strikes + 1) or 1
                        st.lastStrike = now
                        if not S.VoidPrison then
                            local away = (hrp.Position - pos) * Vector3.new(1, 0, 1)
                            local look = hrp.CFrame.LookVector
                            away = (away.Magnitude > 0.1) and away.Unit or look
                            local far = T.Escape * (1 + 0.5 * math.min(st.strikes - 1, 3))
                            local target = findGround(hrp.Position + away * far)
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.CFrame = CFrame.new(target, target + look)
                            calmCF = hrp.CFrame
                        end
                        jail(p, 60 * st.strikes)
                        detect("Anti-Bang", p.DisplayName .. " (" .. why .. ") — " ..
                            (S.VoidPrison and "تم رميه تحت الأرض وتثبيته في الهاوية" or "تم الهروب وإخفاؤه") ..
                            ((st.strikes > 1) and "  [تكرار x" .. st.strikes .. "]" or ""))
                    end
                    bangT[p] = st.t
                end
            end
        end
    end
end

bind(RunService.Heartbeat, function(dt)
    pcall(engineStep, dt)
end)

---------------------------------------------------------------------
-- ANIMATION GUARD
-- Bang / harassment scripts play a short looping "action" animation on the
-- attacker. Those animations are replicated to your client, so we can see
-- them even when the attacker is far away from you. This guard stops them on
-- YOUR screen and hides the player who keeps playing them. Every detected
-- animation id is written to the log tab.
---------------------------------------------------------------------
local blockedIds, suspect = {}, {}
local ACTION = {}
for _, n in ipairs({ "Action", "Action2", "Action3", "Action4" }) do
    local ok, e = pcall(function() return Enum.AnimationPriority[n] end)
    if ok and e then ACTION[e] = true end
end

local function evaluateTrack(p, track)
    if not (S.Master and S.AntiBangAnim) then return end
    if not track or not track.IsPlaying then return end
    local anim = track.Animation
    local id = anim and anim.AnimationId or "?"
    local len = track.Length
    local sus = blockedIds[id] or (track.Looped and ACTION[track.Priority] and len > 0 and len <= 2.2)
    if sus then
        pcall(function() track:Stop(0) end)
        if not blockedIds[id] then blockedIds[id] = true end
        suspect[p] = (suspect[p] or 0) + 1
        detect("Anti-Anim", p.DisplayName .. " يشغّل أنيميشن مضايقة (" .. (tostring(id):gsub("%D", "")) .. ") — تم إيقافه عندك")
        if suspect[p] == 1 then hide(p, 15) elseif suspect[p] >= 2 then jail(p, 60) end
    end
end

local function hookAnim(p)
    if p == LP then return end
    local function onChar(c)
        task.spawn(function()
            local h = c:WaitForChild("Humanoid", 10)
            if not h then return end
            local an = h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 5)
            if not an then return end
            bind(an.AnimationPlayed, function(track)
                evaluateTrack(p, track)
                task.delay(0.3, evaluateTrack, p, track)   -- Length may still be 0 right at play time
            end)
        end)
    end
    if p.Character then onChar(p.Character) end
    bind(p.CharacterAdded, onChar)
end
for _, p in ipairs(Players:GetPlayers()) do hookAnim(p) end
bind(Players.PlayerAdded, hookAnim)

-- sweep: keeps already-known bad animations stopped and catches ones that started before the hook
task.spawn(function()
    while gui.Parent do
        task.wait(0.4)
        if S.Master and S.AntiBangAnim then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local h = p.Character:FindFirstChildOfClass("Humanoid")
                    local an = h and h:FindFirstChildOfClass("Animator")
                    if an then
                        local ok, tracks = pcall(function() return an:GetPlayingAnimationTracks() end)
                        if ok then
                            for _, tr in ipairs(tracks) do evaluateTrack(p, tr) end
                        end
                    end
                end
            end
        end
    end
end)

---------------------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------------------
local Root, Main, rootScale
local isOpen = false
local refreshStatus, setOpen, askClose

local function paintOrb()
    if not UI.orbText then return end
    local now, n = os.clock(), 0
    for i = #recent, 1, -1 do
        if now - recent[i] > 8 then table.remove(recent, i) else n += 1 end
    end
    local state, txt, sub, col
    if not S.Master then state, txt, sub, col = "off", "متوقف", "الدرع معطّل", C.bad
    elseif n == 0 then state, txt, sub, col = "safe", "آمن", "لا توجد تهديدات", C.good
    elseif n < 3 then state, txt, sub, col = "alert", "تنبيه", "تم صد نشاط مشبوه", C.warn
    else state, txt, sub, col = "danger", "خطر", "هجوم! الدرع صامد", C.bad end
    if UI.orbSub then UI.orbSub.Text = sub end
    if UI.orbState == state then return end
    UI.orbState = state
    UI.orbText.Text = txt
    UI.orbText.TextColor3 = col
    tween(UI.coreStroke, 0.3, { Color = col })
    for _, f in ipairs(UI.glowLayers) do tween(f, 0.3, { BackgroundColor3 = col }) end
end

local function buildMain()
    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(900, 500)
    local W = math.min(600, vp.X - 16)
    local H = math.min(390, vp.Y - 16)

    Root = new("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Visible = false, ZIndex = 10,
    }, gui)
    rootScale = new("UIScale", { Scale = 0.8 }, Root)

    UI.glows, UI.glowTr = {}, {}
    for i, ex in ipairs({ 10, 24, 42 }) do
        local g = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, ex, 1, ex),
            BackgroundColor3 = (i == 2) and C.accent2 or C.accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
        }, Root)
        corner(g, 16 + ex / 2)
        UI.glows[i], UI.glowTr[i] = g, 0.82 + i * 0.03
    end

    Main = new("CanvasGroup", {
        Name = "Main", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
        GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
    }, Root)
    corner(Main, 16)
    local bgGrad = new("UIGradient", { Color = ColorSequence.new(RGB(86, 74, 206), RGB(160, 92, 236)), Rotation = 45 }, Main)
    spin(bgGrad, 9)
    glowStroke(Main, 2.5, 80)

    for i = 1, 14 do
        task.spawn(function()
            task.wait(math.random() * 4)
            local d = new("Frame", {
                Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)), BackgroundColor3 = (i % 2 == 0) and C.gold or Color3.new(1, 1, 1),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
            }, Main)
            round(d)
            while Main.Parent and gui.Parent do
                local x = math.random()
                d.Position = UDim2.fromScale(x, 1.02)
                d.BackgroundTransparency = 0.3
                local t = math.random(60, 110) / 10
                tween(d, t, { Position = UDim2.fromScale(x, -0.05), BackgroundTransparency = 1 }, Enum.EasingStyle.Linear)
                task.wait(t)
            end
        end)
    end

    ------------------------------------------------ header
    local header = new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, ZIndex = 5, ClipsDescendants = true }, Main)
    makeDraggable(header, Root)
    local line = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6 }, header)
    new("UIGradient", {
        Color = ColorSequence.new({ KP(0, C.accent), KP(0.5, C.accent2), KP(1, C.gold) }),
        Transparency = NumberSequence.new({ NK(0, 1), NK(0.2, 0.1), NK(0.8, 0.1), NK(1, 1) }),
    }, line)

    local logo = new("Frame", { Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6 }, header)
    corner(logo, 9)
    spin(new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2), Rotation = 45 }, logo), 70)
    lbl(logo, { Size = UDim2.fromScale(1, 1), Text = "Z", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBlack, ZIndex = 7 })
    local ttl = lbl(header, { Position = UDim2.fromOffset(52, 3), Size = UDim2.fromOffset(170, 24), Text = "ZXCV", Font = Enum.Font.GothamBlack, TextSize = 19, ZIndex = 6 })
    local ttlG = new("UIGradient", { Color = ColorSequence.new({ KP(0, Color3.new(1, 1, 1)), KP(0.35, C.gold), KP(0.65, C.accent2), KP(1, Color3.new(1, 1, 1)) }), Offset = Vector2.new(-1, 0) }, ttl)
    loop(ttlG, 2.2, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Linear)
    lbl(header, { Position = UDim2.fromOffset(52, 27), Size = UDim2.fromOffset(190, 16), Text = "النسخة الخرافية  •  v6.0", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.gold, ZIndex = 6 })

    local pillF = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -82, 0.5, 0), Size = UDim2.fromOffset(112, 26), BackgroundColor3 = C.panel, ZIndex = 6 }, header)
    round(pillF)
    UI.pillStroke = stroke(pillF, C.good, 1.5, 0)
    UI.pillDot = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.good, BorderSizePixel = 0, ZIndex = 7 }, pillF)
    round(UI.pillDot)
    loop(UI.pillDot, 0.8, { BackgroundTransparency = 0.7 })
    UI.pillText = lbl(pillF, { Position = UDim2.fromOffset(25, 0), Size = UDim2.new(1, -28, 1, 0), Text = "محمي", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.good, ZIndex = 7 })
    UI.fps = lbl(header, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -202, 0.5, 0), Size = UDim2.fromOffset(60, 14), Text = "-- FPS", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6 })

    local function hbtn(txt, xOff, col, fn)
        local b = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = C.panel2, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = col,
            AutoButtonColor = false, ZIndex = 8,
        }, header)
        corner(b, 8)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundColor3 = col, TextColor3 = C.bg }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundColor3 = C.panel2, TextColor3 = col }) end)
        b.MouseButton1Click:Connect(fn)
    end
    hbtn("X", -10, C.bad, function() askClose() end)
    hbtn("-", -44, C.gold, function() setOpen(false) end)

    task.spawn(function()
        while Main.Parent and gui.Parent do
            task.wait(3.5)
            if not Main.Parent then break end
            local sh = new("Frame", { Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(0, -100, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 5 }, header)
            new("UIGradient", { Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0), NK(1, 1) }) }, sh)
            tween(sh, 1.2, { Position = UDim2.new(1, 10, 0, 0) }, Enum.EasingStyle.Sine)
            task.delay(1.3, function() sh:Destroy() end)
        end
    end)

    ------------------------------------------------ sidebar + tabs
    local side = new("Frame", { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(0, 132, 1, -50), BackgroundTransparency = 1, ZIndex = 4 }, Main)
    local TABS = { "الرئيسية", "الحمايات", "الضبط", "اللاعبون", "السجل", "معلومات" }
    local TAB_H, TAB_STEP = 34, 38
    local holder = new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, #TABS * TAB_STEP), BackgroundTransparency = 1, ZIndex = 5 }, side)
    local hl = new("Frame", { Size = UDim2.new(1, 0, 0, TAB_H), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 5 }, holder)
    corner(hl, 10)
    new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, hl)
    stroke(hl, C.accent2, 1, 0.2)
    local hlBar = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 18), BackgroundColor3 = C.gold, BorderSizePixel = 0, ZIndex = 6 }, hl)
    round(hlBar)

    local content = new("Frame", { Position = UDim2.fromOffset(140, 58), Size = UDim2.new(1, -150, 1, -68), BackgroundTransparency = 1, ZIndex = 4 }, Main)
    local pages, tabBtns = {}, {}
    local current

    local function makePage(name, scrolling)
        local pg = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, content)
        local body
        if scrolling then
            body = new("ScrollingFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                ScrollBarImageColor3 = C.gold, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 5,
            }, pg)
            new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)
        else
            body = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, pg)
        end
        pages[name] = pg
        return body
    end

    local function popIn(pg)
        local body = pg:FindFirstChildWhichIsA("ScrollingFrame") or pg:FindFirstChildWhichIsA("Frame")
        if not body then return end
        local n = 0
        for _, ch in ipairs(body:GetChildren()) do
            if ch:IsA("GuiObject") then
                n += 1
                local us = ch:FindFirstChild("PopScale") or new("UIScale", { Name = "PopScale" }, ch)
                us.Scale = 0.82
                task.delay(math.min(n, 12) * 0.045, function()
                    if us.Parent then tween(us, 0.5, { Scale = 1 }, Enum.EasingStyle.Back) end
                end)
            end
        end
    end

    local function selectTab(name)
        if current == name then return end
        current = name
        for n, pg in pairs(pages) do if n ~= name then pg.Visible = false end end
        local pg = pages[name]
        pg.Position = UDim2.fromOffset(0, 18)
        pg.GroupTransparency = 1
        pg.Visible = true
        tween(pg, 0.45, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Back)
        popIn(pg)
        for i, t in ipairs(TABS) do
            local on = (t == name)
            tween(tabBtns[t], 0.25, { TextColor3 = on and C.text or C.dim })
            if on then tween(hl, 0.45, { Position = UDim2.fromOffset(0, (i - 1) * TAB_STEP) }, Enum.EasingStyle.Back) end
        end
    end

    for i, t in ipairs(TABS) do
        local b = new("TextButton", {
            Position = UDim2.fromOffset(0, (i - 1) * TAB_STEP), Size = UDim2.new(1, 0, 0, TAB_H), BackgroundTransparency = 1,
            Text = t, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.dim,
            TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 7,
        }, holder)
        new("UIPadding", { PaddingLeft = UDim.new(0, 16) }, b)
        tabBtns[t] = b
        b.MouseButton1Click:Connect(function() selectTab(t) end)
        b.MouseEnter:Connect(function() if current ~= t then tween(b, 0.15, { TextColor3 = C.text }) end end)
        b.MouseLeave:Connect(function() if current ~= t then tween(b, 0.15, { TextColor3 = C.dim }) end end)
    end

    local sc = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 62), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, ZIndex = 5 }, side)
    corner(sc, 10)
    stroke(sc, C.panel2, 1, 0)
    lbl(sc, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 14), Text = "التهديدات المحظورة", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.dim, ZIndex = 6 })
    UI.sideBlocked = lbl(sc, { Position = UDim2.fromOffset(10, 16), Size = UDim2.new(1, -20, 0, 28), Text = "0", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = C.accent2, ZIndex = 6 })
    UI.sideUptime = lbl(sc, { Position = UDim2.fromOffset(10, 44), Size = UDim2.new(1, -20, 0, 14), Text = "مدة التشغيل 00:00", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.dim, ZIndex = 6 })

    ------------------------------------------------ shared widgets
    local function card(parent, pos, size)
        local f = new("Frame", { Position = pos, Size = size, BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 5 }, parent)
        corner(f, 12)
        stroke(f, C.panel2, 1, 0)
        return f
    end

    local function hover(frame, st)
        frame.MouseEnter:Connect(function() tween(st, 0.2, { Color = C.gold, Transparency = 0 }) end)
        frame.MouseLeave:Connect(function() tween(st, 0.2, { Color = C.panel2, Transparency = 0 }) end)
    end

    ------------------------------------------------ DASHBOARD
    local dash = makePage("الرئيسية", false)

    local oc = card(dash, UDim2.fromOffset(0, 0), UDim2.new(0.5, -3, 0, 150))
    lbl(oc, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 0, 14), Text = "حالة الدرع", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim, ZIndex = 6 })
    local _, glowLayers = orb(oc, C.good, 130, UDim2.new(0.5, 0, 0.5, -4), 7, 0.9, 5)
    UI.glowLayers = glowLayers
    local r1 = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(96, 96), BackgroundTransparency = 1, ZIndex = 6 }, oc)
    round(r1); glowStroke(r1, 3, 170); spin(r1, 40)
    local r2 = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(78, 78), BackgroundTransparency = 1, ZIndex = 6 }, oc)
    round(r2); glowStroke(r2, 1.5, -240)
    local coreF = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.bg, ZIndex = 7 }, oc)
    round(coreF)
    UI.coreStroke = stroke(coreF, C.good, 2.5, 0)
    loop(coreF, 1.1, { Size = UDim2.fromOffset(66, 66) })
    local orbit = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(112, 112), BackgroundTransparency = 1, ZIndex = 8 }, oc)
    spin(orbit, 70)
    for k = 0, 2 do
        local a = math.rad(k * 120)
        local dd = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * 56, 0.5, -math.cos(a) * 56),
            Size = UDim2.fromOffset(7, 7), Rotation = 45, BackgroundColor3 = (k == 0) and C.gold or C.accent2, BorderSizePixel = 0, ZIndex = 9,
        }, orbit)
        loop(dd, 0.6 + k * 0.15, { Size = UDim2.fromOffset(10, 10) })
    end
    UI.orbText = lbl(coreF, { Size = UDim2.fromScale(1, 1), Text = "آمن", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = C.good, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
    UI.orbSub = lbl(oc, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.new(1, -16, 0, 16), Text = "لا توجد تهديدات", TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 })

    local rc = card(dash, UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 0, 150))
    lbl(rc, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 0, 14), Text = "رادار التهديدات", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim, ZIndex = 6 })
    local RADIUS = 56
    UI.RADIUS = RADIUS
    local rad = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 8), Size = UDim2.fromOffset(RADIUS * 2, RADIUS * 2), BackgroundColor3 = RGB(46, 66, 150), ZIndex = 6 }, rc)
    round(rad); stroke(rad, C.accent2, 1.5, 0)
    for _, sz in ipairs({ 0.66, 0.33 }) do
        local rr = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(sz, sz), BackgroundTransparency = 1, ZIndex = 7 }, rad)
        round(rr); stroke(rr, C.accent2, 1, 0.55)
    end
    new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.accent2, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 7 }, rad)
    new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.accent2, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 7 }, rad)
    local sweep = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = C.good, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 8 }, rad)
    spin(sweep, 140)
    local me = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 10 }, rad)
    round(me)
    task.spawn(function()
        while rad.Parent and gui.Parent do
            local pr = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, ZIndex = 9 }, rad)
            round(pr)
            local ps = stroke(pr, C.good, 1.5, 0.1)
            tween(pr, 1.6, { Size = UDim2.fromOffset(RADIUS * 2, RADIUS * 2) }, Enum.EasingStyle.Quad)
            tween(ps, 1.6, { Transparency = 1 })
            task.delay(1.7, function() pr:Destroy() end)
            task.wait(1.8)
        end
    end)
    UI.radarDots = {}
    UI.makeDot = function(p)
        local d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C.accent2, ZIndex = 9, Visible = false }, rad)
        round(d)
        UI.radarDots[p] = d
        return d
    end

    local row = new("Frame", { Position = UDim2.fromOffset(0, 156), Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, ZIndex = 5 }, dash)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, row)
    local function stat(order, name, col)
        local c = card(row, UDim2.new(), UDim2.new(0.25, -4.5, 1, 0))
        c.LayoutOrder = order
        lbl(c, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -16, 0, 14), Text = name, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim, ZIndex = 6 })
        return lbl(c, { Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -16, 0, 30), Text = "0", Font = Enum.Font.GothamBlack, TextSize = 19, TextColor3 = col, ZIndex = 6 })
    end
    UI.sBlocked = stat(1, "المحظور", C.accent2)
    UI.sUptime  = stat(2, "مدة التشغيل", C.gold)
    UI.sFps     = stat(3, "الإطارات", C.good)
    UI.sNear    = stat(4, "القريبون", C.accent)

    local mb = new("TextButton", {
        Position = UDim2.fromOffset(0, 220), Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.new(1, 1, 1),
        Text = "", AutoButtonColor = false, ZIndex = 6,
    }, dash)
    corner(mb, 12)
    UI.masterGrad = new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, mb)
    UI.masterText = lbl(mb, { Size = UDim2.fromScale(1, 1), Text = "", Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7 })
    new("UIStroke", { Color = RGB(40, 20, 110), Thickness = 1.2, Transparency = 0.4 }, UI.masterText)
    mb.MouseEnter:Connect(function() tween(mb, 0.15, { BackgroundTransparency = 0.2 }) end)
    mb.MouseLeave:Connect(function() tween(mb, 0.15, { BackgroundTransparency = 0 }) end)
    mb.MouseButton1Click:Connect(function() S.Master = not S.Master; refreshStatus() end)

    -- panic / emergency button (also key P)
    local function panic()
        S.Master = true
        for _, k in ipairs({ "AntiFling", "AntiFlinger", "AntiCollide", "AntiAttach", "AntiBodyMover", "AntiBang", "AntiBangAnim", "VoidPrison", "AntiVoid" }) do S[k] = true end
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            if lastSafe then hrp.CFrame = lastSafe + Vector3.new(0, 3, 0) end
        end
        for _, f in pairs(UI.renderers) do pcall(f, true) end
        refreshStatus(true)
        notify("وضع الطوارئ", "تم تفعيل الحمايات الأساسية وإرجاعك لآخر مكان آمن", C.warn)
    end
    local pb = new("TextButton", {
        Position = UDim2.fromOffset(0, 266), Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.warn,
        Text = "وضع الطوارئ  •  زر P", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = RGB(60, 30, 130),
        AutoButtonColor = false, ZIndex = 6,
    }, dash)
    corner(pb, 12)
    pb.MouseEnter:Connect(function() tween(pb, 0.15, { BackgroundTransparency = 0.25 }) end)
    pb.MouseLeave:Connect(function() tween(pb, 0.15, { BackgroundTransparency = 0 }) end)
    pb.MouseButton1Click:Connect(panic)
    bind(UserInputService.InputBegan, function(i, gpe)
        if not gpe and i.KeyCode == Enum.KeyCode.P then panic() end
    end)

    ------------------------------------------------ PROTECTIONS
    local prot = makePage("الحمايات", true)
    local MODS = {
        { "Master", "الدرع الرئيسي", "تشغيل / إيقاف كل الحمايات", "M", nil },
        { "AntiFling", "مضاد القذف", "يلغي السرعة والدوران العنيفين عن شخصيتك", "F", "Anti-Fling" },
        { "AntiFlinger", "مضاد القاذفين", "يكشف اللاعب القاذف ويخفيه ويصفّر سرعته", "FL", "Anti-Flinger" },
        { "AntiBangAnim", "حارس الأنيميشن", "يوقف أنيميشن المضايقة عندك حتى لو بعيد، ويسجن صاحبه", "AM", "Anti-Anim" },
        { "VoidPrison", "سجن الهاوية", "يرمي المضايق والقاذف تحت الأرض عندك ويثبّته هناك (على شاشتك)", "VP", nil },
        { "AntiCollide", "مضاد التصادم", "الآخرون ما يقدرون يدفعونك", "C", nil },
        { "AntiBang", "مضاد المضايقة", "يكشف المضايقة ويبتعد ويخفي المضايق", "B", "Anti-Bang" },
        { "AntiAttach", "مضاد الالتصاق", "يقطع الوصلات التي تربطك باللاعبين", "A", "Anti-Attach" },
        { "AntiBodyMover", "مضاد المحركات", "يحذف محركات القوة المفروضة عليك", "BM", "Anti-BodyMover" },
        { "AntiTrip", "مضاد السقوط", "يمنع السقوط والترنح الإجباري", "T", nil },
        { "AntiSit", "مضاد الجلوس", "يلغي الجلوس الإجباري بدون مقعد", "S", "Anti-Sit" },
        { "AntiVoid", "مضاد الهاوية", "يرجعك قبل السقوط للفراغ", "V", "Anti-Void" },
        { "AntiAnchor", "مضاد التجميد", "يفك تثبيت شخصيتك إذا تجمدت", "AN", "Anti-Anchor" },
        { "AntiFreeze", "مضاد الشلل", "يرجع سرعتك ويلغي الشلل", "FZ", "Anti-Freeze" },
        { "AntiCamera", "مضاد خطف الكاميرا", "يرجع كاميرتك إذا أحد خطفها (يعطل المشاهدة)", "CM", "Anti-Camera" },
        { "AntiTeleport", "مضاد النقل", "يعيد النقل المفاجئ (قد يؤثر على لعبتك)", "TP", "Anti-Teleport" },
    }
    for i, m in ipairs(MODS) do
        local key, name, desc, icon, tag = m[1], m[2], m[3], m[4], m[5]
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 58), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = i, BorderSizePixel = 0, ZIndex = 6 }, prot)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        local ib = new("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, r)
        corner(ib, 10)
        new("UIGradient", { Color = ColorSequence.new(RGB(150, 100, 240), RGB(30, 190, 230)), Rotation = 45 }, ib)
        lbl(ib, { Size = UDim2.fromScale(1, 1), Text = icon, TextSize = (#icon > 1) and 12 or 16, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
        lbl(r, { Position = UDim2.fromOffset(58, 7), Size = UDim2.new(1, -170, 0, 20), Text = name, Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 7 })
        lbl(r, { Position = UDim2.fromOffset(58, 28), Size = UDim2.new(1, -140, 0, 26), Text = desc, TextSize = 10, TextColor3 = C.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7 })
        if tag then
            UI.modLabels[tag] = lbl(r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -66, 0.5, 0), Size = UDim2.fromOffset(40, 16), Text = "×0", Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7 })
        end
        local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(44, 24), BackgroundColor3 = C.off, ZIndex = 7 }, r)
        round(sw)
        local knob = new("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 8 }, sw)
        round(knob)
        local function render(anim)
            local on = S[key]
            local t = anim and 0.25 or 0
            tween(sw, t, { BackgroundColor3 = on and C.good or C.off })
            tween(knob, t, { Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) }, Enum.EasingStyle.Back)
            if anim then
                tween(knob, 0.12, { Size = UDim2.fromOffset(22, 18) })
                task.delay(0.12, function() if knob.Parent then tween(knob, 0.25, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Back) end end)
                tween(st, 0.12, { Color = on and C.good or C.bad, Thickness = 2.5 })
                task.delay(0.5, function() if st.Parent then tween(st, 0.4, { Color = C.panel2, Thickness = 1 }) end end)
                local ax, ay = sw.AbsolutePosition.X + sw.AbsoluteSize.X / 2, sw.AbsolutePosition.Y + sw.AbsoluteSize.Y / 2
                shockwave(gui, ax, ay, on and C.good or C.bad, 80, 2, 200)
            end
        end
        render(false)
        UI.renderers[key] = render
        local hit = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 9 }, r)
        hit.MouseButton1Click:Connect(function()
            S[key] = not S[key]
            render(true)
            if key == "Master" then refreshStatus() elseif key == "AntiTrip" then applyTrip() end
        end)
    end

    ------------------------------------------------ TUNING
    local tune = makePage("الضبط", true)
    local PRESETS = {
        { "مرن",     C.good,   { FlingVel = 200, SpinVel = 90, FlingerVel = 260, BangTime = 2.5, BangDist = 4, Escape = 12, TpDist = 120 } },
        { "متوازن",  C.accent, { FlingVel = 120, SpinVel = 50, FlingerVel = 160, BangTime = 1, BangDist = 5, Escape = 14, TpDist = 80 } },
        { "صارم",    C.bad,    { FlingVel = 80,  SpinVel = 35, FlingerVel = 110, BangTime = 0.6, BangDist = 6.5, Escape = 18, TpDist = 50 } },
    }
    local prow = new("Frame", { Size = UDim2.new(1, -6, 0, 38), BackgroundTransparency = 1, LayoutOrder = 0, ZIndex = 6 }, tune)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, prow)
    for i, p in ipairs(PRESETS) do
        local b = new("TextButton", {
            Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = p[2], Text = p[1], Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = RGB(40, 24, 110), AutoButtonColor = false, LayoutOrder = i, ZIndex = 7,
        }, prow)
        corner(b, 10)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.25 }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0 }) end)
        b.MouseButton1Click:Connect(function()
            for k, v in pairs(p[3]) do if UI.sliders[k] then UI.sliders[k](v) end end
            notify("تم تطبيق الإعداد", "الوضع: " .. p[1], p[2])
        end)
    end

    local function slider(order, name, key, min, max, step, fmt)
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 56), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = order, BorderSizePixel = 0, ZIndex = 6 }, tune)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        lbl(r, { Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -120, 0, 20), Text = name, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 7 })
        local val = lbl(r, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), Size = UDim2.fromOffset(100, 20), Text = "", Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7 })
        local track = new("Frame", { Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0, ZIndex = 7 }, r)
        round(track)
        local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 8 }, track)
        round(fill)
        new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, fill)
        local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 9 }, track)
        round(knob); stroke(knob, C.gold, 2.5, 0)
        local function setV(v)
            v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
            T[key] = v
            local a = (v - min) / (max - min)
            fill.Size = UDim2.fromScale(a, 1)
            knob.Position = UDim2.fromScale(a, 0.5)
            val.Text = string.format(fmt, v)
        end
        setV(T[key])
        UI.sliders[key] = setV

        local hit = new("TextButton", { Position = UDim2.new(0, 8, 0, 26), Size = UDim2.new(1, -16, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 10 }, r)
        local dragging = false
        local function fromX(x)
            local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            setV(min + (max - min) * a)
        end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                tune.ScrollingEnabled = false
                tween(knob, 0.15, { Size = UDim2.fromOffset(22, 22) }, Enum.EasingStyle.Back)
                fromX(i.Position.X)
            end
        end)
        bind(UserInputService.InputChanged, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                fromX(i.Position.X)
            end
        end)
        bind(UserInputService.InputEnded, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                tune.ScrollingEnabled = true
                tween(knob, 0.2, { Size = UDim2.fromOffset(16, 16) }, Enum.EasingStyle.Back)
            end
        end)
    end
    slider(1, "حد سرعة القذف (أقل = أصرم)", "FlingVel", 40, 400, 5, "%d وحدة/ث")
    slider(2, "حد الدوران", "SpinVel", 10, 200, 5, "%d")
    slider(3, "حد كشف القاذف (سرعة لاعب آخر)", "FlingerVel", 60, 400, 5, "%d وحدة/ث")
    slider(4, "زمن كشف المضايقة", "BangTime", 0.3, 8, 0.1, "%.1f ث")
    slider(5, "مسافة كشف المضايقة", "BangDist", 2, 10, 0.5, "%.1f وحدة")
    slider(6, "مسافة الهروب", "Escape", 5, 40, 1, "%d وحدة")
    slider(7, "حد النقل المفاجئ", "TpDist", 20, 300, 5, "%d وحدة")

    ------------------------------------------------ PLAYERS
    local plPage = makePage("اللاعبون", true)
    local rowsOf = {}
    local function addPlayerRow(p)
        if p == LP or rowsOf[p] then return end
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 46), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 6 }, plPage)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        lbl(r, { Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -190, 0, 20), Text = p.DisplayName, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 7 })
        local ds = lbl(r, { Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -190, 0, 16), Text = "--", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.dim, ZIndex = 7 })
        local b = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(84, 30), BackgroundColor3 = C.accent,
            Text = "إخفاء", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = RGB(40, 24, 110), AutoButtonColor = false, ZIndex = 8,
        }, r)
        corner(b, 9)
        b.Position = UDim2.new(1, -8, 0.5, 0)
        b.Size = UDim2.fromOffset(70, 30)
        b.MouseButton1Click:Connect(function()
            if ghostUntil[p] == math.huge then ghostUntil[p] = nil else ghostUntil[p] = math.huge end
        end)
        local jb = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -84, 0.5, 0), Size = UDim2.fromOffset(70, 30), BackgroundColor3 = C.bad,
            Text = "سجن", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 8,
        }, r)
        corner(jb, 9)
        jb.MouseButton1Click:Connect(function()
            if jailUntil[p] == math.huge then jailUntil[p] = nil else jailUntil[p] = math.huge end
        end)
        rowsOf[p] = { r = r, ds = ds, b = b, jb = jb }
    end
    for _, p in ipairs(Players:GetPlayers()) do addPlayerRow(p) end
    bind(Players.PlayerAdded, addPlayerRow)
    bind(Players.PlayerRemoving, function(p)
        local o = rowsOf[p]
        if o then o.r:Destroy(); rowsOf[p] = nil end
    end)
    task.spawn(function()
        while gui.Parent do
            task.wait(0.5)
            for p, o in pairs(rowsOf) do
                local rr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local d = (rr and hrp and hrp.Parent) and math.floor((rr.Position - hrp.Position).Magnitude) or nil
                local manual = ghostUntil[p] == math.huge
                local hidden = ghostUntil[p] and ghostUntil[p] > os.clock()
                o.ds.Text = (d and (d .. " وحدة") or "غير متاح") .. (hidden and (manual and "  •  مخفي يدويًا" or "  •  مخفي تلقائيًا") or "")
                o.ds.TextColor3 = hidden and C.warn or C.dim
                local jl = jailUntil[p] and jailUntil[p] > os.clock()
                local jm = jailUntil[p] == math.huge
                if jl then o.ds.Text = o.ds.Text .. "  •  مسجون في الهاوية"; o.ds.TextColor3 = C.bad end
                o.jb.Text = jm and "فك" or "سجن"
                o.jb.BackgroundColor3 = jm and C.good or C.bad
                o.b.Text = manual and "إظهار" or "إخفاء"
                o.b.BackgroundColor3 = manual and C.good or C.accent
            end
        end
    end)

    ------------------------------------------------ LOGS
    local logsPage = makePage("السجل", false)
    local clr = new("TextButton", {
        Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.bad, Text = "مسح السجل", Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 6,
    }, logsPage)
    corner(clr, 9)
    clr.MouseEnter:Connect(function() tween(clr, 0.15, { BackgroundTransparency = 0.25 }) end)
    clr.MouseLeave:Connect(function() tween(clr, 0.15, { BackgroundTransparency = 0 }) end)
    local logScroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.gold, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 5,
    }, logsPage)
    new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, logScroll)
    UI.logs = logScroll
    clr.MouseButton1Click:Connect(function()
        for _, c in ipairs(logScroll:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        notify("السجل", "تم مسح السجل", C.warn)
    end)

    ------------------------------------------------ INFO
    local info = makePage("معلومات", true)
    local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)

    local pc = new("Frame", { Size = UDim2.new(1, -6, 0, 168), BackgroundColor3 = C.panel, BackgroundTransparency = 0.08, LayoutOrder = 1, BorderSizePixel = 0, ZIndex = 6 }, info)
    corner(pc, 14)
    glowStroke(pc, 2, 100)
    orb(pc, C.gold, 150, UDim2.new(0.5, 0, 0, 56), 6, 0.92, 6)
    local ringAv = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1, ZIndex = 7 }, pc)
    round(ringAv); glowStroke(ringAv, 3.5, 200); spin(ringAv, 30)
    local avBig = new("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(88, 88),
        BackgroundColor3 = C.panel2, BorderSizePixel = 0, Image = "", ZIndex = 8,
    }, pc)
    round(avBig)
    bindAvatar(avBig)
    lbl(pc, { Position = UDim2.fromOffset(0, 110), Size = UDim2.new(1, 0, 0, 24), Text = ROBLOX_USER, Font = Enum.Font.GothamBlack, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
    lbl(pc, { Position = UDim2.fromOffset(0, 136), Size = UDim2.new(1, 0, 0, 20), Text = "صاحب السكربت  •  حساب روبلوكس", TextSize = 11, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })

    local function accountRow(order, code, grad, title, user)
        local r = new("Frame", { Size = UDim2.new(1, -6, 0, 56), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = order, BorderSizePixel = 0, ZIndex = 6 }, info)
        corner(r, 12)
        local st = stroke(r, C.panel2, 1, 0)
        hover(r, st)
        local ib = new("Frame", { Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, r)
        corner(ib, 10)
        new("UIGradient", { Color = grad, Rotation = 45 }, ib)
        lbl(ib, { Size = UDim2.fromScale(1, 1), Text = code, TextSize = 13, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 })
        lbl(r, { Position = UDim2.fromOffset(58, 6), Size = UDim2.new(1, -150, 0, 18), Text = title, TextSize = 11, TextColor3 = C.dim, ZIndex = 7 })
        lbl(r, { Position = UDim2.fromOffset(58, 24), Size = UDim2.new(1, -150, 0, 24), Text = user, Font = Enum.Font.GothamBlack, TextSize = 16, ZIndex = 7 })
        local cb = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(66, 30), BackgroundColor3 = C.gold,
            Text = "نسخ", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = RGB(60, 30, 130), AutoButtonColor = false, ZIndex = 8,
        }, r)
        corner(cb, 9)
        cb.MouseEnter:Connect(function() tween(cb, 0.15, { BackgroundTransparency = 0.25 }) end)
        cb.MouseLeave:Connect(function() tween(cb, 0.15, { BackgroundTransparency = 0 }) end)
        cb.MouseButton1Click:Connect(function()
            local ok = clip and pcall(clip, user)
            notify(ok and "تم النسخ" or "الحساب", ok and user or ("الحساب: " .. user), C.good)
        end)
    end
    accountRow(2, "TT", ColorSequence.new(RGB(255, 70, 140), RGB(40, 220, 255)), "حساب تيك توك", TIKTOK_USER)
    accountRow(3, "RB", ColorSequence.new(RGB(255, 120, 90), RGB(255, 80, 150)), "حساب روبلوكس", ROBLOX_USER)

    local function infoCard(order, head, body)
        local f = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, LayoutOrder = order, BorderSizePixel = 0, ZIndex = 6 }, info)
        corner(f, 12)
        stroke(f, C.panel2, 1, 0)
        new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
        new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
        lbl(f, { Size = UDim2.new(1, 0, 0, 20), Text = head, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.gold, LayoutOrder = 1, ZIndex = 7 })
        lbl(f, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = body, TextSize = 11, TextColor3 = C.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 7 })
    end
    infoCard(4, "عن السكربت", "ZXCV v6.0 — النسخة الخرافية.\nافتح أو أخفِ القائمة بزر RightShift أو بزر الدرع العائم.")
    infoCard(5, "كيف يعمل", "كل شيء يعمل على جهازك أنت فقط: يوقف الحركات العنيفة، ويقطع الوصلات الغريبة، ويلغي تصادم اللاعبين، ويخفي القاذف والمضايق.")
    infoCard(6, "جديد في v6.0", "سجن الهاوية: أي مضايق أو قاذف ينرمي تحت الأرض عندك ويتثبّت هناك. كشف أقوى للحركة الترددية واللصق والمتابعة، حارس أنيميشن، وزر سجن يدوي بتبويب اللاعبين.")
    infoCard(7, "آمن بالتصميم", "لا يرسل Remotes ولا يعمل Hooks ولا يزوّر شيئًا. الأشياء التي يتحكم بها السيرفر بالكامل لا يمكن منعها من جهازك.")
    infoCard(8, "نصيحة", "إذا أثّر الدرع على ميزات اللعبة (قواذف، نقل، مشاهدة)، اختر وضع \"مرن\" أو أطفئ الخيار المناسب.")

    selectTab("الرئيسية")
end

---------------------------------------------------------------------
-- Status / window control / confirm dialog / floating button
---------------------------------------------------------------------
local OK_GRAD = ColorSequence.new(RGB(30, 190, 130), RGB(44, 220, 255))
local OFF_GRAD = ColorSequence.new(RGB(235, 62, 104), RGB(255, 140, 90))

refreshStatus = function(silent)
    if not UI.pillText then return end
    local on = S.Master
    local col = on and C.good or C.bad
    UI.pillText.Text = on and "محمي" or "معطّل"
    tween(UI.pillText, 0.3, { TextColor3 = col })
    tween(UI.pillStroke, 0.3, { Color = col })
    tween(UI.pillDot, 0.3, { BackgroundColor3 = col })
    UI.masterText.Text = on and "الدرع يعمل  •  اضغط للإيقاف" or "الدرع متوقف  •  اضغط للتشغيل"
    UI.masterGrad.Color = on and OK_GRAD or OFF_GRAD
    if UI.renderers.Master then UI.renderers.Master(true) end
    applyTrip()
    UI.orbState = nil
    paintOrb()
    if not silent then
        notify(on and "الدرع يعمل" or "الدرع متوقف", on and "كل الحمايات المفعّلة تعمل الآن." or "أنت لست محميًا الآن!", col)
    end
end

local firstOpen = true
setOpen = function(v)
    if not Root or v == isOpen then return end
    isOpen = v
    if v then
        Root.Visible = true
        rootScale.Scale = 0.5
        Root.Rotation = firstOpen and -8 or -3
        tween(rootScale, 0.75, { Scale = 1 }, Enum.EasingStyle.Back)
        tween(Root, 0.75, { Rotation = 0 }, Enum.EasingStyle.Back)
        tween(Main, 0.4, { GroupTransparency = 0 })
        for i, g in ipairs(UI.glows) do tween(g, 0.7, { BackgroundTransparency = UI.glowTr[i] }) end
        task.spawn(function()
            task.wait(0.05)
            local cx = Root.AbsolutePosition.X + Root.AbsoluteSize.X / 2
            local cy = Root.AbsolutePosition.Y + Root.AbsoluteSize.Y / 2
            shockwave(gui, cx, cy, C.accent2, 640, 4, 9)
            task.delay(0.12, function() shockwave(gui, cx, cy, C.gold, 640, 3, 9) end)
            task.delay(0.24, function() shockwave(gui, cx, cy, C.accent, 640, 2, 9) end)
            sparkBurst(gui, cx, cy, firstOpen and 40 or 18, 300, 9)
            if firstOpen then edgeFlash(C.accent2) end
            firstOpen = false
        end)
    else
        tween(rootScale, 0.35, { Scale = 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(Root, 0.35, { Rotation = 5 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(Main, 0.28, { GroupTransparency = 1 })
        for _, g in ipairs(UI.glows) do tween(g, 0.25, { BackgroundTransparency = 1 }) end
        task.delay(0.38, function() if not isOpen and Root then Root.Visible = false end end)
    end
end

local function unload()
    pcall(function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for _, set in pairs(partsOf) do
            for part in pairs(set) do pcall(function() part.LocalTransparencyModifier = 0 end) end
        end
        for p in pairs(ghosted) do
            local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer end) end
        end
        if hum and hum.Parent then
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            end)
        end
        gui:Destroy()
    end)
    env.__ZXCVUnload = nil
end
env.__ZXCVUnload = unload

askClose = function()
    if UI.confirm then return end
    local dim = new("TextButton", {
        Name = "ConfirmDim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(30, 20, 80), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 300,
    }, gui)
    UI.confirm = dim
    tween(dim, 0.3, { BackgroundTransparency = 0.55 })

    local box = new("CanvasGroup", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(310, 156),
        BackgroundColor3 = Color3.new(1, 1, 1), GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 301,
    }, dim)
    corner(box, 16)
    glowStroke(box, 2.5, 120)
    local bs = new("UIScale", { Scale = 0.6 }, box)
    new("UIGradient", { Color = ColorSequence.new(RGB(96, 84, 214), RGB(168, 98, 240)), Rotation = 60 }, box)

    lbl(box, { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 28), Text = "إغلاق ZXCV؟", Font = Enum.Font.GothamBlack, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 302 })
    lbl(box, { Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -32, 0, 36), Text = "ستتوقف الحماية وتُحذف الواجهة بالكامل.", TextSize = 12, TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 302 })

    local function dlgBtn(text, col, xScale, xOff, tcol, fn)
        local b = new("TextButton", {
            Position = UDim2.new(xScale, xOff, 1, -16), AnchorPoint = Vector2.new(0, 1), Size = UDim2.new(0.5, -22, 0, 40),
            BackgroundColor3 = col, Text = text, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = tcol or Color3.new(1, 1, 1),
            AutoButtonColor = false, ZIndex = 303,
        }, box)
        corner(b, 10)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.25 }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0 }) end)
        b.MouseButton1Click:Connect(fn)
    end

    local function dismiss(after)
        tween(bs, 0.25, { Scale = 0.7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(box, 0.25, { GroupTransparency = 1 })
        tween(dim, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.28, function()
            if dim.Parent then dim:Destroy() end
            UI.confirm = nil
            if after then after() end
        end)
    end

    dlgBtn("إغلاق", C.bad, 0, 16, nil, function()
        dismiss(function()
            setOpen(false)
            if UI.float then
                tween(UI.floatScale, 0.4, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            end
            task.delay(0.5, unload)
        end)
    end)
    dlgBtn("لا", C.gold, 0.5, 6, RGB(60, 30, 130), function() dismiss() end)

    tween(box, 0.3, { GroupTransparency = 0 })
    tween(bs, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function buildFloat()
    local f = new("TextButton", {
        Name = "Float", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 38, 0.5, 0), Size = UDim2.fromOffset(52, 52),
        BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false, ZIndex = 40, Visible = false,
    }, gui)
    round(f)
    new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2), Rotation = 45 }, f)
    glowStroke(f, 2.5, 160)
    UI.float = f
    UI.floatScale = new("UIScale", { Scale = 0 }, f)
    local fo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(78, 78), BackgroundTransparency = 1, ZIndex = 42 }, f)
    spin(fo, 120)
    for k = 0, 2 do
        local a = math.rad(k * 120)
        local dd = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * 39, 0.5, -math.cos(a) * 39),
            Size = UDim2.fromOffset(7, 7), Rotation = 45, BackgroundColor3 = (k == 0) and C.gold or Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 43,
        }, fo)
        loop(dd, 0.5 + k * 0.1, { Size = UDim2.fromOffset(10, 10) })
    end
    lbl(f, { Size = UDim2.fromScale(1, 1), Text = "Z", TextSize = 24, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 41 })

    task.spawn(function()
        while f.Parent and gui.Parent do
            local ring = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(52, 52),
                BackgroundTransparency = 1, ZIndex = 39,
            }, f)
            round(ring)
            local rs = stroke(ring, C.gold, 2.5, 0.05)
            tween(ring, 1.4, { Size = UDim2.fromOffset(96, 96) }, Enum.EasingStyle.Quad)
            tween(rs, 1.4, { Transparency = 1 })
            task.delay(1.45, function() ring:Destroy() end)
            task.wait(2.2)
        end
    end)

    local dragging, moved, dStart, fStart = false, false, nil, nil
    f.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, dStart, fStart = true, false, i.Position, f.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved then setOpen(not isOpen) end
                end
            end)
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            if d.Magnitude > 6 then moved = true end
            if moved then
                f.Position = UDim2.new(fStart.X.Scale, fStart.X.Offset + d.X, fStart.Y.Scale, fStart.Y.Offset + d.Y)
            end
        end
    end)
    f.MouseEnter:Connect(function() tween(UI.floatScale, 0.2, { Scale = 1.12 }, Enum.EasingStyle.Back) end)
    f.MouseLeave:Connect(function() tween(UI.floatScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back) end)
end

---------------------------------------------------------------------
-- LIVE UI UPDATES
---------------------------------------------------------------------
local fpsAcc, fpsN, uiT = 0, 0, 0
bind(RunService.Heartbeat, function(dt)
    fpsAcc += dt; fpsN += 1; uiT += dt
    if uiT < 0.25 or not UI.sBlocked then return end
    local fps = math.floor(fpsN / math.max(fpsAcc, 1e-3) + 0.5)
    fpsAcc, fpsN, uiT = 0, 0, 0
    local up = math.floor(os.clock() - stats.start)
    local upS = string.format("%02d:%02d", math.floor(up / 60) % 100, up % 60)
    UI.sBlocked.Text = tostring(stats.blocked)
    UI.sideBlocked.Text = tostring(stats.blocked)
    if stats.blocked ~= UI._lb then
        UI._lb = stats.blocked
        for _, lab in ipairs({ UI.sBlocked, UI.sideBlocked }) do
            local us = lab:FindFirstChild("Pop") or new("UIScale", { Name = "Pop" }, lab)
            us.Scale = 1.4
            tween(us, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    UI.sUptime.Text = upS
    UI.sideUptime.Text = "مدة التشغيل " .. upS
    UI.sFps.Text = tostring(fps)
    UI.fps.Text = fps .. " FPS"
    UI.sFps.TextColor3 = (fps >= 50 and C.good) or (fps >= 30 and C.warn) or C.bad
    paintOrb()
end)

bind(RunService.RenderStepped, function()
    if not (isOpen and UI.radarDots and UI.makeDot) then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local near = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            local d = UI.radarDots[p] or UI.makeDot(p)
            if r and hrp and hrp.Parent then
                local v = r.Position - hrp.Position
                local lv = cam.CFrame:VectorToObjectSpace(v)
                local range = 80
                local nx, ny = lv.X / range, lv.Z / range
                local mag = math.sqrt(nx * nx + ny * ny)
                if mag > 1 then nx, ny = nx / mag, ny / mag end
                d.Position = UDim2.new(0.5, nx * (UI.RADIUS - 4), 0.5, ny * (UI.RADIUS - 4))
                local threat = (bangT[p] or 0) > 0.4 or r.AssemblyLinearVelocity.Magnitude > T.FlingerVel * 0.8 or (ghostUntil[p] and ghostUntil[p] > os.clock())
                d.BackgroundColor3 = threat and C.bad or (v.Magnitude < 15 and C.warn or C.accent2)
                d.Visible = true
                if v.Magnitude < 60 then near += 1 end
            else
                d.Visible = false
            end
        end
    end
    UI.sNear.Text = tostring(near)
end)

bind(UserInputService.InputBegan, function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then setOpen(not isOpen) end
end)

---------------------------------------------------------------------
-- STARTUP
---------------------------------------------------------------------
task.spawn(function()
    buildMain()
    buildFloat()
    refreshStatus(true)
    addLog("System", "تم تشغيل ZXCV", C.good)
    UI.float.Visible = true
    tween(UI.floatScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
    setOpen(true)
    notify("ZXCV", "الحماية تعمل  •  RightShift لإخفاء القائمة  •  P للطوارئ", C.good)
end)
