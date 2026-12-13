--[[
    LEGENDARY MENU  |  Black & White  v3
    Developer: SJJ_ATRpzx
    اضغط أي مربع: يتحمّل سكربته وتختفي هذه القائمة.
]]

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local lp           = Players.LocalPlayer

local DEV_NAME    = "SJJ_ATRpzx"
local URL_BOUNTY  = "https://raw.githubusercontent.com/sohwmwkb-cpu/Storm-Hub/refs/heads/main/StormHub_V7%20(6).lua"
local URL_PROTECT = "https://raw.githubusercontent.com/sohwmwkb-cpu/Storm-Hub/refs/heads/main/ZXCV%20(1).lua"

------------------------------------------------------------------
-- أدوات
------------------------------------------------------------------
local C = {
    black = Color3.fromRGB(4, 4, 4),
    bg    = Color3.fromRGB(10, 10, 10),
    inner = Color3.fromRGB(14, 14, 14),
    bar   = Color3.fromRGB(20, 20, 20),
    card  = Color3.fromRGB(18, 18, 18),
    line  = Color3.fromRGB(60, 60, 60),
    gray  = Color3.fromRGB(150, 150, 150),
    light = Color3.fromRGB(215, 215, 215),
    white = Color3.fromRGB(255, 255, 255),
}

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, ch in ipairs(children or {}) do ch.Parent = o end
    return o
end
local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r), Parent = o}) end
local function stroke(o, col, th, tr)
    return new("UIStroke", {Color = col, Thickness = th or 1.5, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o})
end
local function cs(...)
    local pts, a = {}, {...}
    for i, c in ipairs(a) do pts[#pts + 1] = ColorSequenceKeypoint.new((i - 1) / math.max(#a - 1, 1), c) end
    return ColorSequence.new(pts)
end
local function grad(o, seq, rot, tr)
    return new("UIGradient", {Color = seq, Rotation = rot or 0, Transparency = tr or NumberSequence.new(0), Parent = o})
end
local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")
for _, n in ipairs({"LegendaryMenuBW", "LegendaryMenuBW2", "LegendaryMenuBW3"}) do
    local o = parent:FindFirstChild(n)
    if o then o:Destroy() end
end

local gui = new("ScreenGui", {
    Name = "LegendaryMenuBW3", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 998, Parent = parent,
})

local spinners = {}
local spinConn = RunService.RenderStepped:Connect(function(dt)
    for g, sp in pairs(spinners) do
        if g.Parent then g.Rotation = (g.Rotation + sp * dt) % 360 else spinners[g] = nil end
    end
end)
local function spin(g, s) spinners[g] = s end
local function wGrad(o, speed)
    local g = grad(o, cs(C.white, C.gray, C.white, C.line, C.white), 0)
    spin(g, speed or 90)
    return g
end

-- إطار داخلي رفيع (يعطي مظهر الإطار المزدوج)؛ نصف قطره = الخارجي - الإزاحة
local function innerFrame(p, inset, radius, col, th, tr, z)
    local f = new("Frame", {
        Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
        BackgroundTransparency = 1, ZIndex = z or 2, Parent = p,
    })
    corner(f, radius)
    stroke(f, col, th, tr)
    return f
end

-- معيّن زخرفي على الحافة
local function diamond(p, x, y, size, z)
    local d = new("Frame", {
        AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(x[1], x[2], y[1], y[2]), Size = UDim2.fromOffset(size, size),
        Rotation = 45, BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = z or 9, Parent = p,
    })
    stroke(d, C.black, 1.5)
    return d
end

------------------------------------------------------------------
-- النافذة (الحجم الأصلي)
------------------------------------------------------------------
local W, H, BAR, R = 500, 310, 48, 22
local main = new("Frame", {
    Name = "Main", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
    BackgroundColor3 = Color3.new(1, 1, 1), Parent = gui,
})
corner(main, R)
spin(grad(main, cs(Color3.fromRGB(22, 22, 22), C.black, Color3.fromRGB(14, 14, 14)), 60), 8)
wGrad(stroke(main, C.white, 3), 80)
innerFrame(main, 6, R - 6, C.white, 1, 0.78, 2)

local scale = new("UIScale", {Scale = 0.5, Parent = main})
local function fit()
    local cam = workspace.CurrentCamera
    if not cam then return 1 end
    local v = cam.ViewportSize
    return math.clamp(math.min(v.X / 580, v.Y / 380), 0.6, 1.15)
end

-- نجوم صغيرة (بعيدة عن الزوايا)
for i = 1, 22 do
    local s = math.random(2, 4)
    local d = new("Frame", {
        Size = UDim2.fromOffset(s, s), Rotation = 45, BackgroundColor3 = (i % 3 == 0) and C.white or C.gray,
        BackgroundTransparency = math.random(4, 7) / 10, BorderSizePixel = 0,
        Position = UDim2.fromScale(0.07 + math.random() * 0.86, 0.1 + math.random() * 0.8), ZIndex = 1, Parent = main,
    })
    TweenService:Create(d, TweenInfo.new(math.random(25, 60) / 10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = UDim2.fromScale(0.07 + math.random() * 0.86, 0.1 + math.random() * 0.8), BackgroundTransparency = 0.95,
    }):Play()
end

-- لمعان (لا يلمس الزوايا)
local shine = new("Frame", {
    Size = UDim2.new(0, 70, 1, -R * 2), Position = UDim2.new(0, -120, 0, R), BackgroundColor3 = C.white,
    BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 2, Parent = main,
})
grad(shine, cs(C.white, C.white), 0, NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.5, 0), NumberSequenceKeypoint.new(1, 1),
}))
task.spawn(function()
    while gui.Parent do
        task.wait(3.5)
        shine.Position = UDim2.new(0, -120, 0, R)
        tween(shine, 1.4, {Position = UDim2.new(1, 40, 0, R)}, Enum.EasingStyle.Sine)
    end
end)

------------------------------------------------------------------
-- الرأس: زوايا علوية مستديرة مطابقة للنافذة تماماً
------------------------------------------------------------------
local top = new("Frame", {Size = UDim2.new(1, 0, 0, BAR), BackgroundColor3 = C.bar, ZIndex = 5, Parent = main})
corner(top, R)
-- حشوة تُربّع الزاويتين السفليتين للرأس
new("Frame", {
    Size = UDim2.new(1, 0, 0, R), Position = UDim2.new(0, 0, 1, -R), BackgroundColor3 = C.bar, BorderSizePixel = 0, ZIndex = 5, Parent = top,
})
local topLine = new("Frame", {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 6, Parent = top})
wGrad(topLine, 100)

local avRing = new("Frame", {Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1, ZIndex = 6, Parent = top})
corner(avRing, 18)
wGrad(stroke(avRing, C.white, 2.5), 160)
local av = new("ImageLabel", {
    Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
    BackgroundColor3 = C.card, Image = "", ZIndex = 7, Parent = avRing,
})
corner(av, 14)
task.spawn(function()
    local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(DEV_NAME) end)
    if ok and id then
        local ok2, img = pcall(function()
            return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        av.Image = (ok2 and img) or ("rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150")
    end
end)

local title = new("TextLabel", {
    Size = UDim2.new(1, -150, 0, 22), Position = UDim2.fromOffset(58, 6), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.white,
    Text = "LEGENDARY MENU", ZIndex = 6, Parent = top,
})
local tg = grad(title, cs(C.gray, C.white, C.gray), 0)
tg.Offset = Vector2.new(-1, 0)
TweenService:Create(tg, TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Offset = Vector2.new(1, 0)}):Play()
new("TextLabel", {
    Size = UDim2.new(1, -150, 0, 14), Position = UDim2.fromOffset(59, 28), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.gray,
    Text = "by " .. DEV_NAME, ZIndex = 6, Parent = top,
})

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -14, .5, -1),
    BackgroundColor3 = C.card, Text = "X", Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = C.white,
    AutoButtonColor = false, ZIndex = 8, Parent = top,
})
corner(closeBtn, 14)
stroke(closeBtn, C.white, 1.5)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, .15, {BackgroundColor3 = C.white, TextColor3 = C.black}) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, .15, {BackgroundColor3 = C.card, TextColor3 = C.white}) end)

-- سحب
do
    local dragging, sIn, sPos
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, sIn, sPos = true, i.Position, main.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - sIn
            main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

------------------------------------------------------------------
-- المحتوى
------------------------------------------------------------------
local content = new("Frame", {
    Size = UDim2.new(1, -36, 1, -BAR - 42), Position = UDim2.fromOffset(18, BAR + 14), BackgroundTransparency = 1, ZIndex = 3, Parent = main,
})
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center, Parent = content,
})

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -10), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.gray, ZIndex = 4,
    Text = "اضغط على المربع لتشغيل السكربت", Parent = main,
})

local function closeMenu()
    spinConn:Disconnect()
    tween(scale, .35, {Scale = 0.01}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(.4, function() gui:Destroy() end)
end

------------------------------------------------------------------
-- أيقونات مرسومة
------------------------------------------------------------------
local function box(p, x, y, w, h, col, rot, z, r)
    local f = new("Frame", {
        AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = col, BorderSizePixel = 0, Rotation = rot or 0, ZIndex = z or 7, Parent = p,
    })
    if r then corner(f, r) end
    return f
end

local function iconTarget(p)
    local function ringF(size, th)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(32, 32), Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1, ZIndex = 7, Parent = p,
        })
        corner(f, size / 2)
        stroke(f, C.white, th)
    end
    ringF(50, 3)
    ringF(32, 2.5)
    box(p, 32, 32, 12, 12, C.white, 0, 7, 6)
    for _, d in ipairs({{32, 3, 3, 10}, {32, 61, 3, 10}, {3, 32, 10, 3}, {61, 32, 10, 3}}) do
        box(p, d[1], d[2], d[3], d[4], C.white, 0, 7)
    end
end

local function iconShield(p)
    box(p, 32, 24, 44, 30, C.white, 0, 7, 8)
    box(p, 32, 36, 31, 31, C.white, 45, 7, 4)
    box(p, 32, 25, 34, 22, C.inner, 0, 8, 6)
    box(p, 32, 36, 22, 22, C.inner, 45, 8, 3)
    box(p, 32, 31, 11, 11, C.white, 45, 9, 2)
end

------------------------------------------------------------------
-- المربعات: زوايا موحّدة + إطار مزدوج + زر بيضاوي
------------------------------------------------------------------
local CR = 18 -- نصف قطر زاوية المربع

local function makeCard(drawIcon, name, sub, url)
    local card = new("TextButton", {
        Size = UDim2.new(.5, -8, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false,
        ZIndex = 4, Parent = content,
    })
    corner(card, CR)
    grad(card, cs(Color3.fromRGB(30, 30, 30), Color3.fromRGB(8, 8, 8)), 90)
    local cst = stroke(card, C.white, 2.5)
    wGrad(cst, 110)
    innerFrame(card, 5, CR - 5, C.white, 1, 0.8, 5)
    diamond(card, {.5, 0}, {0, 0}, 9, 9)
    diamond(card, {.5, 0}, {1, 0}, 9, 9)
    local cScale = new("UIScale", {Scale = 1, Parent = card})

    local halo = new("Frame", {
        Size = UDim2.fromOffset(84, 84), AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 14),
        BackgroundColor3 = C.white, BackgroundTransparency = 0.9, ZIndex = 5, Parent = card,
    })
    corner(halo, 42)
    TweenService:Create(halo, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Size = UDim2.fromOffset(98, 98), BackgroundTransparency = 0.96}):Play()
    local ring = new("Frame", {
        Size = UDim2.fromOffset(84, 84), AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 14),
        BackgroundTransparency = 1, ZIndex = 6, Parent = card,
    })
    corner(ring, 42)
    spin(grad(stroke(ring, C.white, 3), cs(C.white, C.white), 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.5, 0), NumberSequenceKeypoint.new(.6, 1), NumberSequenceKeypoint.new(1, 1),
    })), 200)

    local iconHolder = new("Frame", {
        Size = UDim2.fromOffset(64, 64), AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 24),
        BackgroundTransparency = 1, ZIndex = 7, Parent = card,
    })
    drawIcon(iconHolder)

    local t = new("TextLabel", {
        Size = UDim2.new(1, -12, 0, 28), Position = UDim2.fromOffset(6, 106), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = C.white, Text = name, ZIndex = 6, Parent = card,
    })
    grad(t, cs(C.light, C.white, C.light), 0)
    new("TextLabel", {
        Size = UDim2.new(1, -12, 0, 14), Position = UDim2.fromOffset(6, 134), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.gray, Text = sub, ZIndex = 6, Parent = card,
    })
    local status = new("TextLabel", {
        Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 150), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.light, Text = "", TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6, Parent = card,
    })

    -- زر بيضاوي (نصف قطره = نصف ارتفاعه)
    local btn = new("Frame", {
        Size = UDim2.new(1, -28, 0, 34), AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -14),
        BackgroundColor3 = C.white, ZIndex = 7, Parent = card,
    })
    corner(btn, 17)
    local btnTxt = new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 14,
        TextColor3 = C.black, Text = "تشغيل", ZIndex = 8, Parent = btn,
    })

    card.MouseEnter:Connect(function() tween(cScale, .2, {Scale = 1.04}, Enum.EasingStyle.Back) end)
    card.MouseLeave:Connect(function() tween(cScale, .2, {Scale = 1}, Enum.EasingStyle.Back) end)

    local busy = false
    card.Activated:Connect(function()
        if busy then return end
        busy = true
        btnTxt.Text = "جاري التحميل..."
        status.Text = "يتم جلب السكربت"
        tween(cScale, .12, {Scale = .96})
        task.delay(.12, function() tween(cScale, .3, {Scale = 1}, Enum.EasingStyle.Back) end)
        task.spawn(function()
            local ok, err = pcall(function()
                local fn = loadstring(game:HttpGet(url))
                if not fn then error("loadstring غير مدعوم") end
                fn()
            end)
            if ok then
                status.Text = "تم التشغيل"
                btnTxt.Text = "تم"
                task.wait(.35)
                closeMenu()
            else
                busy = false
                status.Text = "فشل: " .. tostring(err):sub(1, 38)
                btnTxt.Text = "إعادة المحاولة"
                warn("[LegendaryMenu] " .. name .. ": " .. tostring(err))
            end
        end)
    end)
end

makeCard(iconTarget, "باونتي", "Storm Hub V7", URL_BOUNTY)
makeCard(iconShield, "حماية", "ZXCV v6", URL_PROTECT)

------------------------------------------------------------------
-- تأكيد الإغلاق
------------------------------------------------------------------
local confirm = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35,
    Visible = false, ZIndex = 30, Parent = main,
})
corner(confirm, R)
local dlg = new("Frame", {
    Size = UDim2.fromOffset(260, 124), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
    BackgroundColor3 = C.bg, ZIndex = 31, Parent = confirm,
})
corner(dlg, 16)
wGrad(stroke(dlg, C.white, 2), 100)
innerFrame(dlg, 5, 11, C.white, 1, 0.8, 32)
new("TextLabel", {
    Size = UDim2.new(1, -16, 0, 40), Position = UDim2.fromOffset(8, 12), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = C.white, Text = "هل تريد إغلاق القائمة؟", ZIndex = 33, Parent = dlg,
})
local yes = new("TextButton", {
    Size = UDim2.fromOffset(104, 38), Position = UDim2.new(.5, -112, 1, -52), BackgroundColor3 = C.white,
    Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = C.black, Text = "نعم", ZIndex = 33, Parent = dlg,
})
local no = new("TextButton", {
    Size = UDim2.fromOffset(104, 38), Position = UDim2.new(.5, 8, 1, -52), BackgroundColor3 = C.card,
    Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = C.white, Text = "لا", ZIndex = 33, Parent = dlg,
})
corner(yes, 19)
corner(no, 19); stroke(no, C.white, 2)

closeBtn.Activated:Connect(function() confirm.Visible = true end)
no.Activated:Connect(function() confirm.Visible = false end)
yes.Activated:Connect(closeMenu)

tween(scale, .6, {Scale = fit()}, Enum.EasingStyle.Back)
