-- ============================================================
--  ADMIN_SOFT1.lua v10 | Dead Rails / 99 Nights style
--  Ключ: САНТА_123 | Меню: RightCtrl / ☯
--  Вкладки: 1.ИГРОК | 2.СОФТ | 3.СЕКРЕТ | 4.DED RAILS | 5.МИР/УТИЛИТЫ
--  Фикс: Atmosphere без Enabled
-- ============================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local WS = game:GetService("Workspace")
local Rep = game:GetService("ReplicatedStorage")
local TS = game:GetService("TeleportService")
local Http = game:GetService("HttpService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

-- ЗАЩИЩЁННЫЙ РОДИТЕЛЬ ДЛЯ UI
local uiParent = PG
pcall(function()
    if gethui then
        uiParent = gethui()
    elseif syn and syn.protect_gui then
        uiParent = game:GetService("CoreGui")
    else
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then uiParent = cg end
    end
end)

for _, n in ipairs({"PasswordScreen", "SoftMenu", "SnowGui", "CrosshairGui"}) do
    local o = PG:FindFirstChild(n)
    if o then o:Destroy() end
    if uiParent and uiParent ~= PG then
        local o2 = uiParent:FindFirstChild(n)
        if o2 then o2:Destroy() end
    end
end

local oldBlur = Lighting:FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end
local blur = Instance.new("BlurEffect", Lighting)
blur.Size = 18
blur.Enabled = false

local C = {
    BG = Color3.fromRGB(0,0,0),
    PANEL = Color3.fromRGB(14,8,10),
    RDARK = Color3.fromRGB(110,15,20),
    RBTN = Color3.fromRGB(180,25,30),
    RACT = Color3.fromRGB(240,50,55),
    W = Color3.fromRGB(255,255,255),
}

local origLight = {
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    ClockTime = Lighting.ClockTime,
}

-- СОХРАНЕНИЕ ЭФФЕКТОВ (Atmosphere отдельно!)
local origEffects = {}
local origAtmo = {}
for _, d in ipairs(Lighting:GetDescendants()) do
    if d ~= blur then
        if d:IsA("BlurEffect") or d:IsA("ColorCorrectionEffect")
            or d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect") then
            origEffects[d] = d.Enabled
        elseif d:IsA("Atmosphere") then
            origAtmo[d] = {
                Density = d.Density,
                Offset = d.Offset,
                Glare = d.Glare,
                Haze = d.Haze,
                Color = d.Color,
                Decay = d.Decay
            }
        end
    end
end

-- СНЕГ (70 белых точек)
local snow = Instance.new("ScreenGui")
snow.Name = "SnowGui"; snow.ResetOnSpawn = false
snow.IgnoreGuiInset = true; snow.DisplayOrder = 0
snow.Parent = uiParent

local flakes = {}
for i = 1, 70 do
    local f = Instance.new("Frame", snow)
    local s = math.random(2,4)
    f.Size = UDim2.new(0,s,0,s); f.BackgroundColor3 = C.W
    f.BorderSizePixel = 0; f.BackgroundTransparency = math.random(20,50)/100
    f.Position = UDim2.new(math.random(),0,-0.05,0)
    Instance.new("UICorner", f).CornerRadius = UDim.new(1,0)
    flakes[i] = {f=f, v=math.random(50,110)/100, dx=math.random(-15,15)/100}
end
RS.RenderStepped:Connect(function(dt)
    for _, s in ipairs(flakes) do
        local p = s.f.Position
        local y = p.Y.Scale + s.v*dt
        local x = p.X.Scale + s.dx*dt
        if y > 1.05 then y = -0.05; x = math.random() end
        if x > 1.05 then x = 0 elseif x < -0.05 then x = 1 end
        s.f.Position = UDim2.new(x,0,y,0)
    end
end)

local keyOK = _G.__softKeyOK == true
local mGui, mFrame, fBtn, gearP, infoB, gearBtn
local isOpen = false
local ps, pf, tb, il
local openM, closeM

local function drag(fr, h)
    local t = h or fr
    local dn, di, ds, sp
    t.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dn = true; ds = i.Position; sp = fr.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dn = false end
            end)
        end
    end)
    t.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            di = i
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if i == di and dn then
            local d = i.Position - ds
            fr.Position = UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y)
        end
    end)
end

-- ОКНО КЛЮЧА
local function showPass()
    if keyOK then return end
    if ps and ps.Parent then return end
    blur.Enabled = true

    ps = Instance.new("ScreenGui")
    ps.Name = "PasswordScreen"
    ps.ResetOnSpawn = false
    ps.DisplayOrder = 999
    ps.IgnoreGuiInset = true
    ps.Parent = uiParent

    pf = Instance.new("Frame", ps)
    pf.AnchorPoint = Vector2.new(0.5,0.5)
    pf.Position = UDim2.new(0.5,0,0.5,0)
    pf.Size = UDim2.new(0,250,0,120)
    pf.BackgroundColor3 = C.PANEL
    pf.BorderSizePixel = 0
    Instance.new("UICorner", pf).CornerRadius = UDim.new(0,12)
    local pst = Instance.new("UIStroke", pf)
    pst.Color = C.W; pst.Thickness = 1.5

    local tl = Instance.new("TextLabel", pf)
    tl.Size = UDim2.new(1,0,0,34); tl.BackgroundTransparency = 1
    tl.Text = "Введите ключ:"
    tl.Font = Enum.Font.SourceSansBold; tl.TextSize = 20; tl.TextColor3 = C.W

    tb = Instance.new("TextBox", pf)
    tb.Size = UDim2.new(1,-20,0,34); tb.Position = UDim2.new(0,10,0,42)
    tb.PlaceholderText = "САНТА_123"; tb.Text = ""; tb.ClearTextOnFocus = false
    tb.BackgroundColor3 = C.RDARK; tb.BorderSizePixel = 0; tb.TextColor3 = C.W
    tb.Font = Enum.Font.SourceSans; tb.TextSize = 18
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0,8)

    il = Instance.new("TextLabel", pf)
    il.Size = UDim2.new(1,0,0,26); il.Position = UDim2.new(0,0,1,-28)
    il.BackgroundTransparency = 1; il.Text = ""
    il.TextColor3 = C.RACT; il.TextSize = 13
    il.Font = Enum.Font.SourceSansItalic

    tb.FocusLost:Connect(function(ep)
        if not ep then return end
        if tb.Text:lower() == "санта_123" then
            keyOK = true
            _G.__softKeyOK = true
            blur.Enabled = false
            if ps then ps:Destroy(); ps = nil end
            openM()
            if _G.selectSoftTab then _G.selectSoftTab("player") end
        else
            il.Text = "Неверный ключ!"
            task.wait(1.2)
            if il then il.Text = "" end
            if tb then tb.Text = "" end
        end
    end)
end

-- ГЛАВНОЕ МЕНЮ
mGui = Instance.new("ScreenGui")
mGui.Name = "SoftMenu"
mGui.ResetOnSpawn = false
mGui.DisplayOrder = 50
mGui.Enabled = false
mGui.Parent = uiParent

mFrame = Instance.new("Frame", mGui)
mFrame.Size = UDim2.new(0,310,0,360)
mFrame.Position = UDim2.new(0,12,0,35)
mFrame.BackgroundColor3 = C.BG
mFrame.BorderSizePixel = 0
mFrame.Active = true
Instance.new("UICorner", mFrame).CornerRadius = UDim.new(0,12)
local mst = Instance.new("UIStroke", mFrame)
mst.Color = C.W; mst.Thickness = 1.5

local top = Instance.new("Frame", mFrame)
top.Size = UDim2.new(1,0,0,30)
top.BackgroundColor3 = C.RDARK
top.BorderSizePixel = 0
Instance.new("UICorner", top).CornerRadius = UDim.new(0,12)
drag(mFrame, top)

local title = Instance.new("TextLabel", top)
title.Size = UDim2.new(1,-70,1,0); title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1; title.Text = "SOFT MENU"
title.Font = Enum.Font.SourceSansBold; title.TextSize = 15; title.TextColor3 = C.W
title.TextXAlignment = Enum.TextXAlignment.Left

gearBtn = Instance.new("TextButton", top)
gearBtn.Size = UDim2.new(0,22,0,22); gearBtn.Position = UDim2.new(1,-50,0,4)
gearBtn.BackgroundColor3 = C.RBTN; gearBtn.BorderSizePixel = 0; gearBtn.Text = "⚙"
gearBtn.Font = Enum.Font.SourceSansBold; gearBtn.TextSize = 14; gearBtn.TextColor3 = C.W
Instance.new("UICorner", gearBtn).CornerRadius = UDim.new(0,6)

local clBtn = Instance.new("TextButton", top)
clBtn.Size = UDim2.new(0,22,0,22); clBtn.Position = UDim2.new(1,-25,0,4)
clBtn.BackgroundColor3 = C.RACT; clBtn.BorderSizePixel = 0; clBtn.Text = "✕"
clBtn.Font = Enum.Font.SourceSansBold; clBtn.TextSize = 13; clBtn.TextColor3 = C.W
Instance.new("UICorner", clBtn).CornerRadius = UDim.new(0,6)

-- ИКОНКА ☯
fBtn = Instance.new("TextButton", mGui)
fBtn.Size = UDim2.new(0,38,0,38)
fBtn.Position = UDim2.new(0,10,0.5,-19)
fBtn.BackgroundColor3 = C.RBTN
fBtn.BorderSizePixel = 0
fBtn.Text = "☯"
fBtn.Font = Enum.Font.SourceSansBold
fBtn.TextSize = 22
fBtn.TextColor3 = C.W
fBtn.Visible = false
fBtn.Active = true
Instance.new("UICorner", fBtn).CornerRadius = UDim.new(0,8)
local fst = Instance.new("UIStroke", fBtn)
fst.Color = C.W; fst.Thickness = 1.5
drag(fBtn)

openM = function()
    if not mGui then return end
    mGui.Enabled = true
    mFrame.Visible = true
    fBtn.Visible = false
    isOpen = true
end

closeM = function()
    if not mGui then return end
    mFrame.Visible = false
    if gearP then gearP.Visible = false end
    fBtn.Visible = true
    isOpen = false
end

clBtn.MouseButton1Click:Connect(function() closeM() end)
fBtn.MouseButton1Click:Connect(function()
    if not keyOK then
        showPass()
    else
        openM()
    end
end)

local SW = 94
local side = Instance.new("Frame", mFrame)
side.Size = UDim2.new(0,SW,1,-30)
side.Position = UDim2.new(0,0,0,30)
side.BackgroundColor3 = C.PANEL
side.BorderSizePixel = 0
side.ZIndex = 3

local cont = Instance.new("Frame", mFrame)
cont.Size = UDim2.new(1,-SW,1,-30)
cont.Position = UDim2.new(0,SW,0,30)
cont.BackgroundColor3 = C.BG
cont.BorderSizePixel = 0
cont.ClipsDescendants = true
cont.ZIndex = 2

local tabs = {}
local function selTab(id)
    _G.selectSoftTab = selTab
    for _, t in ipairs(tabs) do
        local on = (t.id == id)
        t.panel.Visible = on
        t.btn.BackgroundColor3 = on and C.RDARK or C.PANEL
        local ul = t.btn:FindFirstChild("UL")
        if ul then ul.BackgroundTransparency = on and 0 or 0.7 end
    end
end
_G.selectSoftTab = selTab

local function addTab(id, emoji, label)
    local idx = #tabs
    local btn = Instance.new("TextButton", side)
    btn.Size = UDim2.new(1,0,0,64)
    btn.Position = UDim2.new(0,0,0,idx*64+2)
    btn.BackgroundColor3 = C.PANEL
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.ZIndex = 4
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)

    local ic = Instance.new("TextLabel", btn)
    ic.Size = UDim2.new(1,0,0,32)
    ic.Position = UDim2.new(0,0,0,3)
    ic.BackgroundTransparency = 1
    ic.Text = emoji
    ic.Font = Enum.Font.SourceSansBold
    ic.TextSize = 22
    ic.TextColor3 = C.W
    ic.ZIndex = 5

    local lb = Instance.new("TextLabel", btn)
    lb.Size = UDim2.new(1,-4,0,20)
    lb.Position = UDim2.new(0,2,0,38)
    lb.BackgroundTransparency = 1
    lb.Text = label
    lb.Font = Enum.Font.SourceSansBold
    lb.TextSize = 8
    lb.TextColor3 = C.W
    lb.ZIndex = 5

    local ul = Instance.new("Frame", btn)
    ul.Name = "UL"
    ul.Size = UDim2.new(0.8,0,0,2)
    ul.Position = UDim2.new(0.1,0,1,-3)
    ul.BackgroundColor3 = C.W
    ul.BorderSizePixel = 0
    ul.BackgroundTransparency = 0.7
    ul.ZIndex = 5

    local panel = Instance.new("Frame", cont)
    panel.Size = UDim2.new(1,0,1,0)
    panel.BackgroundTransparency = 1
    panel.Visible = false
    panel.ZIndex = 3

    table.insert(tabs, {id=id, btn=btn, panel=panel})
    btn.MouseButton1Click:Connect(function() selTab(id) end)
    return panel
end

local pPlayer = addTab("player", "👤", "1. ИГРОК")
local pSoft = addTab("soft", "🎯", "2. СОФТ")
local pSecret = addTab("secret", "😈", "3. СЕКРЕТ")
local pDed = addTab("ded", "🚂", "4. DED RAILS")
local pWorld = addTab("world", "🌍", "5. МИР / УТИЛ.")

local function mkBtn(parent, text, x, y, w, h)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0,w,0,h or 22)
    b.Position = UDim2.new(0,x,0,y)
    b.BackgroundColor3 = C.RBTN
    b.BorderSizePixel = 0
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 10
    b.TextColor3 = C.W
    b.Text = text
    b.Active = true
    b.ZIndex = 4
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    local s = Instance.new("UIStroke", b)
    s.Color = C.W; s.Thickness = 1; s.Transparency = 0.3
    return b
end
local function btnOn(b, on) b.BackgroundColor3 = on and C.RACT or C.RBTN end

local st = {
    god=false, noclip=false, fly=false, invis=false, fire=false, fps=false,
    moneyFarm=false, wallbang=false, farmKill=false,
    esp=false, cross=false, aim=false, trig=false, ammo=false, hammer=false,
    dedAim=false, dedTrig=false, dedEspGold=false, dedEspSilver=false, dedEspBonds=false, dedEspEnt=false,
    fullbright=false, noWeather=false, freecam=false, unlockCam=false, antiAfk=false,
    speed=16, jump=50, flySpd=65, fov=70, antiKick=false,
    flyVel=nil, flyForce=nil, flyGyro=nil, noclipConn=nil, fireEmit=nil,
    espObjs={}, dedEspObjs={}, savedP={}, invisSaved={}, hammerCd=0,
    wallSaved={}, upH=false, dnH=false, killCd=0,
    fcOrigType=nil, fcOrigSubject=nil, fcCF=nil,
}

local function low(n) return string.lower(tostring(n)) end
local function hasAny(name, list)
    local l = low(name)
    for _, k in ipairs(list) do
        if l:find(k, 1, true) then return true end
    end
    return false
end

local function isPlayerOrChar(obj)
    local p = obj
    while p and p ~= WS do
        if p == LP or p == LP.Character then return true end
        local ok = pcall(function() return Players:GetPlayerFromCharacter(p) end)
        if ok and Players:GetPlayerFromCharacter(p) then return true end
        p = p.Parent
    end
    return false
end

-- ПОЛЁТ
local flyU = Instance.new("TextButton", mGui)
flyU.Size = UDim2.new(0,40,0,40)
flyU.Position = UDim2.new(1,-90,1,-110)
flyU.BackgroundColor3 = C.RBTN
flyU.BorderSizePixel = 0
flyU.Text = "⬆"
flyU.Font = Enum.Font.SourceSansBold
flyU.TextSize = 20
flyU.TextColor3 = C.W
flyU.Visible = false
flyU.Active = true
Instance.new("UICorner", flyU).CornerRadius = UDim.new(0,20)

local flyD = Instance.new("TextButton", mGui)
flyD.Size = UDim2.new(0,40,0,40)
flyD.Position = UDim2.new(1,-90,1,-62)
flyD.BackgroundColor3 = C.RBTN
flyD.BorderSizePixel = 0
flyD.Text = "⬇"
flyD.Font = Enum.Font.SourceSansBold
flyD.TextSize = 20
flyD.TextColor3 = C.W
flyD.Visible = false
flyD.Active = true
Instance.new("UICorner", flyD).CornerRadius = UDim.new(0,20)

flyU.MouseButton1Down:Connect(function() st.upH = true end)
flyU.MouseButton1Up:Connect(function() st.upH = false end)
flyU.MouseLeave:Connect(function() st.upH = false end)
flyD.MouseButton1Down:Connect(function() st.dnH = true end)
flyD.MouseButton1Up:Connect(function() st.dnH = false end)
flyD.MouseLeave:Connect(function() st.dnH = false end)

local controls = nil
task.spawn(function()
    for _ = 1, 15 do
        local ok, res = pcall(function()
            local ps2 = LP:FindFirstChild("PlayerScripts")
            if not ps2 then return nil end
            local pm = ps2:FindFirstChild("PlayerModule")
            if not pm then return nil end
            local mod = require(pm)
            return mod:GetControls()
        end)
        if ok and res then controls = res; break end
        task.wait(0.5)
    end
end)

local function setFly(s)
    local c = LP.Character; if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    st.fly = s
    flyU.Visible = s; flyD.Visible = s

    if s then
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        st.flyForce = Instance.new("BodyForce", rp)
        st.flyForce.Force = Vector3.new(0, rp.AssemblyMass*WS.Gravity, 0)
        st.flyVel = Instance.new("BodyVelocity", rp)
        st.flyVel.Velocity = Vector3.new(0,0,0)
        st.flyVel.MaxForce = Vector3.new(5e4,5e4,5e4)
        st.flyGyro = Instance.new("BodyGyro", rp)
        st.flyGyro.P = 3e3
        st.flyGyro.MaxTorque = Vector3.new(0,5e4,0)
        st.flyGyro.CFrame = rp.CFrame
        h.WalkSpeed = 0
    else
        if st.flyForce then st.flyForce:Destroy(); st.flyForce = nil end
        if st.flyVel then st.flyVel:Destroy(); st.flyVel = nil end
        if st.flyGyro then st.flyGyro:Destroy(); st.flyGyro = nil end
        h.WalkSpeed = st.speed
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end
    end
end

RS.Heartbeat:Connect(function()
    if st.fly and st.flyVel and st.flyGyro then
        local c = LP.Character; if not c then return end
        local rp = c:FindFirstChild("HumanoidRootPart"); if not rp then return end
        local cam = WS.CurrentCamera; if not cam then return end
        if st.flyForce then st.flyForce.Force = Vector3.new(0, rp.AssemblyMass*WS.Gravity, 0) end

        local mv = Vector3.new(0,0,0)
        if controls then
            local ok, v = pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv = v end
        end
        if mv.Magnitude < 0.05 and UIS.KeyboardEnabled then
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv += Vector3.new(0,0,-1) end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv += Vector3.new(0,0,1) end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv += Vector3.new(-1,0,0) end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv += Vector3.new(1,0,0) end
        end

        local worldDir = cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X, 0, mv.Z))
        local wm = Vector3.new(0,0,0)
        if worldDir.Magnitude > 0.05 then
            wm = worldDir.Unit * st.flySpd
        end

        local vert = 0
        if st.upH or UIS:IsKeyDown(Enum.KeyCode.Space) then vert = 1
        elseif st.dnH or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vert = -1 end

        st.flyVel.Velocity = wm + Vector3.new(0, vert*45, 0)

        local pos = rp.Position
        local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if flat.Magnitude < 0.01 then flat = Vector3.new(0,0,-1) end
        st.flyGyro.CFrame = CFrame.lookAt(pos, pos + flat.Unit)
    end
end)

-- NOCLIP
local function setNoclip(s)
    st.noclip = s
    if s then
        if st.noclipConn then return end
        st.noclipConn = RS.Stepped:Connect(function()
            if not st.noclip then return end
            local c = LP.Character; if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    else
        if st.noclipConn then st.noclipConn:Disconnect(); st.noclipConn = nil end
        local c = LP.Character
        if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end

-- INVIS
local function setInvis(s)
    st.invis = s
    local c = LP.Character; if not c then return end
    if s then
        st.invisSaved = {}
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") then
                st.invisSaved[p] = p.Transparency
                p.Transparency = 1
            end
        end
    else
        for p, tr in pairs(st.invisSaved) do if p and p.Parent then p.Transparency = tr end end
        st.invisSaved = {}
    end
end

-- FIRE BEHIND
local function setFire(s)
    st.fire = s
    local c = LP.Character; if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart"); if not rp then return end
    if s then
        if st.fireEmit then st.fireEmit:Destroy() end
        local att = Instance.new("Attachment", rp)
        att.Position = Vector3.new(0,0,2.5)
        local f = Instance.new("ParticleEmitter", att)
        f.Texture = "rbxassetid://243660358"; f.Rate = 45
        f.Lifetime = NumberRange.new(0.4,0.8)
        f.Speed = NumberRange.new(2,5)
        f.SpreadAngle = Vector2.new(25,25)
        f.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,1.5), NumberSequenceKeypoint.new(1,0)})
        f.Color = ColorSequence.new(Color3.fromRGB(255,200,50), Color3.fromRGB(255,60,0))
        f.LightEmission = 1
        st.fireEmit = f
    else
        if st.fireEmit then st.fireEmit:Destroy(); st.fireEmit = nil end
    end
end

-- FPS BOOST
local function setFpsBoost(s)
    st.fps = s
    if s then
        st.savedP = {}
        for _, d in ipairs(WS:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") then
                table.insert(st.savedP, {o=d, e=d.Enabled})
                pcall(function() d.Enabled = false end)
            end
        end
    else
        for _, i in ipairs(st.savedP) do
            if i.o and i.o.Parent then pcall(function() i.o.Enabled = i.e end) end
        end
        st.savedP = {}
    end
end

-- BAN HAMMER
local function buildHammer(parent)
    local h = Instance.new("Part", parent)
    h.Size = Vector3.new(0.4,4.2,0.4)
    h.Color = Color3.fromRGB(18,18,18)
    h.Material = Enum.Material.Metal
    h.CanCollide = false
    local hd = Instance.new("Part", parent)
    hd.Shape = Enum.PartType.Cylinder
    hd.Size = Vector3.new(2.8,2.3,2.3)
    hd.Color = Color3.fromRGB(35,80,190)
    hd.Material = Enum.Material.Metal
    hd.CanCollide = false
    hd.CFrame = h.CFrame * CFrame.new(0,2.2,0)
    local b1 = Instance.new("Part", parent)
    b1.Shape = Enum.PartType.Cylinder
    b1.Size = Vector3.new(0.45,2.55,2.55)
    b1.Color = Color3.fromRGB(45,45,52)
    b1.Material = Enum.Material.Metal
    b1.CanCollide = false
    b1.CFrame = h.CFrame * CFrame.new(1.35,2.2,0)
    local b2 = b1:Clone()
    b2.CFrame = h.CFrame * CFrame.new(-1.35,2.2,0)
    b2.Parent = parent
    for i=1,8 do
        local sp = Instance.new("Part", parent)
        sp.Size = Vector3.new(0.6,0.15,0.15)
        sp.Color = Color3.fromRGB(10,10,10)
        sp.Material = Enum.Material.Metal
        sp.CanCollide = false
        local y = -1.6 + (i-1)*0.45
        sp.CFrame = h.CFrame * CFrame.new((i%2==0) and 0.3 or -0.3, y, 0)
    end
    for _, p in ipairs(parent:GetChildren()) do
        if p:IsA("BasePart") and p ~= h then
            local w = Instance.new("WeldConstraint")
            w.Part0 = h; w.Part1 = p; w.Parent = h
        end
    end
    return h
end

local function giveHammer()
    local bp = LP:FindFirstChildOfClass("Backpack"); if not bp then return end
    local old = bp:FindFirstChild("Бан Хаммер")
    if old then old:Destroy() end
    if LP.Character then
        local o2 = LP.Character:FindFirstChild("Бан Хаммер")
        if o2 then o2:Destroy() end
    end
    local tool = Instance.new("Tool", bp)
    tool.Name = "Бан Хаммер"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    buildHammer(tool)
    tool.Activated:Connect(function()
        if st.hammer then
            local now = tick()
            if now - st.hammerCd < 1.5 then return end
            st.hammerCd = now
            local c = LP.Character
            local hrp = c and c:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local pos = hrp.Position
            local an = Instance.new("Model", WS); an.Name = "HamAnim"
            local ah = buildHammer(an); an.PrimaryPart = ah
            an:PivotTo(hrp.CFrame * CFrame.new(0,2.2,-2.2) * CFrame.Angles(math.rad(-75),0,0))
            task.wait(0.12)
            an:PivotTo(hrp.CFrame * CFrame.new(0,2.2,-2.2) * CFrame.Angles(math.rad(65),0,0))
            task.wait(0.08); an:Destroy()

            task.delay(0.2, function()
                local z = Instance.new("Part", WS)
                z.Shape = Enum.PartType.Cylinder
                z.Size = Vector3.new(0.2,30,30)
                z.Orientation = Vector3.new(0,0,90)
                z.Position = Vector3.new(pos.X, pos.Y - 2.7, pos.Z)
                z.Color = Color3.fromRGB(255,30,30)
                z.Material = Enum.Material.Neon
                z.Transparency = 0.45
                z.Anchored = true
                z.CanCollide = false
                task.spawn(function()
                    for _=1,10 do
                        for _, p in ipairs(Players:GetPlayers()) do
                            if p ~= LP and p.Character then
                                local th = p.Character:FindFirstChild("HumanoidRootPart")
                                if th then
                                    local dx = th.Position.X - pos.X
                                    local dz = th.Position.Z - pos.Z
                                    if math.sqrt(dx*dx+dz*dz) <= 15 then
                                        local hum = p.Character:FindFirstChildOfClass("Humanoid")
                                        if hum then pcall(function() hum.Health = 0 end) end
                                    end
                                end
                            end
                        end
                        task.wait(0.1)
                    end
                    if z and z.Parent then z:Destroy() end
                end)
            end)
        end
    end)
end

-- ESP ИГРОКОВ
local function updESP()
    for _, o in ipairs(st.espObjs) do if o and o.Destroy then o:Destroy() end end
    st.espObjs = {}
    if not st.esp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hl = Instance.new("Highlight", mGui)
            hl.Adornee = p.Character
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = C.W
            table.insert(st.espObjs, hl)
        end
    end
end
task.spawn(function()
    while true do
        task.wait(1)
        if st.esp then updESP() end
    end
end)

-- CROSSHAIR
local chGui
local function setCross(s)
    st.cross = s
    if s then
        if chGui then chGui:Destroy() end
        chGui = Instance.new("ScreenGui")
        chGui.Name = "CrosshairGui"
        chGui.ResetOnSpawn = false
        chGui.IgnoreGuiInset = true
        chGui.DisplayOrder = 60
        chGui.Parent = uiParent
        for _, d in ipairs({{2,10,0.5,-1,0.5,-16},{2,10,0.5,-1,0.5,6},{10,2,0.5,-16,0.5,-1},{10,2,0.5,6,0.5,-1}}) do
            local f = Instance.new("Frame", chGui)
            f.Size = UDim2.new(0,d[1],0,d[2])
            f.Position = UDim2.new(d[3],d[4],d[5],d[6])
            f.BackgroundColor3 = C.W
            f.BorderSizePixel = 0
        end
    else
        if chGui then chGui:Destroy(); chGui = nil end
    end
end

-- AIM / TRIGGER ПО ИГРОКАМ
local function getTarget(maxD)
    local cam = WS.CurrentCamera; if not cam then return nil end
    local org = cam.CFrame.Position
    local lk = cam.CFrame.LookVector
    local best, bd = nil, -1
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            if not (LP.Team and p.Team and p.Team == LP.Team) then
                local hd = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
                if hd then
                    local d = (hd.Position - org).Magnitude
                    if d <= maxD then
                        local dot = (hd.Position - org).Unit:Dot(lk)
                        if dot > bd and dot > 0.85 then best, bd = hd, dot end
                    end
                end
            end
        end
    end
    return best
end
RS.RenderStepped:Connect(function()
    if st.aim then
        local t = getTarget(500)
        if t then
            local cam = WS.CurrentCamera
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, t.Position)
        end
    end
end)
RS.Heartbeat:Connect(function()
    if st.trig then
        local t = getTarget(300)
        if t then
            local c = LP.Character
            local tl = c and c:FindFirstChildOfClass("Tool")
            if tl then pcall(function() tl:Activate() end) end
        end
    end
end)

-- INF AMMO
task.spawn(function()
    while true do
        task.wait(0.2)
        if st.ammo then
            local c = LP.Character
            local conts = {}
            if c then table.insert(conts, c) end
            local bp = LP:FindFirstChildOfClass("Backpack")
            if bp then table.insert(conts, bp) end
            for _, co in ipairs(conts) do
                for _, d in ipairs(co:GetDescendants()) do
                    if d:IsA("IntValue") or d:IsA("NumberValue") then
                        local n = low(d.Name)
                        if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullet") then
                            pcall(function() d.Value = 9999 end)
                        end
                    end
                end
            end
        end
    end
end)

-- ФАРМ ДЕНЕГ
task.spawn(function()
    while true do
        task.wait(1)
        if st.moneyFarm then
            local names = {
                "cash", "coins", "coin", "money", "diamond", "gem",
                "рубл", "деньг", "бабк", "gold", "золот", "bond", "dollar", "доллар", "$"
            }
            local function addVal(d)
                if d:IsA("IntValue") or d:IsA("NumberValue") then
                    local n = low(d.Name)
                    for _, k in ipairs(names) do
                        if n:find(k, 1, true) then
                            pcall(function() d.Value = d.Value + 500 end)
                            break
                        end
                    end
                elseif d:IsA("StringValue") then
                    local n = low(d.Name)
                    for _, k in ipairs(names) do
                        if n:find(k, 1, true) then
                            pcall(function()
                                local num = tonumber(d.Value)
                                if num then d.Value = tostring(num + 500) end
                            end)
                            break
                        end
                    end
                end
            end
            local roots = {LP, LP:FindFirstChild("leaderstats"), LP:FindFirstChild("Stats"), LP:FindFirstChild("Values"), LP.Character, PG, WS, Rep}
            for _, root in ipairs(roots) do
                if root then
                    for _, d in ipairs(root:GetDescendants()) do addVal(d) end
                end
            end
            for _, attr in ipairs({"Cash","Coins","Money","Coin","Diamonds","Gems","Рубли","Деньги","Bonds","Gold"}) do
                pcall(function()
                    local cur = LP:GetAttribute(attr)
                    if type(cur) == "number" then LP:SetAttribute(attr, cur + 500) end
                    if LP.Character then
                        local cur2 = LP.Character:GetAttribute(attr)
                        if type(cur2) == "number" then LP.Character:SetAttribute(attr, cur2 + 500) end
                    end
                end)
            end
        end
    end
end)

-- СТРЕЛЬБА СКВОЗЬ СТЕНЫ
local function isGroundPart(p)
    local n = low(p.Name)
    for _, k in ipairs({"ground","floor","baseplate","base","земл","пол","grass","трава"}) do
        if n:find(k, 1, true) then return true end
    end
    return false
end
local function applyWallbang()
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and not isPlayerOrChar(d) and not isGroundPart(d) then
            if st.wallSaved[d] == nil then
                st.wallSaved[d] = {cc = d.CanCollide, ltm = d.LocalTransparencyModifier}
            end
            pcall(function()
                d.CanCollide = false
                if d.Size.X > 2 or d.Size.Y > 2 or d.Size.Z > 2 then
                    d.LocalTransparencyModifier = math.max(d.LocalTransparencyModifier, 0.55)
                end
            end)
        end
    end
end
local function clearWallbang()
    for p, data in pairs(st.wallSaved) do
        if p and p.Parent then
            pcall(function()
                p.CanCollide = data.cc
                p.LocalTransparencyModifier = data.ltm
            end)
        end
    end
    st.wallSaved = {}
end
local function setWallbang(s)
    st.wallbang = s
    if s then applyWallbang() else clearWallbang() end
end
task.spawn(function()
    while true do
        task.wait(0.5)
        if st.wallbang then applyWallbang() end
    end
end)

-- ФАРМ KILL
local function isAllyPlayer(p)
    if p == LP then return true end
    if LP.Team and p.Team and p.Team == LP.Team then return true end
    return false
end

local function getEnemyPlayer()
    local cands = {}
    local myPos = Vector3.zero
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        myPos = LP.Character.HumanoidRootPart.Position
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and not isAllyPlayer(p) and p.Character then
            local validEnemy = true
            if LP.Team and p.Team then
                if p.Team == LP.Team then validEnemy = false end
            elseif LP.Team and not p.Team then
                validEnemy = false
            end
            if validEnemy then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    table.insert(cands, {char=p.Character, hum=hum, hrp=hrp, dist=(hrp.Position-myPos).Magnitude})
                end
            end
        end
    end
    if #cands == 0 then return nil end
    table.sort(cands, function(a,b) return a.dist < b.dist end)
    return cands[1]
end

task.spawn(function()
    while true do
        task.wait(0.15)
        if st.farmKill then
            local now = tick()
            if now - st.killCd >= 0.15 then
                local t = getEnemyPlayer()
                if t and LP.Character then
                    local myHrp = LP.Character:FindFirstChild("HumanoidRootPart")
                    if myHrp then
                        local ok = pcall(function()
                            local tPos = t.hrp.Position
                            local back = t.hrp.CFrame.LookVector * -3
                            local dest = tPos + back + Vector3.new(0,2,0)
                            LP.Character:PivotTo(CFrame.new(dest))
                            myHrp.CFrame = CFrame.new(dest)
                        end)
                        if ok then
                            task.wait(0.05)
                            pcall(function()
                                t.hum:TakeDamage(999999)
                                t.hum.Health = 0
                            end)
                            local tool = LP.Character:FindFirstChildOfClass("Tool")
                            if tool then pcall(function() tool:Activate() end) end
                            st.killCd = tick()
                        end
                    end
                end
            end
        end
    end
end)

-- DED RAILS СУЩНОСТИ
local DED_ENT_WORDS = {
    "оборот","werewolf","зомби","zombie","медлен","slow","быстр","fast",
    "вампир","vampire","enemy","враг","монстр","monster","сущност","undead","walker","horde"
}
local DED_FRIENDLY_WORDS = {
    "friendly","trader","торгов","ally","союз","kid","child","ребен",
    "horse","лошад","train","поезд","camp","лагер","npc_friendly"
}
local DED_GOLD_WORDS = {"gold","золот"}
local DED_SILVER_WORDS = {"silver","серебр"}
local DED_BOND_WORDS = {"bond","облигац"}

local function isDedEntity(model)
    if not model or model == LP.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if isPlayerOrChar(model) then return false end
    if hasAny(model.Name, DED_FRIENDLY_WORDS) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
    if not head or not head:IsA("BasePart") then return false end
    if hum and hum.Health <= 0 then return false end
    if hasAny(model.Name, DED_ENT_WORDS) then return true end
    if hum then return true end
    return false
end

local function getDedEntityTarget(maxD, dotMin)
    local cam = WS.CurrentCamera; if not cam then return nil end
    local org = cam.CFrame.Position
    local lk = cam.CFrame.LookVector
    local best, bestScore = nil, -1
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("Model") and isDedEntity(d) then
            local part = d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart")
                or d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso")
            if part and part:IsA("BasePart") then
                local diff = part.Position - org
                local dist = diff.Magnitude
                if dist <= maxD and dist > 0.5 then
                    local dot = diff.Unit:Dot(lk)
                    if dot >= (dotMin or 0.75) and dot > bestScore then
                        bestScore = dot; best = d
                    end
                end
            end
        end
    end
    return best
end

local function updDedESP()
    for _, o in ipairs(st.dedEspObjs) do if o and o.Parent then o:Destroy() end end
    st.dedEspObjs = {}
    if not (st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt) then return end
    local seen = {}
    for _, d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and not isPlayerOrChar(d) then
            local root = d:IsA("Model") and d or (d.Parent or d)
            if not seen[root] then
                local match = false
                if st.dedEspEnt and d:IsA("Model") and isDedEntity(d) then match = true
                elseif st.dedEspGold and hasAny(d.Name, DED_GOLD_WORDS) then match = true
                elseif st.dedEspSilver and hasAny(d.Name, DED_SILVER_WORDS) then match = true
                elseif st.dedEspBonds and hasAny(d.Name, DED_BOND_WORDS) then match = true
                end
                if match then
                    local hl = Instance.new("Highlight", mGui)
                    hl.Adornee = (d:IsA("Model") and d) or d
                    hl.FillTransparency = 1
                    hl.OutlineColor = C.RACT
                    hl.OutlineTransparency = 0
                    table.insert(st.dedEspObjs, hl)
                    seen[root] = true
                end
            end
        end
    end
end
task.spawn(function()
    while true do
        task.wait(1.0)
        if st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt then updDedESP() end
    end
end)

RS.RenderStepped:Connect(function()
    if st.dedAim then
        local target = getDedEntityTarget(500, 0.70)
        if target then
            local part = target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart")
                or target:FindFirstChild("UpperTorso") or target:FindFirstChild("Torso")
            if part and part:IsA("BasePart") and WS.CurrentCamera then
                WS.CurrentCamera.CFrame = CFrame.lookAt(WS.CurrentCamera.CFrame.Position, part.Position)
            end
        end
    end
end)
RS.Heartbeat:Connect(function()
    if st.dedTrig then
        local target = getDedEntityTarget(500, 0.90)
        if target then
            local c = LP.Character
            local tl = c and c:FindFirstChildOfClass("Tool")
            if tl then pcall(function() tl:Activate() end) end
        end
    end
end)

-- ВИЗУАЛ / КАМЕРА / СЕРВЕР (ИСПРАВЛЕНО ДЛЯ ATMOSPHERE)
local function updateEnv()
    local wantEffectsOff = st.fullbright or st.noWeather

    for eff, orig in pairs(origEffects) do
        if eff and eff.Parent then
            pcall(function()
                if wantEffectsOff then eff.Enabled = false else eff.Enabled = orig end
            end)
        end
    end

    for atmo, data in pairs(origAtmo) do
        if atmo and atmo.Parent then
            pcall(function()
                if wantEffectsOff then
                    atmo.Density = 0
                    atmo.Offset = 0
                    atmo.Glare = 0
                    atmo.Haze = 0
                else
                    atmo.Density = data.Density
                    atmo.Offset = data.Offset
                    atmo.Glare = data.Glare
                    atmo.Haze = data.Haze
                    atmo.Color = data.Color
                    atmo.Decay = data.Decay
                end
            end)
        end
    end

    pcall(function()
        if st.fullbright or st.noWeather then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
        else
            Lighting.FogEnd = origLight.FogEnd
            Lighting.FogStart = origLight.FogStart
        end
        if st.fullbright then
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(200,200,200)
            Lighting.OutdoorAmbient = Color3.fromRGB(200,200,200)
            Lighting.ClockTime = 14
        else
            Lighting.Brightness = origLight.Brightness
            Lighting.Ambient = origLight.Ambient
            Lighting.OutdoorAmbient = origLight.OutdoorAmbient
            Lighting.ClockTime = origLight.ClockTime
        end
    end)
end

local function setFullbright(s) st.fullbright = s; updateEnv() end
local function setNoWeather(s) st.noWeather = s; updateEnv() end

local fcTouchLast = nil
local function setFreecam(s)
    local cam = WS.CurrentCamera
    if not cam then return end
    st.freecam = s
    if s then
        st.fcOrigType = cam.CameraType
        st.fcOrigSubject = cam.CameraSubject
        st.fcCF = cam.CFrame
        cam.CameraType = Enum.CameraType.Scriptable
    else
        pcall(function()
            cam.CameraType = st.fcOrigType or Enum.CameraType.Custom
            cam.CameraSubject = st.fcOrigSubject or (LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"))
        end)
        fcTouchLast = nil
    end
end

RS.RenderStepped:Connect(function(dt)
    if st.freecam then
        local cam = WS.CurrentCamera; if not cam or not st.fcCF then return end
        local mv = Vector3.new(0,0,0)
        if controls then
            local ok, v = pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv = v end
        end
        if mv.Magnitude < 0.05 and UIS.KeyboardEnabled then
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv += Vector3.new(0,0,-1) end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv += Vector3.new(0,0,1) end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv += Vector3.new(-1,0,0) end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv += Vector3.new(1,0,0) end
        end
        local speed = 60
        if mv.Magnitude > 0.05 then
            local dir = st.fcCF:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z))
            if dir.Magnitude > 0.01 then
                st.fcCF = st.fcCF + dir.Unit * speed * dt
            end
        end
        local vert = 0
        if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then vert = 1
        elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then vert = -1 end
        if vert ~= 0 then
            st.fcCF = st.fcCF + Vector3.new(0, vert * speed * dt, 0)
        end
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            local d = UIS:GetMouseDelta()
            st.fcCF = st.fcCF * CFrame.Angles(-d.Y*0.005, -d.X*0.005, 0)
        end
        cam.CFrame = st.fcCF
    end
end)

UIS.InputChanged:Connect(function(i)
    if st.freecam and i.UserInputType == Enum.UserInputType.Touch then
        if fcTouchLast then
            local d = i.Position - fcTouchLast
            if st.fcCF then
                st.fcCF = st.fcCF * CFrame.Angles(-d.Y*0.003, -d.X*0.003, 0)
            end
        end
        fcTouchLast = i.Position
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then fcTouchLast = nil end
end)

local origMaxZoom, origMinZoom = nil, nil
local function setUnlockCam(s)
    st.unlockCam = s
    if s then
        if origMaxZoom == nil then
            origMaxZoom = LP.CameraMaxZoomDistance
            origMinZoom = LP.CameraMinZoomDistance
        end
        pcall(function()
            LP.CameraMaxZoomDistance = 1000
            LP.CameraMinZoomDistance = 0.5
        end)
    else
        pcall(function()
            LP.CameraMaxZoomDistance = origMaxZoom or 128
            LP.CameraMinZoomDistance = origMinZoom or 0.5
        end)
    end
end

local function setFov(v)
    st.fov = math.clamp(math.floor(v), 70, 120)
    local cam = WS.CurrentCamera
    if cam then cam.FieldOfView = st.fov end
end

local function rejoin()
    pcall(function()
        TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
    end)
end

local function serverHop()
    local done = false
    pcall(function()
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
        local res = Http:GetAsync(url)
        local data = Http:JSONDecode(res)
        if data and data.data then
            for _, s in ipairs(data.data) do
                if s.id ~= game.JobId and s.playing < s.maxPlayers then
                    TS:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
                    done = true
                    break
                end
            end
        end
    end)
    if not done then
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
    end
end

task.spawn(function()
    while true do
        task.wait(60)
        if st.antiAfk then
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton1(Vector2.new(math.random(50,500), math.random(50,500)))
            end)
        end
    end
end)

local function copyJob()
    local text = game.JobId .. "\nhttps://www.roblox.com/games/"..game.PlaceId
    local ok = pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text)
        elseif Clipboard then Clipboard.set(text) end
    end)
    if not ok then print("[ADMIN_SOFT1] JobId: "..text) end
end

-- MAIN LOOP
RS.Heartbeat:Connect(function()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if h then
        if st.god then h.Health = h.MaxHealth; h.BreakJointsOnDeath = false end
        if h.WalkSpeed ~= st.speed and not st.fly then h.WalkSpeed = st.speed end
        if st.fly and h.WalkSpeed ~= 0 then h.WalkSpeed = 0 end
        if h.UseJumpPower then
            if h.JumpPower ~= st.jump then h.JumpPower = st.jump end
        end
    end
    local cam = WS.CurrentCamera
    if cam and cam.FieldOfView ~= st.fov then cam.FieldOfView = st.fov end
end)

-- TELEPORT
local function tpChar(pos)
    local c = LP.Character; local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local cf = CFrame.new(pos)
    pcall(function() c:PivotTo(cf) end)
    pcall(function() hrp.CFrame = cf end)
end
local function tpCursor()
    local cam = WS.CurrentCamera; local c = LP.Character
    if not cam or not c then return end
    local ray = cam:ViewportPointToRay(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {c}
    local hit = WS:Raycast(ray.Origin, ray.Direction*2000, rp)
    if hit then tpChar(hit.Position + Vector3.new(0,3,0)) end
end

-- 1. ИГРОК
local hw = math.floor((310-SW-8)/2) - 4
local y = 8

local bGod = mkBtn(pPlayer, "Бессмертие: ВЫКЛ", 5, y, hw, 22)
local bNoclip = mkBtn(pPlayer, "Ноуклип: ВЫКЛ", 5+hw+4, y, hw, 22); y += 26

local bFly = mkBtn(pPlayer, "Полёт: ВЫКЛ", 5, y, hw, 22)
local bInvis = mkBtn(pPlayer, "Невидимость: ВЫКЛ", 5+hw+4, y, hw, 22); y += 26

local bFire = mkBtn(pPlayer, "Огонь сзади: ВЫКЛ", 5, y, hw, 22)
local bFps = mkBtn(pPlayer, "Буст ФПС: ВЫКЛ", 5+hw+4, y, hw, 22); y += 26

local bHam = mkBtn(pPlayer, "Бан Хаммер: НЕ ПОЛУЧЕН", 5, y, 202, 22); y += 26
local bMoney = mkBtn(pPlayer, "+500 Cash/Coins/сек: ВЫКЛ", 5, y, 202, 22); y += 26

local function addInput(parent, labelTxt, defVal, yPos, cb)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(0,hw,0,22)
    l.Position = UDim2.new(0,5,0,yPos)
    l.BackgroundColor3 = C.RDARK
    l.BorderSizePixel = 0
    l.Text = labelTxt..": "..defVal
    l.Font = Enum.Font.SourceSansBold
    l.TextSize = 10
    l.TextColor3 = C.W
    l.ZIndex = 4
    Instance.new("UICorner", l).CornerRadius = UDim.new(0,6)

    local b = Instance.new("TextBox", parent)
    b.Size = UDim2.new(0,hw,0,22)
    b.Position = UDim2.new(0,5+hw+4,0,yPos)
    b.BackgroundColor3 = C.RBTN
    b.BorderSizePixel = 0
    b.PlaceholderText = "Ввод"
    b.Text = ""
    b.ClearTextOnFocus = false
    b.Font = Enum.Font.SourceSans
    b.TextSize = 10
    b.TextColor3 = C.W
    b.ZIndex = 4
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    b.FocusLost:Connect(function()
        local v = tonumber(b.Text)
        if v then cb(v, l); b.Text = "" end
    end)
end

addInput(pPlayer, "Скорость", 16, y, function(v, l)
    st.speed = math.clamp(math.floor(v), 12, 500)
    l.Text = "Скорость: "..st.speed
end); y += 26

addInput(pPlayer, "Прыжок", 50, y, function(v, l)
    st.jump = math.clamp(math.floor(v), 50, 500)
    l.Text = "Прыжок: "..st.jump
end); y += 26

addInput(pPlayer, "Скор. полёта", 65, y, function(v, l)
    st.flySpd = math.clamp(math.floor(v), 20, 200)
    l.Text = "Скор. полёта: "..st.flySpd
end)

bGod.MouseButton1Click:Connect(function()
    st.god = not st.god
    bGod.Text = "Бессмертие: "..(st.god and "ВКЛ" or "ВЫКЛ")
    btnOn(bGod, st.god)
end)
bNoclip.MouseButton1Click:Connect(function()
    setNoclip(not st.noclip)
    bNoclip.Text = "Ноуклип: "..(st.noclip and "ВКЛ" or "ВЫКЛ")
    btnOn(bNoclip, st.noclip)
end)
bFly.MouseButton1Click:Connect(function()
    setFly(not st.fly)
    bFly.Text = "Полёт: "..(st.fly and "ВКЛ" or "ВЫКЛ")
    btnOn(bFly, st.fly)
end)
bInvis.MouseButton1Click:Connect(function()
    setInvis(not st.invis)
    bInvis.Text = "Невидимость: "..(st.invis and "ВКЛ" or "ВЫКЛ")
    btnOn(bInvis, st.invis)
end)
bFire.MouseButton1Click:Connect(function()
    setFire(not st.fire)
    bFire.Text = "Огонь сзади: "..(st.fire and "ВКЛ" or "ВЫКЛ")
    btnOn(bFire, st.fire)
end)
bFps.MouseButton1Click:Connect(function()
    setFpsBoost(not st.fps)
    bFps.Text = "Буст ФПС: "..(st.fps and "ВКЛ" or "ВЫКЛ")
    btnOn(bFps, st.fps)
end)
bMoney.MouseButton1Click:Connect(function()
    st.moneyFarm = not st.moneyFarm
    bMoney.Text = "+500 Cash/Coins/сек: "..(st.moneyFarm and "ВКЛ" or "ВЫКЛ")
    btnOn(bMoney, st.moneyFarm)
end)
bHam.MouseButton1Click:Connect(function()
    st.hammer = not st.hammer
    if st.hammer then giveHammer(); bHam.Text = "Бан Хаммер: ПОЛУЧЕН"; btnOn(bHam, true)
    else bHam.Text = "Бан Хаммер: НЕ ПОЛУЧЕН"; btnOn(bHam, false) end
end)

-- 2. СОФТ
local sy = 8
local bCross = mkBtn(pSoft, "Крестный прицел: ВЫКЛ", 5, sy, 202, 22); sy += 26
local bAim = mkBtn(pSoft, "Аим бот: ВЫКЛ", 5, sy, hw, 22)
local bTrig = mkBtn(pSoft, "Триггер бот: ВЫКЛ", 5+hw+4, sy, hw, 22); sy += 26
local bEsp = mkBtn(pSoft, "ESP (белая обводка): ВЫКЛ", 5, sy, 202, 22); sy += 26
local bAmmo = mkBtn(pSoft, "Беск. патроны: ВЫКЛ", 5, sy, 202, 22); sy += 26
local bWall = mkBtn(pSoft, "Стрельба сквозь стены: ВЫКЛ", 5, sy, 202, 22); sy += 26
local bFarmKill = mkBtn(pSoft, "ФАРМ KILL (игроки-враги): ВЫКЛ", 5, sy, 202, 22)

bCross.MouseButton1Click:Connect(function()
    setCross(not st.cross)
    bCross.Text = "Крестный прицел: "..(st.cross and "ВКЛ" or "ВЫКЛ")
    btnOn(bCross, st.cross)
end)
bAim.MouseButton1Click:Connect(function()
    st.aim = not st.aim
    bAim.Text = "Аим бот: "..(st.aim and "ВКЛ" or "ВЫКЛ")
    btnOn(bAim, st.aim)
end)
bTrig.MouseButton1Click:Connect(function()
    st.trig = not st.trig
    bTrig.Text = "Триггер бот: "..(st.trig and "ВКЛ" or "ВЫКЛ")
    btnOn(bTrig, st.trig)
end)
bEsp.MouseButton1Click:Connect(function()
    st.esp = not st.esp
    bEsp.Text = "ESP: "..(st.esp and "ВКЛ" or "ВЫКЛ")
    btnOn(bEsp, st.esp)
    updESP()
end)
bAmmo.MouseButton1Click:Connect(function()
    st.ammo = not st.ammo
    bAmmo.Text = "Беск. патроны: "..(st.ammo and "ВКЛ" or "ВЫКЛ")
    btnOn(bAmmo, st.ammo)
end)
bWall.MouseButton1Click:Connect(function()
    setWallbang(not st.wallbang)
    bWall.Text = "Стрельба сквозь стены: "..(st.wallbang and "ВКЛ" or "ВЫКЛ")
    btnOn(bWall, st.wallbang)
end)
bFarmKill.MouseButton1Click:Connect(function()
    st.farmKill = not st.farmKill
    bFarmKill.Text = "ФАРМ KILL: "..(st.farmKill and "ВКЛ" or "ВЫКЛ")
    btnOn(bFarmKill, st.farmKill)
end)

-- 3. СЕКРЕТ
local ey = 8
local bTpCur = mkBtn(pSecret, "ТП по прицелу", 5, ey, 202, 22); ey += 26
local bTpAll = mkBtn(pSecret, "Телепортировать всех ко мне", 5, ey, 202, 22); ey += 26
local bKillAll = mkBtn(pSecret, "Убить всех врагов", 5, ey, 202, 22); ey += 26
local bSlowAll = mkBtn(pSecret, "Замедлить всех до 5", 5, ey, 202, 22); ey += 26
local bLeave = mkBtn(pSecret, "Выйти с сервера", 5, ey, 202, 22)

bTpCur.MouseButton1Click:Connect(function() tpCursor() end)
bTpAll.MouseButton1Click:Connect(function()
    local c = LP.Character; local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local th = p.Character:FindFirstChild("HumanoidRootPart")
            if th then
                pcall(function()
                    p.Character:PivotTo(hrp.CFrame * CFrame.new(math.random(-4,4),0,math.random(-4,4)))
                end)
            end
        end
    end
end)
bKillAll.MouseButton1Click:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.Health = 0 end) end
        end
    end
end)
bSlowAll.MouseButton1Click:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed = 5 end) end
        end
    end
end)
bLeave.MouseButton1Click:Connect(function()
    pcall(function() LP:Kick("Выход") end)
end)

-- 4. DED RAILS
local dy = 8
local bDedAim = mkBtn(pDed, "Аим бот (сущности, 500): ВЫКЛ", 5, dy, 202, 22); dy += 26
local bDedTrig = mkBtn(pDed, "Триггер бот (сущности, 500): ВЫКЛ", 5, dy, 202, 22); dy += 26
local bDedNoclip = mkBtn(pDed, "Ноуклип (DED): ВЫКЛ", 5, dy, 202, 22); dy += 28

local dedEspLabel = Instance.new("TextLabel", pDed)
dedEspLabel.Size = UDim2.new(1,-10,0,18)
dedEspLabel.Position = UDim2.new(0,5,0,dy)
dedEspLabel.BackgroundTransparency = 1
dedEspLabel.Text = "ESP (всё красным):"
dedEspLabel.Font = Enum.Font.SourceSansBold
dedEspLabel.TextSize = 10
dedEspLabel.TextColor3 = C.W
dedEspLabel.TextXAlignment = Enum.TextXAlignment.Left
dy += 20

local bDedEspGold = mkBtn(pDed, "ESP Золото: ВЫКЛ", 5, dy, 202, 22); dy += 25
local bDedEspSilver = mkBtn(pDed, "ESP Серебро: ВЫКЛ", 5, dy, 202, 22); dy += 25
local bDedEspBonds = mkBtn(pDed, "ESP Облигации: ВЫКЛ", 5, dy, 202, 22); dy += 25
local bDedEspEnt = mkBtn(pDed, "ESP Сущности (ИИ-враги): ВЫКЛ", 5, dy, 202, 22)

bDedAim.MouseButton1Click:Connect(function()
    st.dedAim = not st.dedAim
    bDedAim.Text = "Аим бот (сущности, 500): "..(st.dedAim and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedAim, st.dedAim)
end)
bDedTrig.MouseButton1Click:Connect(function()
    st.dedTrig = not st.dedTrig
    bDedTrig.Text = "Триггер бот (сущности, 500): "..(st.dedTrig and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedTrig, st.dedTrig)
end)
bDedNoclip.MouseButton1Click:Connect(function()
    setNoclip(not st.noclip)
    bDedNoclip.Text = "Ноуклип (DED): "..(st.noclip and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedNoclip, st.noclip)
    bNoclip.Text = "Ноуклип: "..(st.noclip and "ВКЛ" or "ВЫКЛ")
    btnOn(bNoclip, st.noclip)
end)
bDedEspGold.MouseButton1Click:Connect(function()
    st.dedEspGold = not st.dedEspGold
    bDedEspGold.Text = "ESP Золото: "..(st.dedEspGold and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedEspGold, st.dedEspGold)
    updDedESP()
end)
bDedEspSilver.MouseButton1Click:Connect(function()
    st.dedEspSilver = not st.dedEspSilver
    bDedEspSilver.Text = "ESP Серебро: "..(st.dedEspSilver and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedEspSilver, st.dedEspSilver)
    updDedESP()
end)
bDedEspBonds.MouseButton1Click:Connect(function()
    st.dedEspBonds = not st.dedEspBonds
    bDedEspBonds.Text = "ESP Облигации: "..(st.dedEspBonds and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedEspBonds, st.dedEspBonds)
    updDedESP()
end)
bDedEspEnt.MouseButton1Click:Connect(function()
    st.dedEspEnt = not st.dedEspEnt
    bDedEspEnt.Text = "ESP Сущности: "..(st.dedEspEnt and "ВКЛ" or "ВЫКЛ")
    btnOn(bDedEspEnt, st.dedEspEnt)
    updDedESP()
end)

-- 5. МИР / УТИЛИТЫ
local wy = 6
local bFull = mkBtn(pWorld, "Фуллбрайт: ВЫКЛ", 5, wy, 202, 23); wy += 26
local bNoWeather = mkBtn(pWorld, "Убрать туман/погоду: ВЫКЛ", 5, wy, 202, 23); wy += 26
local bFreecam = mkBtn(pWorld, "Свободная камера: ВЫКЛ", 5, wy, 202, 23); wy += 26
local bUnlockCam = mkBtn(pWorld, "Вид от 3-го лица: ВЫКЛ", 5, wy, 202, 23); wy += 26

local fovLabel = Instance.new("TextLabel", pWorld)
fovLabel.Size = UDim2.new(0,160,0,22)
fovLabel.Position = UDim2.new(0,5,0,wy)
fovLabel.BackgroundColor3 = C.RDARK
fovLabel.BorderSizePixel = 0
fovLabel.Text = "Поле зрения (FOV): 70"
fovLabel.Font = Enum.Font.SourceSansBold
fovLabel.TextSize = 10
fovLabel.TextColor3 = C.W
fovLabel.ZIndex = 4
Instance.new("UICorner", fovLabel).CornerRadius = UDim.new(0,6)

local fovBox = Instance.new("TextBox", pWorld)
fovBox.Size = UDim2.new(0,38,0,22)
fovBox.Position = UDim2.new(0,168,0,wy)
fovBox.BackgroundColor3 = C.RBTN
fovBox.BorderSizePixel = 0
fovBox.PlaceholderText = "70-120"
fovBox.Text = ""
fovBox.ClearTextOnFocus = false
fovBox.Font = Enum.Font.SourceSansBold
fovBox.TextSize = 10
fovBox.TextColor3 = C.W
fovBox.ZIndex = 4
Instance.new("UICorner", fovBox).CornerRadius = UDim.new(0,6)
fovBox.FocusLost:Connect(function()
    local v = tonumber(fovBox.Text)
    if v then
        setFov(v)
        fovLabel.Text = "Поле зрения (FOV): "..st.fov
        fovBox.Text = ""
    end
end)
wy += 30

local bRejoin = mkBtn(pWorld, "Перезаход (Rejoin)", 5, wy, 202, 23); wy += 26
local bHop = mkBtn(pWorld, "Смена сервера (Server Hop)", 5, wy, 202, 23); wy += 26
local bAntiAfk = mkBtn(pWorld, "Анти-АФК: ВЫКЛ", 5, wy, 202, 23); wy += 26
local bCopy = mkBtn(pWorld, "Копировать JobId / Ссылку", 5, wy, 202, 23)

bFull.MouseButton1Click:Connect(function()
    setFullbright(not st.fullbright)
    bFull.Text = "Фуллбрайт: "..(st.fullbright and "ВКЛ" or "ВЫКЛ")
    btnOn(bFull, st.fullbright)
end)
bNoWeather.MouseButton1Click:Connect(function()
    setNoWeather(not st.noWeather)
    bNoWeather.Text = "Убрать туман/погоду: "..(st.noWeather and "ВКЛ" or "ВЫКЛ")
    btnOn(bNoWeather, st.noWeather)
end)
bFreecam.MouseButton1Click:Connect(function()
    setFreecam(not st.freecam)
    bFreecam.Text = "Свободная камера: "..(st.freecam and "ВКЛ" or "ВЫКЛ")
    btnOn(bFreecam, st.freecam)
end)
bUnlockCam.MouseButton1Click:Connect(function()
    setUnlockCam(not st.unlockCam)
    bUnlockCam.Text = "Вид от 3-го лица: "..(st.unlockCam and "ВКЛ" or "ВЫКЛ")
    btnOn(bUnlockCam, st.unlockCam)
end)
bRejoin.MouseButton1Click:Connect(function() rejoin() end)
bHop.MouseButton1Click:Connect(function() serverHop() end)
bAntiAfk.MouseButton1Click:Connect(function()
    st.antiAfk = not st.antiAfk
    bAntiAfk.Text = "Анти-АФК: "..(st.antiAfk and "ВКЛ" or "ВЫКЛ")
    btnOn(bAntiAfk, st.antiAfk)
end)
bCopy.MouseButton1Click:Connect(function() copyJob() end)

-- ШЕСТЕРЁНКА
gearP = Instance.new("Frame", mGui)
gearP.Size = UDim2.new(0,140,0,82)
gearP.Position = UDim2.new(0, 326, 0, 35)
gearP.BackgroundColor3 = C.PANEL
gearP.BorderSizePixel = 0
gearP.Visible = false
gearP.ZIndex = 15
Instance.new("UICorner", gearP).CornerRadius = UDim.new(0,8)
local gst = Instance.new("UIStroke", gearP)
gst.Color = C.W; gst.Thickness = 1
drag(gearP)

local gTitle = Instance.new("TextLabel", gearP)
gTitle.Size = UDim2.new(1,0,0,18)
gTitle.Position = UDim2.new(0,6,0,2)
gTitle.BackgroundTransparency = 1
gTitle.Text = "Настройки"
gTitle.Font = Enum.Font.SourceSansBold
gTitle.TextSize = 12
gTitle.TextColor3 = C.W

local bFpsP = mkBtn(gearP, "ФПС/Пинг: ВЫКЛ", 4, 22, 132, 22)
local bAntiK = mkBtn(gearP, "Антикик: ВЫКЛ", 4, 48, 132, 22)

gearBtn.MouseButton1Click:Connect(function() gearP.Visible = not gearP.Visible end)

infoB = Instance.new("Frame", mGui)
infoB.Size = UDim2.new(0,135,0,24)
infoB.Position = UDim2.new(1,-145,0,10)
infoB.BackgroundColor3 = C.PANEL
infoB.BackgroundTransparency = 0.15
infoB.BorderSizePixel = 0
infoB.Active = true
infoB.Visible = false
infoB.ZIndex = 15
Instance.new("UICorner", infoB).CornerRadius = UDim.new(0,7)
drag(infoB)

local infoL = Instance.new("TextLabel", infoB)
infoL.Size = UDim2.new(1,-6,1,-2)
infoL.Position = UDim2.new(0,3,0,1)
infoL.BackgroundTransparency = 1
infoL.Text = "FPS: -- | Ping: -- ms"
infoL.Font = Enum.Font.SourceSansBold
infoL.TextSize = 12
infoL.TextColor3 = C.W

local fpsEnabled = false
task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsEnabled then
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            infoL.Text = "FPS: "..math.floor(1/RS.RenderStepped:Wait()).." | Ping: "..(ok and math.floor(ping) or 0).." ms"
        end
    end
end)

bFpsP.MouseButton1Click:Connect(function()
    fpsEnabled = not fpsEnabled
    bFpsP.Text = "ФПС/Пинг: "..(fpsEnabled and "ВКЛ" or "ВЫКЛ")
    btnOn(bFpsP, fpsEnabled)
    infoB.Visible = fpsEnabled
end)

local antiOn = false
bAntiK.MouseButton1Click:Connect(function()
    antiOn = not antiOn
    bAntiK.Text = "Антикик: "..(antiOn and "ВКЛ" or "ВЫКЛ")
    btnOn(bAntiK, antiOn)
    if antiOn then pcall(function() LP.Kick = function() end end) end
end)

LP.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5)
    task.wait(0.2)
    if st.noclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    if st.fire then st.fireEmit = nil; task.wait(0.1); setFire(true) end
    if st.fly then st.flyVel, st.flyForce, st.flyGyro = nil, nil, nil; setFly(true) end
    if st.hammer then giveHammer() end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp or not keyOK then return end
    if i.KeyCode == Enum.KeyCode.RightControl then
        if isOpen then closeM() else openM() end
    end
end)

selTab("player")

if keyOK then
    blur.Enabled = false
    if ps then ps:Destroy(); ps = nil end
    openM()
    selTab("player")
else
    showPass()
end

print("[ADMIN_SOFT1 v10] Загружен | Atmosphere fix | ☯")
