-- ============================================================
--  ADMIN_SOFT1.lua — Red/White UI, Snow, Dead Rails Fly, Ban Hammer
--  Вкладки: 👤 1. ИГРОК | 🎯 2. СОФТ | 😈 3. СЕКРЕТ
--  Ключ: САНТА_123 | Меню: RightCtrl / 🔥
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local IMAGES = {
    BACKGROUND = "",
    TAB_PLAYER = "",
    TAB_SOFT   = "",
    TAB_SECRET = "",
}

for _, name in ipairs({"PasswordScreen", "SoftMenu", "SnowGui", "CrosshairGui"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end
local oldBlur = Lighting:FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end

local blur = Instance.new("BlurEffect")
blur.Size = 18; blur.Enabled = true; blur.Parent = Lighting

local COL = {
    BG_BLACK    = Color3.fromRGB(0, 0, 0),
    BG_PANEL    = Color3.fromRGB(12, 6, 8),
    RED_DARK    = Color3.fromRGB(110, 15, 20),
    RED_BTN     = Color3.fromRGB(180, 25, 30),
    RED_ACTIVE  = Color3.fromRGB(240, 50, 55),
    WHITE       = Color3.fromRGB(255, 255, 255),
}

-- ============================================================
--  СНЕГ
-- ============================================================
local snowGui = Instance.new("ScreenGui", playerGui)
snowGui.Name = "SnowGui"
snowGui.ResetOnSpawn = false
snowGui.IgnoreGuiInset = true
snowGui.DisplayOrder = 0

local snowflakes = {}
for i = 1, 70 do
    local f = Instance.new("Frame", snowGui)
    local sz = math.random(2, 4)
    f.Size = UDim2.new(0, sz, 0, sz)
    f.BackgroundColor3 = COL.WHITE
    f.BorderSizePixel = 0
    f.BackgroundTransparency = math.random(10, 50) / 100
    f.Position = UDim2.new(math.random(), 0, -0.05, 0)
    f.ZIndex = 1
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    table.insert(snowflakes, {
        frame = f,
        speed = math.random(40, 120) / 100,
        drift = (math.random(-20, 20)) / 100,
    })
end

RunService.RenderStepped:Connect(function(dt)
    for _, s in ipairs(snowflakes) do
        local p = s.frame.Position
        local newY = p.Y.Scale + s.speed * dt
        local newX = p.X.Scale + s.drift * dt
        if newY > 1.05 then newY = -0.05; newX = math.random() end
        if newX > 1.05 then newX = 0 end
        if newX < -0.05 then newX = 1 end
        s.frame.Position = UDim2.new(newX, 0, newY, 0)
    end
end)

-- ============================================================
--  ПАРОЛЬ
-- ============================================================
local passwordScreen = Instance.new("ScreenGui", playerGui)
passwordScreen.Name = "PasswordScreen"; passwordScreen.ResetOnSpawn = false
passwordScreen.DisplayOrder = 20

local pframe = Instance.new("Frame", passwordScreen)
pframe.AnchorPoint = Vector2.new(0.5, 0.5)
pframe.Position = UDim2.new(0.5,0,0.5,0)
pframe.Size = UDim2.new(0,250,0,120)
pframe.BackgroundColor3 = COL.BG_PANEL
pframe.BorderSizePixel = 0
Instance.new("UICorner", pframe).CornerRadius = UDim.new(0, 12)
local pstroke = Instance.new("UIStroke", pframe); pstroke.Color = COL.WHITE; pstroke.Thickness = 1.5

local textLabel = Instance.new("TextLabel", pframe)
textLabel.Size = UDim2.new(1,0,0,36); textLabel.BackgroundTransparency = 1
textLabel.Text = "Введите ключ:"; textLabel.Font = Enum.Font.SourceSansBold
textLabel.TextSize = 20; textLabel.TextColor3 = COL.WHITE

local textBox = Instance.new("TextBox", pframe)
textBox.Size = UDim2.new(1, -20, 0, 34); textBox.Position = UDim2.new(0,10,0,42)
textBox.ClearTextOnFocus = false; textBox.Text = ""; textBox.PlaceholderText = "САНТА_123"
textBox.Font = Enum.Font.SourceSans; textBox.TextSize = 18
textBox.TextColor3 = COL.WHITE; textBox.BackgroundColor3 = COL.RED_DARK
textBox.BorderSizePixel = 0; Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 8)

local infoLabel = Instance.new("TextLabel", pframe)
infoLabel.Size = UDim2.new(1,0,0,30); infoLabel.Position = UDim2.new(0,0,1,-30)
infoLabel.BackgroundTransparency = 1; infoLabel.Text = ""
infoLabel.Font = Enum.Font.SourceSansItalic; infoLabel.TextSize = 15
infoLabel.TextColor3 = COL.RED_ACTIVE

local correctKey = "санта_123"
local keyAccepted = _G.__softKeyAccepted == true

local menuGui, menuFrame, floatingBtn, infoBox, gearPanel
local menuOpen = false

local function openMenu()
    if not menuGui then return end
    menuGui.Enabled = true
    if menuFrame then menuFrame.Visible = true end
    if floatingBtn then floatingBtn.Visible = false end
    menuOpen = true
end
local function closeMenu()
    if not menuGui then return end
    if menuFrame then menuFrame.Visible = false end
    if gearPanel then gearPanel.Visible = false end
    if floatingBtn then floatingBtn.Visible = true end
    menuOpen = false
end

textBox.FocusLost:Connect(function(enterPressed)
    if not enterPressed then return end
    if textBox.Text:lower() == correctKey then
        keyAccepted = true; _G.__softKeyAccepted = true
        blur.Enabled = false; passwordScreen:Destroy(); openMenu()
    else
        infoLabel.Text = "Неверный ключ!"
        task.wait(1.5); infoLabel.Text = ""; textBox.Text = ""
    end
end)

local function makeDraggable(fr, handle)
    local target = handle or fr
    local dragging, dragInput, dragStart, startPos
    target.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = fr.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    target.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            fr.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ============================================================
--  ГЛАВНОЕ МЕНЮ
-- ============================================================
menuGui = Instance.new("ScreenGui", playerGui)
menuGui.Name = "SoftMenu"; menuGui.ResetOnSpawn = false; menuGui.Enabled = false
menuGui.DisplayOrder = 10

local MAIN_W, MAIN_H = 310, 340
menuFrame = Instance.new("Frame", menuGui)
menuFrame.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
menuFrame.Position = UDim2.new(0, 12, 0, 35)
menuFrame.BackgroundColor3 = COL.BG_BLACK
menuFrame.BorderSizePixel = 0; menuFrame.Active = true
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 12)
local mstroke = Instance.new("UIStroke", menuFrame); mstroke.Color = COL.WHITE; mstroke.Thickness = 1.5

local topBar = Instance.new("Frame", menuFrame)
topBar.Size = UDim2.new(1, 0, 0, 30)
topBar.BackgroundColor3 = COL.RED_DARK
topBar.BorderSizePixel = 0
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)
makeDraggable(menuFrame, topBar)

local titleLabel = Instance.new("TextLabel", topBar)
titleLabel.Size = UDim2.new(1, -70, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 15
titleLabel.TextColor3 = COL.WHITE
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "SOFT MENU"

local gearBtn = Instance.new("TextButton", topBar)
gearBtn.Size = UDim2.new(0, 22, 0, 22); gearBtn.Position = UDim2.new(1, -50, 0, 4)
gearBtn.BackgroundColor3 = COL.RED_BTN; gearBtn.BorderSizePixel = 0
gearBtn.Text = "⚙"; gearBtn.Font = Enum.Font.SourceSansBold; gearBtn.TextSize = 14
gearBtn.TextColor3 = COL.WHITE
Instance.new("UICorner", gearBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 22, 0, 22); closeBtn.Position = UDim2.new(1, -25, 0, 4)
closeBtn.BackgroundColor3 = COL.RED_ACTIVE; closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"; closeBtn.Font = Enum.Font.SourceSansBold; closeBtn.TextSize = 13
closeBtn.TextColor3 = COL.WHITE
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(closeMenu)

floatingBtn = Instance.new("TextButton", menuGui)
floatingBtn.Size = UDim2.new(0, 38, 0, 38); floatingBtn.Position = UDim2.new(0, 10, 0.5, -19)
floatingBtn.BackgroundColor3 = COL.RED_BTN; floatingBtn.BorderSizePixel = 0
floatingBtn.Text = "🔥"; floatingBtn.Font = Enum.Font.SourceSansBold
floatingBtn.TextSize = 20; floatingBtn.TextColor3 = COL.WHITE
floatingBtn.Visible = false; floatingBtn.Active = true
Instance.new("UICorner", floatingBtn).CornerRadius = UDim.new(0, 8)
local fstroke = Instance.new("UIStroke", floatingBtn); fstroke.Color = COL.WHITE; fstroke.Thickness = 1.5
floatingBtn.MouseButton1Click:Connect(openMenu)
makeDraggable(floatingBtn)

-- ===== ВКЛАДКИ =====
local SIDE_W = 94
local sideBar = Instance.new("Frame", menuFrame)
sideBar.Size = UDim2.new(0, SIDE_W, 1, -30)
sideBar.Position = UDim2.new(0, 0, 0, 30)
sideBar.BackgroundColor3 = COL.BG_PANEL
sideBar.BorderSizePixel = 0
sideBar.ZIndex = 3

local content = Instance.new("Frame", menuFrame)
content.Size = UDim2.new(1, -SIDE_W, 1, -30)
content.Position = UDim2.new(0, SIDE_W, 0, 30)
content.BackgroundColor3 = COL.BG_BLACK
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.ZIndex = 2

if IMAGES.BACKGROUND ~= "" then
    local bg = Instance.new("ImageLabel", content)
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundTransparency = 1
    bg.Image = "rbxassetid://" .. IMAGES.BACKGROUND
    bg.ImageTransparency = 0.45
    bg.ScaleType = Enum.ScaleType.Crop
    bg.ZIndex = 1
end

local tabs = {}
local activeTabId = nil

local function selectTab(id)
    activeTabId = id
    for _, t in ipairs(tabs) do
        local on = (t.id == id)
        t.panel.Visible = on
        t.btn.BackgroundColor3 = on and COL.RED_DARK or COL.BG_PANEL
        local ul = t.btn:FindFirstChild("Underline")
        if ul then ul.BackgroundTransparency = on and 0 or 0.65 end
    end
end

local function createTab(id, emoji, label, imgId)
    local btn = Instance.new("TextButton", sideBar)
    local idx = #tabs
    btn.Size = UDim2.new(1, 0, 0, 78)
    btn.Position = UDim2.new(0, 0, 0, idx * 78 + 2)
    btn.BackgroundColor3 = COL.BG_PANEL
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Text = ""
    btn.ZIndex = 4
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    if imgId ~= "" then
        local img = Instance.new("ImageLabel", btn)
        img.Size = UDim2.new(0, 38, 0, 38)
        img.Position = UDim2.new(0.5, -19, 0, 6)
        img.BackgroundTransparency = 1
        img.Image = "rbxassetid://" .. imgId
        img.ScaleType = Enum.ScaleType.Fit
        img.ZIndex = 5
    else
        local ic = Instance.new("TextLabel", btn)
        ic.Size = UDim2.new(1, 0, 0, 38)
        ic.Position = UDim2.new(0, 0, 0, 6)
        ic.BackgroundTransparency = 1; ic.Font = Enum.Font.SourceSansBold
        ic.TextSize = 26; ic.TextColor3 = COL.WHITE; ic.Text = emoji
        ic.ZIndex = 5
    end

    local lb = Instance.new("TextLabel", btn)
    lb.Size = UDim2.new(1, -4, 0, 26)
    lb.Position = UDim2.new(0, 2, 0, 48)
    lb.BackgroundTransparency = 1; lb.Font = Enum.Font.SourceSansBold
    lb.TextSize = 10; lb.TextColor3 = COL.WHITE; lb.Text = label
    lb.TextWrapped = true
    lb.ZIndex = 5

    local uline = Instance.new("Frame", btn)
    uline.Size = UDim2.new(0.8, 0, 0, 2)
    uline.Position = UDim2.new(0.1, 0, 1, -3)
    uline.BackgroundColor3 = COL.WHITE
    uline.BorderSizePixel = 0
    uline.Name = "Underline"
    uline.BackgroundTransparency = 0.65
    uline.ZIndex = 5

    local panel = Instance.new("Frame", content)
    panel.Size = UDim2.new(1, 0, 1, 0)
    panel.BackgroundTransparency = 1
    panel.Visible = false
    panel.ZIndex = 3

    table.insert(tabs, {id = id, btn = btn, panel = panel})
    btn.MouseButton1Click:Connect(function() selectTab(id) end)
    btn.Activated:Connect(function() selectTab(id) end)
    return panel
end

local panelPlayer = createTab("player", "👤", "1. ИГРОК", IMAGES.TAB_PLAYER)
local panelSoft = createTab("soft", "🎯", "2. СОФТ", IMAGES.TAB_SOFT)
local panelSecret = createTab("secret", "😈", "3. СЕКРЕТ", IMAGES.TAB_SECRET)

-- ===== КНОПКИ =====
local function makeBtn(parent, text, x, y, w, h)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0, w or 100, 0, h or 21)
    b.Position = UDim2.new(0, x or 4, 0, y or 4)
    b.BackgroundColor3 = COL.RED_BTN
    b.BorderSizePixel = 0
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 10
    b.TextColor3 = COL.WHITE
    b.Text = text
    b.Active = true
    b.ZIndex = 4
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", b)
    stroke.Color = COL.WHITE
    stroke.Thickness = 1
    stroke.Transparency = 0.3

    local ul = Instance.new("Frame", b)
    ul.Name = "Underline"
    ul.Size = UDim2.new(0.85, 0, 0, 1.5)
    ul.Position = UDim2.new(0.075, 0, 1, -2)
    ul.BackgroundColor3 = COL.WHITE
    ul.BorderSizePixel = 0
    ul.ZIndex = 5

    return b
end

local function setBtnStyle(b, on)
    b.BackgroundColor3 = on and COL.RED_ACTIVE or COL.RED_BTN
    local ul = b:FindFirstChild("Underline")
    if ul then ul.BackgroundTransparency = on and 0 or 0.2 end
end

-- ===== СОСТОЯНИЯ =====
local godOn, noclipOn, flyOn, invisibleOn, fireBehindOn, fpsBoostOn = false, false, false, false, false, false
local espOn, crosshairOn, aimbotOn, triggerbotOn, infAmmoOn = false, false, false, false, false
local banHammerOn = false
local walkSpeed, jumpPower = 16, 50
local flySpeed = 65
local flyVertSpeed = 45
local noclipConn
local flyVel, flyForce, flyGyro
local flyUpHeld, flyDownHeld = false, false
local fireEmitter
local espObjects = {}
local savedParticles = {}
local crosshairGui
local invisibleSaved = {}

local antiKickEnabled = false
local antiKickInstalled = false
local function installAntiKick()
    if antiKickInstalled then return end
    antiKickInstalled = true
    pcall(function()
        if hookmetamethod and getnamecallmethod then
            local old
            old = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if antiKickEnabled and (method == "Kick" or method == "kick") then return end
                return old(self, ...)
            end)
        end
    end)
    pcall(function() localPlayer.Kick = function() end end)
end

local fps = 0
local frameCount = 0
local lastFpsTime = tick()
RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastFpsTime >= 1 then fps = frameCount; frameCount = 0; lastFpsTime = now end
end)
local function getPing()
    local ok, val = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(val) == "number" then return math.floor(val) end
    return 0
end

-- ===== ПОЛЁТ =====
local flyUpBtn = Instance.new("TextButton", menuGui)
flyUpBtn.Size = UDim2.new(0,42,0,42); flyUpBtn.Position = UDim2.new(1,-96,1,-116)
flyUpBtn.BackgroundColor3 = COL.RED_BTN; flyUpBtn.BorderSizePixel = 0
flyUpBtn.Text = "⬆"; flyUpBtn.Font = Enum.Font.SourceSansBold; flyUpBtn.TextSize = 22; flyUpBtn.TextColor3 = COL.WHITE
flyUpBtn.Visible = false; Instance.new("UICorner", flyUpBtn).CornerRadius = UDim.new(0,21)

local flyDownBtn = Instance.new("TextButton", menuGui)
flyDownBtn.Size = UDim2.new(0,42,0,42); flyDownBtn.Position = UDim2.new(1,-96,1,-64)
flyDownBtn.BackgroundColor3 = COL.RED_BTN; flyDownBtn.BorderSizePixel = 0
flyDownBtn.Text = "⬇"; flyDownBtn.Font = Enum.Font.SourceSansBold; flyDownBtn.TextSize = 22; flyDownBtn.TextColor3 = COL.WHITE
flyDownBtn.Visible = false; Instance.new("UICorner", flyDownBtn).CornerRadius = UDim.new(0,21)

flyUpBtn.MouseButton1Down:Connect(function() flyUpHeld = true end)
flyUpBtn.MouseButton1Up:Connect(function() flyUpHeld = false end)
flyUpBtn.MouseLeave:Connect(function() flyUpHeld = false end)
flyDownBtn.MouseButton1Down:Connect(function() flyDownHeld = true end)
flyDownBtn.MouseButton1Up:Connect(function() flyDownHeld = false end)
flyDownBtn.MouseLeave:Connect(function() flyDownHeld = false end)

local controls = nil
pcall(function()
    local pm = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"))
    controls = pm:GetControls()
end)

local function toggleFly(s)
    local c = localPlayer.Character
    if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    flyOn = s
    if s then
        flyUpBtn.Visible = true; flyDownBtn.Visible = true
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        flyForce = Instance.new("BodyForce", rp)
        flyForce.Force = Vector3.new(0, rp.AssemblyMass * Workspace.Gravity, 0)
        flyVel = Instance.new("BodyVelocity", rp)
        flyVel.Velocity = Vector3.new(0,0,0); flyVel.MaxForce = Vector3.new(5e4, 5e4, 5e4)
        flyGyro = Instance.new("BodyGyro", rp)
        flyGyro.P = 3e3; flyGyro.MaxTorque = Vector3.new(0, 5e4, 0); flyGyro.CFrame = rp.CFrame
        h.WalkSpeed = 0
    else
        flyUpBtn.Visible = false; flyDownBtn.Visible = false
        if flyForce then flyForce:Destroy(); flyForce = nil end
        if flyVel then flyVel:Destroy(); flyVel = nil end
        if flyGyro then flyGyro:Destroy(); flyGyro = nil end
        h.WalkSpeed = walkSpeed
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end
    end
end

RunService.Heartbeat:Connect(function()
    if flyOn and flyVel and flyGyro then
        local c = localPlayer.Character
        if not c then return end
        local rp = c:FindFirstChild("HumanoidRootPart")
        if not rp then return end
        if flyForce then flyForce.Force = Vector3.new(0, rp.AssemblyMass * Workspace.Gravity, 0) end

        local mv = Vector3.new(0,0,0)
        if controls then
            local ok, v = pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv = v end
        end
        if mv.Magnitude < 0.01 and UserInputService.KeyboardEnabled then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv += Vector3.new(0,0,-1) end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv += Vector3.new(0,0,1) end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv += Vector3.new(-1,0,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv += Vector3.new(1,0,0) end
        end
        local cam = Workspace.CurrentCamera
        local wm = cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X, 0, mv.Z))
        if wm.Magnitude > 0.05 then wm = wm.Unit * flySpeed else wm = Vector3.new(0,0,0) end

        local vert = 0
        if flyUpHeld or UserInputService:IsKeyDown(Enum.KeyCode.Space) then vert = 1
        elseif flyDownHeld or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vert = -1 end
        flyVel.Velocity = wm + Vector3.new(0, vert * flyVertSpeed, 0)

        local pos = rp.Position
        local fl = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if fl.Magnitude < 0.01 then fl = Vector3.new(0,0,-1) end
        flyGyro.CFrame = CFrame.lookAt(pos, pos + fl.Unit)
    end
end)

-- ===== NOCLIP =====
local function toggleNoclip(s)
    noclipOn = s
    if s then
        if noclipConn then return end
        noclipConn = RunService.Stepped:Connect(function()
            if not noclipOn then return end
            local c = localPlayer.Character
            if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        local c = localPlayer.Character
        if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end

-- ===== НЕВИДИМОСТЬ =====
local function toggleInvisible(s)
    invisibleOn = s
    local c = localPlayer.Character
    if not c then return end
    if s then
        invisibleSaved = {}
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                invisibleSaved[p] = p.Transparency
                p.Transparency = 1
            elseif p:IsA("Decal") then
                invisibleSaved[p] = p.Transparency
                p.Transparency = 1
            end
        end
    else
        for p, tr in pairs(invisibleSaved) do
            if p and p.Parent then p.Transparency = tr end
        end
        invisibleSaved = {}
    end
end

-- ===== ОГОНЬ СЗАДИ =====
local function toggleFireBehind(s)
    fireBehindOn = s
    local c = localPlayer.Character
    if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart")
    if not rp then return end
    if s then
        if fireEmitter then fireEmitter:Destroy() end
        local attach = Instance.new("Attachment", rp)
        attach.Position = Vector3.new(0, 0, 2.5)
        local fire = Instance.new("ParticleEmitter")
        fire.Name = "FireBehind"
        fire.Texture = "rbxassetid://243660358"
        fire.Rate = 45
        fire.Lifetime = NumberRange.new(0.4, 0.8)
        fire.Speed = NumberRange.new(2, 5)
        fire.SpreadAngle = Vector2.new(25, 25)
        fire.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 0)})
        fire.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 50)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 0))
        })
        fire.LightEmission = 1
        fire.Parent = attach
        fireEmitter = fire
    else
        if fireEmitter then fireEmitter:Destroy(); fireEmitter = nil end
    end
end

-- ===== ФПС БУСТ =====
local function toggleFpsBoost(s)
    fpsBoostOn = s
    if s then
        savedParticles = {}
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
                table.insert(savedParticles, {obj = d, enabled = d.Enabled})
                pcall(function() d.Enabled = false end)
            end
        end
    else
        for _, item in ipairs(savedParticles) do
            if item.obj and item.obj.Parent then pcall(function() item.obj.Enabled = item.enabled end) end
        end
        savedParticles = {}
    end
end

-- ===== БАН ХАММЕР =====
local BAN_RADIUS = 15
local BAN_COOLDOWN = 1.5
local lastHammerStrike = 0
local doBanHammerStrike

local function buildHammerModel(parent)
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.4, 4.2, 0.4)
    handle.Color = Color3.fromRGB(18, 18, 18)
    handle.Material = Enum.Material.Metal
    handle.CanCollide = false
    handle.CFrame = CFrame.new(0, 0, 0)
    handle.Parent = parent

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Shape = Enum.PartType.Cylinder
    head.Size = Vector3.new(2.8, 2.3, 2.3)
    head.Color = Color3.fromRGB(35, 80, 190)
    head.Material = Enum.Material.Metal
    head.CanCollide = false
    head.CFrame = handle.CFrame * CFrame.new(0, 2.2, 0)
    head.Parent = parent

    local band1 = Instance.new("Part")
    band1.Name = "Band1"
    band1.Shape = Enum.PartType.Cylinder
    band1.Size = Vector3.new(0.45, 2.55, 2.55)
    band1.Color = Color3.fromRGB(45, 45, 52)
    band1.Material = Enum.Material.Metal
    band1.CanCollide = false
    band1.CFrame = handle.CFrame * CFrame.new(1.35, 2.2, 0)
    band1.Parent = parent

    local band2 = band1:Clone()
    band2.Name = "Band2"
    band2.CFrame = handle.CFrame * CFrame.new(-1.35, 2.2, 0)
    band2.Parent = parent

    local spikePos = {
        {0.3, -1.6, 0, 0}, {-0.3, -1.6, 0, 180},
        {0.3, -0.8, 0, 0}, {-0.3, -0.8, 0, 180},
        {0.3, 0.0, 0, 0}, {-0.3, 0.0, 0, 180},
        {0.3, 0.8, 0, 0}, {-0.3, 0.8, 0, 180},
        {0.3, 1.6, 0, 0}, {-0.3, 1.6, 0, 180},
    }
    for i, sp in ipairs(spikePos) do
        local spike = Instance.new("Part")
        spike.Name = "Spike"..i
        spike.Size = Vector3.new(0.6, 0.15, 0.15)
        spike.Color = Color3.fromRGB(10, 10, 10)
        spike.Material = Enum.Material.Metal
        spike.CanCollide = false
        spike.CFrame = handle.CFrame * CFrame.new(sp[1], sp[2], sp[3]) * CFrame.Angles(0, 0, math.rad(sp[4]))
        spike.Parent = parent
    end

    for _, p in ipairs(parent:GetChildren()) do
        if p:IsA("BasePart") and p ~= handle then
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = handle
            weld.Part1 = p
            weld.Parent = handle
        end
    end
    return handle
end

local function createBanHammerTool()
    local bp = localPlayer:FindFirstChildOfClass("Backpack")
    if not bp then return end
    local old1 = bp:FindFirstChild("Бан Хаммер")
    if old1 then old1:Destroy() end
    if localPlayer.Character then
        local old2 = localPlayer.Character:FindFirstChild("Бан Хаммер")
        if old2 then old2:Destroy() end
    end
    local tool = Instance.new("Tool")
    tool.Name = "Бан Хаммер"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    buildHammerModel(tool)
    tool.Parent = bp
    tool.Activated:Connect(function()
        if banHammerOn then doBanHammerStrike() end
    end)
    return tool
end

local function removeBanHammerTool()
    local bp = localPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        local t = bp:FindFirstChild("Бан Хаммер")
        if t then t:Destroy() end
    end
    if localPlayer.Character then
        local t = localPlayer.Character:FindFirstChild("Бан Хаммер")
        if t then t:Destroy() end
    end
end

local function createBanZone(centerPos)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {localPlayer.Character}
    local hit = Workspace:Raycast(centerPos + Vector3.new(0, 3, 0), Vector3.new(0, -60, 0), rayParams)
    local yPos = hit and (hit.Position.Y + 0.15) or (centerPos.Y - 2.7)

    local part = Instance.new("Part")
    part.Name = "BanZone"
    part.Shape = Enum.PartType.Cylinder
    part.Size = Vector3.new(0.2, BAN_RADIUS * 2, BAN_RADIUS * 2)
    part.Orientation = Vector3.new(0, 0, 90)
    part.Position = Vector3.new(centerPos.X, yPos, centerPos.Z)
    part.Color = Color3.fromRGB(255, 30, 30)
    part.Material = Enum.Material.Neon
    part.Transparency = 0.45
    part.Anchored = true
    part.CanCollide = false
    part.CastShadow = false
    part.Parent = Workspace
    return part
end

local function killPlayersInRadius(center, radius)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local tHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if tHrp then
                local dx = tHrp.Position.X - center.X
                local dz = tHrp.Position.Z - center.Z
                local dist = math.sqrt(dx*dx + dz*dz)
                if dist <= radius then
                    local h = p.Character:FindFirstChildOfClass("Humanoid")
                    if h then
                        pcall(function() h.Health = 0 end)
                        pcall(function() h:ChangeState(Enum.HumanoidStateType.Dead) end)
                    end
                end
            end
        end
    end
end

local function playHammerAnimation(hrp)
    local model = Instance.new("Model")
    model.Name = "BanHammerAnim"
    model.Parent = Workspace
    local handle = buildHammerModel(model)
    model.PrimaryPart = handle

    local baseCF = hrp.CFrame * CFrame.new(0, 2.2, -2.2)
    local raisedCF = baseCF * CFrame.Angles(math.rad(-75), 0, 0)
    local struckCF = baseCF * CFrame.new(0, -1.2, -1) * CFrame.Angles(math.rad(65), 0, 0)

    model:PivotTo(raisedCF)
    task.wait(0.12)
    model:PivotTo(struckCF)
    task.wait(0.08)
    model:Destroy()
end

doBanHammerStrike = function()
    if not banHammerOn then return end
    local now = tick()
    if now - lastHammerStrike < BAN_COOLDOWN then return end
    lastHammerStrike = now

    local c = localPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local center = hrp.Position
    task.spawn(function()
        playHammerAnimation(hrp)
    end)
    task.delay(0.2, function()
        local zone = createBanZone(center)
        task.spawn(function()
            for i = 1, 10 do
                killPlayersInRadius(center, BAN_RADIUS)
                task.wait(0.1)
            end
            if zone and zone.Parent then zone:Destroy() end
        end)
    end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if banHammerOn and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        doBanHammerStrike()
    end
end)

-- ===== ESP =====
local function clearESP()
    for _, o in pairs(espObjects) do if o and o.Destroy then o:Destroy() end end
    espObjects = {}
end

local function updateESP()
    clearESP()
    if not espOn then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local hl = Instance.new("Highlight", menuGui)
            hl.Adornee = p.Character
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = COL.WHITE
            table.insert(espObjects, hl)

            for _, part in ipairs(p.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    local box = Instance.new("BoxHandleAdornment", menuGui)
                    box.Adornee = part
                    box.Size = part.Size + Vector3.new(0.35, 0.35, 0.35)
                    box.AlwaysOnTop = true
                    box.ZIndex = 5
                    box.Transparency = 0.15
                    box.Color3 = COL.WHITE
                    table.insert(espObjects, box)
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if espOn then updateESP() end
    end
end)

-- ===== КРЕСТНЫЙ ПРИЦЕЛ =====
local function toggleCrosshair(s)
    crosshairOn = s
    if s then
        if crosshairGui then crosshairGui:Destroy() end
        crosshairGui = Instance.new("ScreenGui", playerGui)
        crosshairGui.Name = "CrosshairGui"
        crosshairGui.ResetOnSpawn = false
        crosshairGui.IgnoreGuiInset = true
        crosshairGui.DisplayOrder = 15

        local function line(w, h, pos)
            local f = Instance.new("Frame", crosshairGui)
            f.Size = UDim2.new(0, w, 0, h)
            f.Position = pos
            f.BackgroundColor3 = COL.WHITE
            f.BorderSizePixel = 0
            f.BackgroundTransparency = 0.1
            return f
        end
        line(2, 10, UDim2.new(0.5, -1, 0.5, -16))
        line(2, 10, UDim2.new(0.5, -1, 0.5, 6))
        line(10, 2, UDim2.new(0.5, -16, 0.5, -1))
        line(10, 2, UDim2.new(0.5, 6, 0.5, -1))
    else
        if crosshairGui then crosshairGui:Destroy(); crosshairGui = nil end
    end
end

-- ===== АИМБОТ / ТРИГГЕРБОТ =====
local function getClosestPlayerToCrosshair(maxDist)
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local center = cam.CFrame.Position
    local look = cam.CFrame.LookVector
    local best, bestDot = nil, -1
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local head = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
            if head then
                local dist = (head.Position - center).Magnitude
                if dist <= maxDist then
                    local dir = (head.Position - center).Unit
                    local dot = dir:Dot(look)
                    if dot > bestDot and dot > 0.85 then best, bestDot = head, dot end
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if aimbotOn then
        local target = getClosestPlayerToCrosshair(500)
        if target then
            local cam = Workspace.CurrentCamera
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target.Position)
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if triggerbotOn then
        local target = getClosestPlayerToCrosshair(300)
        if target then
            local c = localPlayer.Character
            local tool = c and c:FindFirstChildOfClass("Tool")
            if tool then pcall(function() tool:Activate() end) end
        end
    end
end)

-- ===== БЕСК. ПАТРОНЫ =====
task.spawn(function()
    while true do
        task.wait(0.2)
        if infAmmoOn then
            local c = localPlayer.Character
            local containers = {}
            if c then table.insert(containers, c) end
            local bp = localPlayer:FindFirstChildOfClass("Backpack")
            if bp then table.insert(containers, bp) end
            for _, cont in ipairs(containers) do
                for _, d in ipairs(cont:GetDescendants()) do
                    if (d:IsA("IntValue") or d:IsA("NumberValue")) then
                        local n = d.Name:lower()
                        if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("patron") or n:find("бк") or n:find("bullet") then
                            pcall(function() d.Value = 9999 end)
                        end
                    elseif d:IsA("StringValue") then
                        local n = d.Name:lower()
                        if n:find("ammo") or n:find("clip") or n:find("mag") then
                            pcall(function() d.Value = "9999" end)
                        end
                    end
                end
            end
            local tool = c and c:FindFirstChildOfClass("Tool")
            if tool then
                for attr, _ in pairs(tool:GetAttributes()) do
                    local la = attr:lower()
                    if la:find("ammo") or la:find("clip") or la:find("mag") then
                        pcall(function() tool:SetAttribute(attr, 9999) end)
                    end
                end
            end
        end
    end
end)

-- ===== ГЛАВНЫЙ ЦИКЛ =====
RunService.Heartbeat:Connect(function()
    local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
    if h then
        if godOn then
            h.Health = h.MaxHealth
            h.BreakJointsOnDeath = false
        end
        if not flyOn and h.WalkSpeed ~= walkSpeed then h.WalkSpeed = walkSpeed end
        if flyOn and h.WalkSpeed ~= 0 then h.WalkSpeed = 0 end
        if h.UseJumpPower then
            if h.JumpPower ~= jumpPower then h.JumpPower = jumpPower end
        else
            local jumpH = math.sqrt(2 * Workspace.Gravity * (jumpPower / 50))
            if h.JumpHeight ~= jumpH then h.JumpHeight = jumpH end
        end
    end
end)

-- ===== ТЕЛЕПОРТ =====
local function teleportChar(dest)
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not char then return false end
    local cf = CFrame.new(dest)
    pcall(function() char:PivotTo(cf) end)
    pcall(function() hrp.CFrame = cf end)
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    task.wait(0.05)
    if (hrp.Position - dest).Magnitude > 10 then
        pcall(function() char:PivotTo(cf) end)
        pcall(function() hrp.CFrame = cf end)
    end
    return true
end

local function teleportToCursor()
    local cam = Workspace.CurrentCamera
    local char = localPlayer.Character
    if not cam or not char then return end
    local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    local hit = Workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
    if hit then teleportChar(hit.Position + Vector3.new(0, 3, 0)) end
end

local function tpAllToMe()
    local c = localPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local tHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if tHrp then
                local dest = hrp.CFrame * CFrame.new(math.random(-4,4), 0, math.random(-4,4))
                pcall(function() p.Character:PivotTo(dest) end)
                pcall(function() tHrp.CFrame = dest end)
            end
        end
    end
end

local function killAll()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function() h.Health = 0 end)
                pcall(function() h:ChangeState(Enum.HumanoidStateType.Dead) end)
            end
        end
    end
end

local function slowAllTo5()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed = 5 end) end
        end
    end
end

local function leaveServer()
    pcall(function() localPlayer:Kick("Выход через меню") end)
end

-- ============================================================
--  ВКЛАДКА 1: 👤 1. ИГРОК
-- ============================================================
local CF_W = MAIN_W - SIDE_W - 8
local halfW = math.floor(CF_W / 2) - 4
local pY = 8

local btnGod = makeBtn(panelPlayer, "Бессмертие: ВЫКЛ", 5, pY, halfW, 22)
local btnNoclip = makeBtn(panelPlayer, "Ноуклип: ВЫКЛ", 5 + halfW + 4, pY, halfW, 22); pY += 26

local btnFly = makeBtn(panelPlayer, "Полёт: ВЫКЛ", 5, pY, halfW, 22)
local btnInvis = makeBtn(panelPlayer, "Невидимость: ВЫКЛ", 5 + halfW + 4, pY, halfW, 22); pY += 26

local btnFire = makeBtn(panelPlayer, "Огонь сзади: ВЫКЛ", 5, pY, halfW, 22)
local btnFps = makeBtn(panelPlayer, "Буст ФПС: ВЫКЛ", 5 + halfW + 4, pY, halfW, 22); pY += 26

local btnBanHammer = makeBtn(panelPlayer, "Бан Хаммер: НЕ ПОЛУЧЕН", 5, pY, CF_W - 10, 22); pY += 26

local spdL = Instance.new("TextLabel", panelPlayer)
spdL.Size = UDim2.new(0, halfW, 0, 22); spdL.Position = UDim2.new(0, 5, 0, pY)
spdL.BackgroundColor3 = COL.RED_DARK; spdL.BorderSizePixel = 0
spdL.Font = Enum.Font.SourceSansBold; spdL.TextSize = 10; spdL.TextColor3 = COL.WHITE
spdL.Text = "Скорость: 16"; spdL.ZIndex = 4
Instance.new("UICorner", spdL).CornerRadius = UDim.new(0, 6)

local spdB = Instance.new("TextBox", panelPlayer)
spdB.Size = UDim2.new(0, halfW, 0, 22); spdB.Position = UDim2.new(0, 5 + halfW + 4, 0, pY)
spdB.BackgroundColor3 = COL.RED_BTN; spdB.BorderSizePixel = 0
spdB.PlaceholderText = "12-500"; spdB.Text = ""; spdB.ClearTextOnFocus = false
spdB.Font = Enum.Font.SourceSans; spdB.TextSize = 10; spdB.TextColor3 = COL.WHITE
spdB.ZIndex = 4
Instance.new("UICorner", spdB).CornerRadius = UDim.new(0, 6); pY += 26

spdB.FocusLost:Connect(function()
    local v = tonumber(spdB.Text)
    if v then
        walkSpeed = math.clamp(math.floor(v), 12, 500)
        spdL.Text = "Скорость: " .. walkSpeed
        spdB.Text = ""
    end
end)

local jmpL = Instance.new("TextLabel", panelPlayer)
jmpL.Size = UDim2.new(0, halfW, 0, 22); jmpL.Position = UDim2.new(0, 5, 0, pY)
jmpL.BackgroundColor3 = COL.RED_DARK; jmpL.BorderSizePixel = 0
jmpL.Font = Enum.Font.SourceSansBold; jmpL.TextSize = 10; jmpL.TextColor3 = COL.WHITE
jmpL.Text = "Прыжок: 50"; jmpL.ZIndex = 4
Instance.new("UICorner", jmpL).CornerRadius = UDim.new(0, 6)

local jmpB = Instance.new("TextBox", panelPlayer)
jmpB.Size = UDim2.new(0, halfW, 0, 22); jmpB.Position = UDim2.new(0, 5 + halfW + 4, 0, pY)
jmpB.BackgroundColor3 = COL.RED_BTN; jmpB.BorderSizePixel = 0
jmpB.PlaceholderText = "50-500"; jmpB.Text = ""; jmpB.ClearTextOnFocus = false
jmpB.Font = Enum.Font.SourceSans; jmpB.TextSize = 10; jmpB.TextColor3 = COL.WHITE
jmpB.ZIndex = 4
Instance.new("UICorner", jmpB).CornerRadius = UDim.new(0, 6); pY += 26

jmpB.FocusLost:Connect(function()
    local v = tonumber(jmpB.Text)
    if v then
        jumpPower = math.clamp(math.floor(v), 50, 500)
        jmpL.Text = "Прыжок: " .. jumpPower
        jmpB.Text = ""
    end
end)

local flyL = Instance.new("TextLabel", panelPlayer)
flyL.Size = UDim2.new(0, halfW, 0, 22); flyL.Position = UDim2.new(0, 5, 0, pY)
flyL.BackgroundColor3 = COL.RED_DARK; flyL.BorderSizePixel = 0
flyL.Font = Enum.Font.SourceSansBold; flyL.TextSize = 10; flyL.TextColor3 = COL.WHITE
flyL.Text = "Скор. полёта: 65"; flyL.ZIndex = 4
Instance.new("UICorner", flyL).CornerRadius = UDim.new(0, 6)

local flyB = Instance.new("TextBox", panelPlayer)
flyB.Size = UDim2.new(0, halfW, 0, 22); flyB.Position = UDim2.new(0, 5 + halfW + 4, 0, pY)
flyB.BackgroundColor3 = COL.RED_BTN; flyB.BorderSizePixel = 0
flyB.PlaceholderText = "20-200"; flyB.Text = ""; flyB.ClearTextOnFocus = false
flyB.Font = Enum.Font.SourceSans; flyB.TextSize = 10; flyB.TextColor3 = COL.WHITE
flyB.ZIndex = 4
Instance.new("UICorner", flyB).CornerRadius = UDim.new(0, 6)

flyB.FocusLost:Connect(function()
    local v = tonumber(flyB.Text)
    if v then
        flySpeed = math.clamp(math.floor(v), 20, 200)
        flyL.Text = "Скор. полёта: " .. flySpeed
        flyB.Text = ""
    end
end)

btnGod.MouseButton1Click:Connect(function()
    godOn = not godOn
    btnGod.Text = "Бессмертие: " .. (godOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnGod, godOn)
end)
btnNoclip.MouseButton1Click:Connect(function()
    toggleNoclip(not noclipOn)
    btnNoclip.Text = "Ноуклип: " .. (noclipOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnNoclip, noclipOn)
end)
btnFly.MouseButton1Click:Connect(function()
    toggleFly(not flyOn)
    btnFly.Text = "Полёт: " .. (flyOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFly, flyOn)
end)
btnInvis.MouseButton1Click:Connect(function()
    toggleInvisible(not invisibleOn)
    btnInvis.Text = "Невидимость: " .. (invisibleOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnInvis, invisibleOn)
end)
btnFire.MouseButton1Click:Connect(function()
    toggleFireBehind(not fireBehindOn)
    btnFire.Text = "Огонь сзади: " .. (fireBehindOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFire, fireBehindOn)
end)
btnFps.MouseButton1Click:Connect(function()
    toggleFpsBoost(not fpsBoostOn)
    btnFps.Text = "Буст ФПС: " .. (fpsBoostOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFps, fpsBoostOn)
end)
btnBanHammer.MouseButton1Click:Connect(function()
    banHammerOn = not banHammerOn
    if banHammerOn then
        createBanHammerTool()
        btnBanHammer.Text = "Бан Хаммер: ПОЛУЧЕН (клик = убить 15 studs)"
        setBtnStyle(btnBanHammer, true)
    else
        removeBanHammerTool()
        btnBanHammer.Text = "Бан Хаммер: НЕ ПОЛУЧЕН"
        setBtnStyle(btnBanHammer, false)
    end
end)

-- ============================================================
--  ВКЛАДКА 2: 🎯 2. СОФТ
-- ============================================================
local sY = 8
local btnCross = makeBtn(panelSoft, "Крестный прицел: ВЫКЛ", 5, sY, CF_W - 10, 22); sY += 26
local btnAim = makeBtn(panelSoft, "Аим бот: ВЫКЛ", 5, sY, halfW, 22)
local btnTrigger = makeBtn(panelSoft, "Триггер бот: ВЫКЛ", 5 + halfW + 4, sY, halfW, 22); sY += 26
local btnESP = makeBtn(panelSoft, "ESP (белая обводка): ВЫКЛ", 5, sY, CF_W - 10, 22); sY += 26
local btnAmmo = makeBtn(panelSoft, "Беск. патроны: ВЫКЛ", 5, sY, CF_W - 10, 22)

btnCross.MouseButton1Click:Connect(function()
    toggleCrosshair(not crosshairOn)
    btnCross.Text = "Крестный прицел: " .. (crosshairOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnCross, crosshairOn)
end)
btnAim.MouseButton1Click:Connect(function()
    aimbotOn = not aimbotOn
    btnAim.Text = "Аим бот: " .. (aimbotOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnAim, aimbotOn)
end)
btnTrigger.MouseButton1Click:Connect(function()
    triggerbotOn = not triggerbotOn
    btnTrigger.Text = "Триггер бот: " .. (triggerbotOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnTrigger, triggerbotOn)
end)
btnESP.MouseButton1Click:Connect(function()
    espOn = not espOn
    btnESP.Text = "ESP: " .. (espOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnESP, espOn)
    updateESP()
end)
btnAmmo.MouseButton1Click:Connect(function()
    infAmmoOn = not infAmmoOn
    btnAmmo.Text = "Беск. патроны: " .. (infAmmoOn and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnAmmo, infAmmoOn)
end)

-- ============================================================
--  ВКЛАДКА 3: 😈 3. СЕКРЕТ
-- ============================================================
local secY = 8
local btnTPCursor = makeBtn(panelSecret, "ТП по прицелу (вкл/выкл)", 5, secY, CF_W - 10, 22); secY += 26
local btnTPAll = makeBtn(panelSecret, "Телепортировать всех ко мне", 5, secY, CF_W - 10, 22); secY += 26
local btnKillAll = makeBtn(panelSecret, "Убить всех", 5, secY, CF_W - 10, 22); secY += 26
local btnSlowAll = makeBtn(panelSecret, "Замедлить всех до 5", 5, secY, CF_W - 10, 22); secY += 26
local btnLeave = makeBtn(panelSecret, "Выйти с сервера", 5, secY, CF_W - 10, 22)

local tpCursorOn = false
btnTPCursor.MouseButton1Click:Connect(function()
    tpCursorOn = not tpCursorOn
    if tpCursorOn then
        btnTPCursor.Text = "ТП по прицелу: ВКЛ"
        setBtnStyle(btnTPCursor, true)
        teleportToCursor()
        tpCursorOn = false
        btnTPCursor.Text = "ТП по прицелу (вкл/выкл)"
        setBtnStyle(btnTPCursor, false)
    end
end)
btnTPAll.MouseButton1Click:Connect(tpAllToMe)
btnKillAll.MouseButton1Click:Connect(killAll)
btnSlowAll.MouseButton1Click:Connect(slowAllTo5)
btnLeave.MouseButton1Click:Connect(leaveServer)

-- ===== ШЕСТЕРЁНКА =====
gearPanel = Instance.new("Frame", menuGui)
gearPanel.Size = UDim2.new(0, 140, 0, 82)
gearPanel.Position = UDim2.new(0, MAIN_W + 16, 0, 35)
gearPanel.BackgroundColor3 = COL.BG_PANEL
gearPanel.BorderSizePixel = 0
gearPanel.Visible = false
gearPanel.ZIndex = 15
Instance.new("UICorner", gearPanel).CornerRadius = UDim.new(0, 8)
local gstroke = Instance.new("UIStroke", gearPanel); gstroke.Color = COL.WHITE; gstroke.Thickness = 1
makeDraggable(gearPanel)

local gearTitle = Instance.new("TextLabel", gearPanel)
gearTitle.Size = UDim2.new(1, 0, 0, 18)
gearTitle.Position = UDim2.new(0, 6, 0, 2)
gearTitle.BackgroundTransparency = 1
gearTitle.Font = Enum.Font.SourceSansBold
gearTitle.TextSize = 12
gearTitle.TextColor3 = COL.WHITE
gearTitle.Text = "Настройки"

local btnFpsPing = makeBtn(gearPanel, "ФПС/Пинг: ВЫКЛ", 4, 22, 132, 22)
local btnAntiKick = makeBtn(gearPanel, "Антикик: ВЫКЛ", 4, 48, 132, 22)

gearBtn.MouseButton1Click:Connect(function()
    gearPanel.Visible = not gearPanel.Visible
end)

infoBox = Instance.new("Frame", menuGui)
infoBox.Size = UDim2.new(0, 135, 0, 24)
infoBox.Position = UDim2.new(1, -145, 0, 10)
infoBox.BackgroundColor3 = COL.BG_PANEL
infoBox.BackgroundTransparency = 0.15
infoBox.BorderSizePixel = 0
infoBox.Active = true
infoBox.Visible = false
infoBox.ZIndex = 15
Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 7)
makeDraggable(infoBox)

local infoLabel2 = Instance.new("TextLabel", infoBox)
infoLabel2.Size = UDim2.new(1, -6, 1, -2)
infoLabel2.Position = UDim2.new(0, 3, 0, 1)
infoLabel2.BackgroundTransparency = 1
infoLabel2.Text = "FPS: -- | Ping: -- ms"
infoLabel2.Font = Enum.Font.SourceSansBold
infoLabel2.TextSize = 12
infoLabel2.TextColor3 = COL.WHITE

local fpsPingEnabled = false
task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsPingEnabled then
            infoLabel2.Text = "FPS: "..fps.." | Ping: "..getPing().." ms"
        end
    end
end)

btnFpsPing.MouseButton1Click:Connect(function()
    fpsPingEnabled = not fpsPingEnabled
    btnFpsPing.Text = "ФПС/Пинг: " .. (fpsPingEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFpsPing, fpsPingEnabled)
    infoBox.Visible = fpsPingEnabled
end)

btnAntiKick.MouseButton1Click:Connect(function()
    antiKickEnabled = not antiKickEnabled
    btnAntiKick.Text = "Антикик: " .. (antiKickEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnAntiKick, antiKickEnabled)
    if antiKickEnabled then installAntiKick() end
end)

-- ===== РЕСПАВН =====
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5); task.wait(0.2)
    if noclipOn then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    if fireBehindOn then
        fireEmitter = nil
        task.wait(0.1)
        toggleFireBehind(true)
    end
    if flyOn then
        flyVel, flyForce, flyGyro = nil, nil, nil
        toggleFly(true)
    end
    if banHammerOn then
        createBanHammerTool()
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not keyAccepted then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        if menuOpen then closeMenu() else openMenu() end
    end
end)

-- Открываем первую вкладку (БЕЗ :Fire(), чтобы не было ошибки)
selectTab("player")

if keyAccepted then
    blur.Enabled = false
    passwordScreen:Destroy()
    openMenu()
    selectTab("player")
end

print("[ADMIN_SOFT1] Загружен. Ключ: САНТА_123.")
